//! The last daemon probe is a liveness hint. Installation identity is independent
//! of it. Never ask a service belonging to another copy to install our update.
use multicore_i18n::tr;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum Route {
    Local,
    Service,
}

#[cfg(any(windows, test))]
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Registration {
    Matches,
    Missing,
    Other,
    Unreadable,
}

#[cfg(any(windows, test))]
fn classify(machine: bool, protected: bool, service: Registration) -> Result<Route, String> {
    match service {
        Registration::Matches => Ok(Route::Service),
        Registration::Missing | Registration::Other if !machine && !protected => Ok(Route::Local),
        _ => Err(tr!("Проверьте установку службы TerrieFlow и повторите обновление.").into()),
    }
}

#[cfg(windows)]
mod windows {
    use super::{Registration, Route, classify};
    use multicore_i18n::tr;
    use std::path::Path;
    use windows_sys::Win32::{
        Foundation::{ERROR_FILE_NOT_FOUND, ERROR_PATH_NOT_FOUND, ERROR_SUCCESS},
        System::Registry::{
            HKEY_LOCAL_MACHINE, RRF_RT_REG_EXPAND_SZ, RRF_RT_REG_SZ, RRF_SUBKEY_WOW6432KEY,
            RRF_SUBKEY_WOW6464KEY, RegGetValueW,
        },
    };

    // An inaccessible key must never be treated as evidence of a per-user install.
    fn read(key: &str, value: &str, view: u32) -> Result<Option<String>, u32> {
        let wide = |s: &str| s.encode_utf16().chain([0]).collect::<Vec<_>>();
        let mut buf = vec![0u16; 32768];
        let mut bytes = (buf.len() * 2) as u32;
        // SAFETY: both names are nul-terminated for the call, bytes bounds buf.
        let rc = unsafe {
            RegGetValueW(
                HKEY_LOCAL_MACHINE,
                wide(key).as_ptr(),
                wide(value).as_ptr(),
                RRF_RT_REG_SZ | RRF_RT_REG_EXPAND_SZ | view,
                std::ptr::null_mut(),
                buf.as_mut_ptr().cast(),
                &mut bytes,
            )
        };
        match rc {
            ERROR_FILE_NOT_FOUND | ERROR_PATH_NOT_FOUND => Ok(None),
            ERROR_SUCCESS => {
                let s = &buf[..bytes as usize / 2];
                String::from_utf16(s.strip_suffix(&[0]).unwrap_or(s))
                    .map(Some)
                    .map_err(|_| 13)
            }
            _ => Err(rc),
        }
    }

    fn normalized(path: &Path) -> String {
        let p = path.canonicalize().unwrap_or_else(|_| path.to_owned());
        multicore_release::brand::without_verbatim_prefix(&p)
            .to_string_lossy()
            .trim_end_matches('\\')
            .to_lowercase()
    }

    fn detect(exe: &Path) -> Result<(bool, bool, Registration), u32> {
        const KEY: &str = r"SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{D95AB954-248C-44C9-9E3A-952398802A2D}_is1";
        let exe = exe
            .canonicalize()
            .map_err(|e| e.raw_os_error().unwrap_or(3) as u32)?;
        let current = exe.parent().ok_or(3u32)?;
        let target = normalized(current);
        let mut machine = false;
        for view in [RRF_SUBKEY_WOW6464KEY, RRF_SUBKEY_WOW6432KEY] {
            if let Some(dir) = read(KEY, "InstallLocation", view)?
                && normalized(&Path::new(&dir).join("current")) == target
            {
                machine = true;
            }
        }
        let protected = ["ProgramFiles", "ProgramW6432", "ProgramFiles(x86)"]
            .iter()
            .filter_map(std::env::var_os)
            .any(|root| Path::new(&target).starts_with(normalized(Path::new(&root))));
        let expected = normalized(&current.join(r"runtime\multicore-core-host.exe"));
        let service = match read(
            r"SYSTEM\CurrentControlSet\Services\MultiCore",
            "ImagePath",
            0,
        )? {
            None => Registration::Missing,
            Some(cmd) => match super::service_binary(&cmd) {
                Some(bin) if normalized(Path::new(bin)) == expected => Registration::Matches,
                Some(_) => Registration::Other,
                None => Registration::Unreadable,
            },
        };
        Ok((machine, protected, service))
    }

    #[test]
    fn update_read_only_registry_probe() {
        // Always exercise RegGetValueW with the test executable. An explicitly
        // supplied installation can be checked without running or modifying it.
        let exe = std::env::current_exe().unwrap();
        let (_, _, registration) = detect(&exe).unwrap();
        assert_ne!(registration, Registration::Matches);
        if let Some(client) = std::env::var_os("TERRIEFLOW_TEST_SERVICE_EXE") {
            let (machine, protected, registration) = detect(Path::new(&client)).unwrap();
            assert!(machine);
            assert_eq!(registration, Registration::Matches);
            assert_eq!(
                classify(machine, protected, registration),
                Ok(Route::Service)
            );
        }
    }

    pub(super) fn select(probe: Option<bool>) -> Result<Route, String> {
        let (machine, protected, registration) = std::env::current_exe()
            .map_err(|e| e.raw_os_error().unwrap_or(3) as u32)
            .and_then(|exe| detect(&exe))
            .map_err(|code| {
                super::log(&format!(
                    "operation=detect-install route=blocked win32={code}"
                ));
                tr!("Не удалось проверить тип установки TerrieFlow. Повторите проверку.").to_owned()
            })?;
        let route = classify(machine, protected, registration);
        let install = if machine || registration == Registration::Matches {
            "machine"
        } else if protected {
            "protected"
        } else if crate::service_install::per_user_install() {
            "user"
        } else {
            "portable"
        };
        super::log(&format!(
            "install={install} registration={registration:?} daemon_probe={probe:?} route={:?}",
            route.as_ref().ok()
        ));
        route
    }
}

#[cfg(any(windows, test))]
fn service_binary(cmd: &str) -> Option<&str> {
    let binary = cmd.trim().strip_suffix("--service")?;
    if !binary.ends_with(char::is_whitespace) {
        return None;
    }
    let binary = binary.trim_end();
    let path = if let Some(quoted) = binary.strip_prefix('"') {
        quoted.strip_suffix('"')?
    } else {
        binary
    };
    (!path.contains('"')
        && path
            .to_ascii_lowercase()
            .ends_with(r"\multicore-core-host.exe"))
    .then_some(path)
}

pub(crate) fn select(probe: Option<bool>) -> Result<Route, String> {
    #[cfg(windows)]
    {
        windows::select(probe)
    }
    #[cfg(not(windows))]
    {
        let _ = probe;
        Ok(Route::Local)
    }
}

pub(crate) fn recheck(expected: Route) -> Result<(), String> {
    if select(None)? != expected {
        return Err(tr!("Установка TerrieFlow изменилась. Повторите обновление.").into());
    }
    Ok(())
}

#[cfg(any(not(windows), test))]
pub(crate) fn log(_event: &str) {}

#[cfg(all(windows, not(test)))]
pub(crate) fn log(event: &str) {
    use std::{fs, io::Write};
    if let Ok(dir) = crate::updater::update_directory()
        && fs::create_dir_all(&dir).is_ok()
        && let Ok(mut file) = fs::OpenOptions::new()
            .create(true)
            .append(true)
            .open(dir.join("updater.log"))
    {
        let _ = writeln!(file, "desktop {} {event}", env!("CARGO_PKG_VERSION"));
    }
}

pub(crate) fn service_error(error: crate::daemon::DaemonError) -> String {
    log("service_request=failed route=Service fallback=none");
    let help = tr!("Повторите обновление. Если ошибка повторится, проверьте службу TerrieFlow.");
    if error.is_specific() {
        format!("{error} {help}")
    } else {
        help.to_owned()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn update_registration_is_authoritative_even_when_probe_is_false() {
        for machine in [true, false] {
            assert_eq!(
                classify(machine, true, Registration::Matches),
                Ok(Route::Service)
            );
            for reg in [
                Registration::Missing,
                Registration::Other,
                Registration::Unreadable,
            ] {
                assert!(classify(machine, true, reg).is_err());
                assert!(classify(true, false, reg).is_err());
            }
        }
        assert_eq!(
            classify(false, false, Registration::Missing),
            Ok(Route::Local)
        );
        assert_eq!(
            classify(false, false, Registration::Other),
            Ok(Route::Local)
        );
        assert!(classify(false, false, Registration::Unreadable).is_err());
    }
    #[test]
    fn update_service_requires_exact_command() {
        let host = r"C:\Program Files\TerrieFlow\current\runtime\multicore-core-host.exe";
        assert_eq!(service_binary(&format!("\"{host}\" --service")), Some(host));
        for suffix in ["", "--service extra", "--other", "--service--service"] {
            assert!(service_binary(&format!("\"{host}\" {suffix}")).is_none());
        }
    }
}
