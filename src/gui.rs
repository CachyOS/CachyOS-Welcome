use crate::ui::{MessageType, UI};
use gtk::prelude::*;

pub struct Gui {
    window: gtk::Window,
}

impl Gui {
    pub fn new(window: gtk::Window) -> Self {
        Gui { window }
    }
}

impl UI for Gui {
    fn show_message(&self, message_type: MessageType, message: &str, title: String) {
        let dialog_msg_type = match message_type {
            MessageType::Info => gtk::MessageType::Info,
            MessageType::Warning => gtk::MessageType::Warning,
            MessageType::Error => gtk::MessageType::Error,
        };

        let dialog = gtk::MessageDialog::builder()
            .transient_for(&self.window)
            .message_type(dialog_msg_type)
            .text(message)
            .title(title)
            .modal(true)
            .buttons(gtk::ButtonsType::Ok)
            .build();
        dialog.connect_response(|dialog, _| dialog.close());

        dialog.show();
        // block until user responds
        dialog.run();
        // we are required to close/hide manually according to the docs
        dialog.close();
    }
}

pub fn run_command(command: &str, escalate: bool) -> bool {
    let cmd_formated = format!("{command}; read -p 'Press enter to exit'");
    let mut args: Vec<&str> = vec![];
    if escalate {
        args.extend_from_slice(&["-s", "pkexec /usr/share/cachyos-hello/scripts/rootshell.sh"]);
    }
    args.push(cmd_formated.as_str());

    let exit_status = subprocess::Exec::cmd("/usr/share/cachyos-hello/scripts/terminal-helper")
        .args(args.as_slice())
        .stdout(subprocess::Redirection::Pipe)
        .join()
        .unwrap();
    exit_status.success()
}

#[cfg(test)]
mod test {
    use std::io::{BufRead, BufReader, Write};
    use std::os::unix::fs::{PermissionsExt, symlink};
    use std::path::{Path, PathBuf};
    use std::process::{Command, Stdio};
    use std::sync::mpsc;
    use std::time::Duration;
    use std::{fs, thread};

    const PAYLOAD: &str = r#"printf 'ran\n' > "$TERMINAL_HELPER_TEST_OUTPUT""#;

    fn write_executable(path: &Path, content: &str) {
        fs::write(path, content).unwrap();
        fs::set_permissions(path, fs::Permissions::from_mode(0o755)).unwrap();
    }

    fn terminal_helper(temp: &Path, fake_terminal: &str) -> Command {
        let bin_dir = temp.join("bin");
        fs::create_dir(&bin_dir).unwrap();
        fs::create_dir(temp.join("tmp")).unwrap();
        write_executable(&bin_dir.join("alacritty"), fake_terminal);
        let system_path = std::env::var_os("PATH").unwrap_or_else(|| "/usr/bin:/bin".into());
        let path = std::env::join_paths(
            std::iter::once(bin_dir).chain(std::env::split_paths(&system_path)),
        )
        .unwrap();
        let helper = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("src/scripts/terminal-helper");
        let mut command = Command::new("timeout");
        command
            .arg("10s")
            .arg(helper)
            .env("PATH", path)
            .env("TMPDIR", temp.join("tmp"))
            .env("TERMINAL_HELPER_TEST_OUTPUT", temp.join("command-output"))
            .stdout(Stdio::null());
        command
    }

    fn assert_terminal_helper_waits_for_a_detached_terminal(launch_status: u8) {
        let temp = tempfile::tempdir().unwrap();
        let fake_terminal = format!(
            r#"#!/bin/sh
[ "${{LIBGL_ALWAYS_SOFTWARE:-}}" = 1 ] && exit 1
for arg in "$@"; do script="$arg"; done
printf '%s\n' "$script"
exit {launch_status}
"#,
        );
        let mut helper = terminal_helper(temp.path(), &fake_terminal)
            .env_remove("LIBGL_ALWAYS_SOFTWARE")
            .arg(format!("printf 'ready\\n'; read -r && {PAYLOAD}"))
            .stdout(Stdio::piped())
            .spawn()
            .unwrap();
        let mut lines = BufReader::new(helper.stdout.take().unwrap()).lines();
        let _ = lines.next().unwrap().unwrap();
        let script = lines.next().unwrap().unwrap();

        let (completed_tx, completed_rx) = mpsc::channel();
        let waiter = thread::spawn(move || completed_tx.send(helper.wait().unwrap()).unwrap());
        assert_eq!(
            completed_rx.recv_timeout(Duration::from_millis(250)),
            Err(mpsc::RecvTimeoutError::Timeout)
        );

        let output_path = temp.path().join("command-output");
        let mut wrapper = Command::new("timeout")
            .args(["5s", "bash", &script])
            .env("TERMINAL_HELPER_TEST_OUTPUT", &output_path)
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .spawn()
            .unwrap();
        let mut ready = String::new();
        BufReader::new(wrapper.stdout.take().unwrap()).read_line(&mut ready).unwrap();
        assert_eq!(ready, "ready\n");
        assert_eq!(
            completed_rx.recv_timeout(Duration::from_millis(250)),
            Err(mpsc::RecvTimeoutError::Timeout)
        );
        writeln!(wrapper.stdin.take().unwrap(), "continue").unwrap();
        assert!(wrapper.wait().unwrap().success());
        assert!(completed_rx.recv_timeout(Duration::from_secs(5)).unwrap().success());
        waiter.join().unwrap();
        assert_eq!(fs::read_to_string(output_path).unwrap(), "ran\n");
        assert_eq!(fs::read_dir(temp.path().join("tmp")).unwrap().count(), 0);
    }

    #[test]
    fn terminal_helper_waits_for_a_detached_terminal() {
        assert_terminal_helper_waits_for_a_detached_terminal(0);
    }

    #[test]
    fn terminal_helper_waits_for_a_delayed_handoff_after_a_launch_error() {
        assert_terminal_helper_waits_for_a_detached_terminal(1);
    }

    #[test]
    fn terminal_helper_cleans_up_after_authentication_is_canceled() {
        let temp = tempfile::tempdir().unwrap();
        let mut helper = terminal_helper(temp.path(), "#!/bin/sh\nshift\n\"$@\" || :\n");
        write_executable(&temp.path().join("bin/mock-pkexec"), "#!/bin/sh\nexit 126\n");
        let status = helper.args(["-s", "mock-pkexec", PAYLOAD]).status().unwrap();
        assert_eq!(status.code(), Some(126));
        assert!(!temp.path().join("command-output").exists());
        assert_eq!(fs::read_dir(temp.path().join("tmp")).unwrap().count(), 0);
    }

    #[test]
    fn terminal_helper_runs_rootshell_in_a_blocking_terminal() {
        let temp = tempfile::Builder::new().prefix("terminal helper ").tempdir().unwrap();
        let mut helper = terminal_helper(temp.path(), "#!/bin/sh\nshift\nexec \"$@\"\n");
        let rootshell = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("src/scripts/rootshell.sh");
        symlink(rootshell, temp.path().join("bin/rootshell.sh")).unwrap();
        let status = helper.args(["-s", "bash rootshell.sh", PAYLOAD]).status().unwrap();
        assert!(status.success());
        assert_eq!(fs::read_to_string(temp.path().join("command-output")).unwrap(), "ran\n");
        assert_eq!(fs::read_dir(temp.path().join("tmp")).unwrap().count(), 0);
    }
}
