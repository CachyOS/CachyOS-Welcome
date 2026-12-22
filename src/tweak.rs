use std::ffi::OsStr;
use std::path::{Path, PathBuf};

use clap::ValueEnum;

use crate::systemd_units;

#[derive(Debug, Clone, Copy, ValueEnum)]
pub enum TweakName {
    /// Profile Sync Daemon
    Psd,
    /// Systemd OOMD service
    Oomd,
    /// `BPFtune` service
    Bpftune,
    /// Bluetooth service
    Bluetooth,
    /// Ananicy Cpp service
    Ananicy,
    /// `CachyOS` update notifier
    #[clap(name = "cachy-update")]
    CachyUpdate,
}

pub fn get_details(tweak: TweakName) -> (&'static str, &'static str, &'static str) {
    match tweak {
        TweakName::Psd => ("user_service", "psd.service", "profile-sync-daemon"),
        TweakName::Oomd => ("service", "systemd-oomd.service", ""),
        TweakName::Bpftune => ("service", "bpftune.service", "bpftune-git"),
        TweakName::Bluetooth => ("service", "bluetooth.service", "bluez"),
        TweakName::Ananicy => ("service", "ananicy-cpp.service", "ananicy-cpp"),
        TweakName::CachyUpdate => ("user_service", "arch-update.timer", "cachy-update"),
    }
}

/// Checks whether a tweak is currently enabled via its systemd unit(s) or autostart entry.
pub fn is_enabled(tweak: TweakName) -> bool {
    let (action_type, action_data, _) = get_details(tweak);
    is_tweak_active(
        action_type == "user_service",
        || systemd_units::check_user_units(action_data),
        || systemd_units::check_system_units(action_data),
        || is_globally_enabled(action_data),
        || check_autostart_active(tweak),
    )
}

fn is_tweak_active(
    is_user_service: bool,
    user_units_enabled: impl FnOnce() -> bool,
    system_units_enabled: impl FnOnce() -> bool,
    globally_enabled: impl FnOnce() -> bool,
    autostart_active: impl FnOnce() -> bool,
) -> bool {
    if is_user_service {
        user_units_enabled() || globally_enabled() || autostart_active()
    } else {
        system_units_enabled()
    }
}

/// Whether disabling this tweak should also uninstall its package.
pub fn should_uninstall_on_disable(tweak: TweakName) -> bool {
    !matches!(tweak, TweakName::Bluetooth | TweakName::Ananicy)
}

/// Returns autostart desktop filenames associated with a tweak (legacy cleanup).
pub fn get_autostart_files(tweak: TweakName) -> &'static [&'static str] {
    match tweak {
        TweakName::CachyUpdate => &["arch-update-tray.desktop"],
        _ => &[],
    }
}

/// Returns the XDG autostart directory path.
pub fn get_autostart_dir() -> PathBuf {
    resolve_autostart_dir(std::env::var_os("XDG_CONFIG_HOME").as_deref(), &glib::home_dir())
}

fn resolve_autostart_dir(xdg_config_home: Option<&OsStr>, home_dir: &Path) -> PathBuf {
    xdg_config_home
        .filter(|v| !v.is_empty())
        .map_or_else(|| home_dir.join(".config"), PathBuf::from)
        .join("autostart")
}

/// Checks if any autostart desktop files exist for a tweak.
pub fn check_autostart_active(tweak: TweakName) -> bool {
    check_autostart_active_in(tweak, &get_autostart_dir())
}

fn check_autostart_active_in(tweak: TweakName, autostart_dir: &Path) -> bool {
    get_autostart_files(tweak).iter().any(|f| autostart_dir.join(f).exists())
}

/// Removes autostart desktop files for a tweak.
pub fn remove_autostart_files(tweak: TweakName) {
    remove_autostart_files_in(tweak, &get_autostart_dir());
}

fn remove_autostart_files_in(tweak: TweakName, autostart_dir: &Path) {
    for file in get_autostart_files(tweak) {
        let _ = std::fs::remove_file(autostart_dir.join(file));
    }
}

/// Checks if any of the given units are enabled globally.
pub fn is_globally_enabled(units: &str) -> bool {
    is_globally_enabled_in(units, Path::new("/etc/systemd/user"))
}

fn is_globally_enabled_in(units: &str, global_dir: &Path) -> bool {
    let target_dirs = [
        "default.target.wants",
        "timers.target.wants",
        "sockets.target.wants",
        "graphical-session.target.wants",
    ];
    units
        .split_whitespace()
        .any(|unit| target_dirs.iter().any(|dir| global_dir.join(dir).join(unit).exists()))
}

#[cfg(test)]
mod tests {
    use std::ffi::OsStr;
    use std::fs;
    use std::path::{Path, PathBuf};

    use super::*;

    #[test]
    fn resolve_autostart_dir_handles_xdg_config_home() {
        let home = Path::new("/home/tester");
        assert_eq!(
            resolve_autostart_dir(Some(OsStr::new("/tmp/xdg")), home),
            PathBuf::from("/tmp/xdg/autostart")
        );
        assert_eq!(
            resolve_autostart_dir(Some(OsStr::new("")), home),
            PathBuf::from("/home/tester/.config/autostart")
        );
        assert_eq!(
            resolve_autostart_dir(None, home),
            PathBuf::from("/home/tester/.config/autostart")
        );
    }

    #[test]
    fn user_service_is_active_when_only_autostart_entry_exists() {
        assert!(is_tweak_active(true, || false, || false, || false, || true));
        assert!(is_tweak_active(true, || false, || false, || true, || false));
        assert!(is_tweak_active(true, || true, || false, || false, || false));
        assert!(!is_tweak_active(true, || false, || true, || false, || false));
    }

    #[test]
    fn system_service_only_checks_system_units() {
        assert!(is_tweak_active(false, || false, || true, || false, || false));
        assert!(!is_tweak_active(false, || true, || false, || true, || true));
    }

    #[test]
    fn autostart_files_can_be_detected_and_removed() {
        let dir = tempfile::tempdir().unwrap();
        let desktop_file = dir.path().join("arch-update-tray.desktop");

        assert!(!check_autostart_active_in(TweakName::CachyUpdate, dir.path()));
        fs::write(&desktop_file, "[Desktop Entry]\n").unwrap();
        assert!(check_autostart_active_in(TweakName::CachyUpdate, dir.path()));
        assert!(!check_autostart_active_in(TweakName::Psd, dir.path()));

        remove_autostart_files_in(TweakName::CachyUpdate, dir.path());
        assert!(!desktop_file.exists());
        assert!(!check_autostart_active_in(TweakName::CachyUpdate, dir.path()));
    }

    #[test]
    fn globally_enabled_detects_timers_target_wants() {
        let dir = tempfile::tempdir().unwrap();
        let timers_dir = dir.path().join("timers.target.wants");
        fs::create_dir_all(&timers_dir).unwrap();

        assert!(!is_globally_enabled_in("arch-update.timer", dir.path()));
        fs::write(timers_dir.join("arch-update.timer"), "").unwrap();
        assert!(is_globally_enabled_in("arch-update.timer", dir.path()));
    }
}
