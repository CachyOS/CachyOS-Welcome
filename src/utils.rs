use crate::ui::RunCmdCallback;

use std::fs::File;
use std::path::Path;
use std::sync::LazyLock;
use std::{fs, slice, str};

use anyhow::Context;
use gtk::prelude::*;

use subprocess::{Exec, ExitStatus, Redirection};

#[derive(Debug)]
pub enum PacmanWrapper {
    Pak,
    Yay,
    Paru,
    Aura,
    Pacman,
}

#[inline]
pub fn fix_path(path: &str) -> String {
    if !path.starts_with('~') {
        return String::from(path);
    }
    path.replace('~', glib::home_dir().as_path().to_str().unwrap())
}

#[inline]
pub fn read_json(path: &str) -> anyhow::Result<serde_json::Value> {
    let buf = fix_path(path);
    let data = fs::read_to_string(buf).context("Unable to read file")?;
    serde_json::from_str(&data).context("Unable to parse")
}

#[inline]
pub fn write_json(path: &str, content: &serde_json::Value) -> anyhow::Result<()> {
    let output = File::create(fix_path(path)).context("Unable to open file for writing")?;
    serde_json::to_writer(output, content).context("Unable to write json to file")?;
    Ok(())
}

#[inline]
pub const fn const_min(v1: usize, v2: usize) -> usize {
    if v1 <= v2 { v1 } else { v2 }
}

#[inline]
pub const fn string_substr(src_str: &str, pos: usize, n: usize) -> Result<&str, str::Utf8Error> {
    let rlen = const_min(n, src_str.len() - pos);

    unsafe {
        // First, we build a &[u8]...
        let slice = slice::from_raw_parts(src_str.as_ptr().add(pos), rlen);

        // ... and then convert that slice into a string slice
        str::from_utf8(slice)
    }
}

#[inline]
pub fn check_regular_file(path: &str) -> bool {
    let metadata = fs::metadata(path);
    if let Ok(meta) = metadata { meta.file_type().is_file() } else { false }
}

pub fn find_iter_in_model(
    model: &impl IsA<gtk::TreeModel>,
    search_text: &str,
) -> Option<gtk::TreeIter> {
    if let Some(iter) = model.iter_first() {
        loop {
            if let Ok(value) = model.value(&iter, 0).get::<String>()
                && value == search_text
            {
                return Some(iter);
            }

            if !model.iter_next(&iter) {
                break;
            }
        }
    }

    None
}

pub fn create_combo_with_model(group_store: &gtk::ListStore) -> gtk::ComboBoxText {
    let group_combo = gtk::ComboBoxText::builder().model(group_store).build();
    let combo_renderer = gtk::CellRendererText::new();
    group_combo.pack_start(&combo_renderer, true);
    group_combo.set_active(Some(0));

    group_combo
}

pub fn get_window_from_widget(passed_widget: &impl IsA<gtk::Widget>) -> Option<gtk::Window> {
    passed_widget.toplevel()?.downcast::<gtk::Window>().ok()
}

pub fn get_translation_msgid(objname: &str) -> &'static str {
    match objname {
        "autostartlabel" => "launch-start-label",
        "development" => "button-development-label",
        "software" => "button-software-label",
        "donate" => "button-donate-label",
        "forum" => "button-forum-label",
        "firstcategory" => "section-docs",
        "secondcategory" => "section-support",
        "thirdcategory" => "section-project",
        "install" => "button-installer-label",
        "installlabel" => "section-installer",
        "involved" => "button-involved-label",
        "readme" => "button-readme-label",
        "release" => "button-release-info-label",
        "welcomelabel" => "welcome-body",
        "welcometitle" => "welcome-title",
        "wiki" => "button-wiki-label",
        _ => panic!("unknown objname '{objname}'!"),
    }
}

pub fn run_cmd_terminal(callback: RunCmdCallback, cmd: String, escalate: bool) -> bool {
    callback(&cmd, escalate)
}

pub fn run_cmd(cmd: String, escalate: bool) -> anyhow::Result<ExitStatus> {
    if escalate {
        Ok(Exec::cmd("/sbin/pkexec").arg("bash").arg("-c").arg(cmd).join()?)
    } else {
        Ok(Exec::cmd("/sbin/bash").arg("-c").arg(cmd).join()?)
    }
}

/// Run a command and capture its stdout. Args passed directly via execvp (no shell).
pub fn cmd_output(cmd: &str, args: &[&str]) -> String {
    Exec::cmd(cmd).args(args).stdout(Redirection::Pipe).capture().unwrap().stdout_str()
}

/// Run a command via pkexec. Args passed directly (no shell).
pub fn pkexec_cmd(args: &[&str]) -> anyhow::Result<ExitStatus> {
    Ok(Exec::cmd("/sbin/pkexec").args(args).join()?)
}

/// Spawn a detached child process.
pub fn spawn_detached(path: &str) -> anyhow::Result<ExitStatus> {
    Ok(Exec::cmd(path).detached().join()?)
}

#[inline]
pub fn get_pacman_wrapper() -> PacmanWrapper {
    if Path::new("/sbin/aura").exists() {
        return PacmanWrapper::Aura;
    } else if Path::new("/sbin/pak").exists() {
        return PacmanWrapper::Pak;
    } else if Path::new("/sbin/yay").exists() {
        return PacmanWrapper::Yay;
    } else if Path::new("/sbin/paru").exists() {
        return PacmanWrapper::Paru;
    }

    PacmanWrapper::Pacman
}

pub fn is_alpm_pkg_installed(package_name: &str) -> bool {
    let pacman = pacmanconf::Config::with_opts(None, Some("/etc/pacman.conf"), Some("/")).unwrap();
    let alpm = alpm_utils::alpm_with_conf(&pacman).unwrap();
    alpm.localdb().pkg(package_name.as_bytes()).is_ok()
}

pub fn get_cachyos_pi_path() -> Option<String> {
    which::which("cachyos-pi").ok().map(|p| p.to_string_lossy().into_owned())
}

pub fn is_cachyos_pi_installed() -> bool {
    get_cachyos_pi_path().is_some()
}

pub fn is_intel_amd_gpu(vendor_id: &str, class_id: &str) -> bool {
    const GPU_CLASS_IDS: &[&str] = &["0300"];
    const VENDOR_IDS: &[&str] = &["8086", "1002"];

    GPU_CLASS_IDS.contains(&class_id) && VENDOR_IDS.contains(&vendor_id)
}

static HAS_INTEL_OR_AMD_GPU: LazyLock<bool> = LazyLock::new(|| {
    let data_obj = chwd::data::Data::new(false);
    data_obj.pci_devices.iter().any(|device| is_intel_amd_gpu(&device.vendor_id, &device.class_id))
});

/// Returns true if an Intel or AMD GPU is detected on the system.
pub fn has_intel_or_amd_gpu() -> bool {
    *HAS_INTEL_OR_AMD_GPU
}

/// Returns true if `eac-setup` is installed and the system was booted in UEFI mode.
pub fn is_eac_setup_available() -> bool {
    Path::new("/usr/bin/eac-setup").exists() && Path::new("/sys/firmware/efi").exists()
}

/// Returns total system memory in KiB, read from `/proc/meminfo`.
pub fn get_total_memory_kib() -> Option<u64> {
    parse_mem_total(&fs::read_to_string("/proc/meminfo").ok()?)
}

fn parse_mem_total(meminfo: &str) -> Option<u64> {
    meminfo
        .lines()
        .find_map(|line| line.strip_prefix("MemTotal:"))
        .and_then(|value| value.split_whitespace().next())
        .and_then(|kib| kib.parse().ok())
}

static IS_KWIN_WAYLAND: LazyLock<bool> = LazyLock::new(|| {
    Exec::cmd("pgrep")
        .args(["kwin_wayland"])
        .stdout(subprocess::Redirection::Null)
        .join()
        .is_ok_and(|status: subprocess::ExitStatus| status.success())
});

/// Returns true if the kwin is currently running.
pub fn is_kwin_wayland() -> bool {
    *IS_KWIN_WAYLAND
}

/// Looks up what the pages need in the background, so it is ready when they are created.
pub fn preload_page_data() {
    std::thread::spawn(crate::systemd_units::load_cache);
    std::thread::spawn(has_intel_or_amd_gpu);
    std::thread::spawn(is_kwin_wayland);
}

#[cfg(test)]
mod test {
    use super::*;

    #[test]
    fn check_file() {
        assert!(check_regular_file("/etc/fstab"));
        assert!(!check_regular_file("/etc"));
    }

    #[test]
    fn check_substr() {
        let text = "The test string is here";
        assert_eq!(string_substr(text, 0, 3).unwrap(), "The");
        assert_eq!(string_substr(text, 4, 4).unwrap(), "test");
        assert_eq!(string_substr(text, 19, 4).unwrap(), "here");
    }

    #[test]
    fn check_min() {
        assert_eq!(const_min(1, 2), 1);
        assert_eq!(const_min(2, 2), 2);
        assert_eq!(const_min(3, 2), 2);
    }

    #[test]
    fn detects_supported_gpu_vendors_and_classes() {
        assert!(is_intel_amd_gpu("8086", "0300"));
        assert!(!is_intel_amd_gpu("1002", "0302"));
        assert!(!is_intel_amd_gpu("1002", "0380"));
        assert!(!is_intel_amd_gpu("10de", "0300"));
        assert!(!is_intel_amd_gpu("8086", "0200"));
    }

    #[test]
    fn parse_meminfo_total() {
        let meminfo = "MemTotal:        7864320 kB\nMemFree:          123456 kB\n";
        assert_eq!(parse_mem_total(meminfo), Some(7_864_320));
        assert_eq!(parse_mem_total("MemFree:          123456 kB\n"), None);
    }
}
