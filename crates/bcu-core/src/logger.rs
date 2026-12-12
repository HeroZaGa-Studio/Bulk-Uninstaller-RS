//! File-based diagnostic logging, panic hook, and Windows SEH crash handler.
//!
//! Writes `<app_name>.log` next to the executable (for portable / writable installs)
//! and falls back to `%APPDATA%\BulkUninstaller\<app_name>.log` or `%TEMP%` when
//! the executable directory is read-only or an unextracted temporary folder.

use std::fs::{File, OpenOptions};
use std::io::Write;
use std::path::PathBuf;
use std::sync::{Mutex, OnceLock};

static LOG_FILE: OnceLock<Mutex<File>> = OnceLock::new();
static LOG_PATH: OnceLock<PathBuf> = OnceLock::new();

fn local_timestamp() -> String {
    #[cfg(windows)]
    unsafe {
        let mut st: windows_sys::Win32::Foundation::SYSTEMTIME = std::mem::zeroed();
        windows_sys::Win32::System::SystemInformation::GetLocalTime(&mut st);
        return format!(
            "{:04}-{:02}-{:02} {:02}:{:02}:{:02}.{:03}",
            st.wYear, st.wMonth, st.wDay, st.wHour, st.wMinute, st.wSecond, st.wMilliseconds
        );
    }
    #[cfg(not(windows))]
    {
        let secs = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .map(|d| d.as_secs())
            .unwrap_or(0);
        format!("{secs}")
    }
}

fn total_ram_mb() -> u64 {
    #[cfg(windows)]
    unsafe {
        let mut ms: windows_sys::Win32::System::SystemInformation::MEMORYSTATUSEX =
            std::mem::zeroed();
        ms.dwLength = std::mem::size_of::<
            windows_sys::Win32::System::SystemInformation::MEMORYSTATUSEX,
        >() as u32;
        if windows_sys::Win32::System::SystemInformation::GlobalMemoryStatusEx(&mut ms) != 0 {
            return ms.ullTotalPhys / (1024 * 1024);
        }
    }
    0
}

fn resolve_log_path(log_filename: &str) -> Vec<PathBuf> {
    let mut candidates = Vec::new();
    let exe_dir = std::env::current_exe()
        .ok()
        .and_then(|p| p.parent().map(|d| d.to_path_buf()));

    let mut prefer_appdata = false;
    if let Some(dir) = &exe_dir {
        let is_portable = dir.join("portable.txt").is_file();
        let dir_lc = dir.to_string_lossy().to_ascii_lowercase();
        let looks_unextracted_temp =
            !is_portable && (dir_lc.contains("\\appdata\\local\\temp\\") || dir_lc.contains("\\temp\\"));
        if looks_unextracted_temp {
            prefer_appdata = true;
        } else {
            candidates.push(dir.join(log_filename));
        }
    }

    if let Some(appdata) = std::env::var_os("APPDATA") {
        let app_dir = PathBuf::from(appdata).join("BulkUninstaller");
        let _ = std::fs::create_dir_all(&app_dir);
        candidates.push(app_dir.join(log_filename));
    }

    if prefer_appdata {
        if let Some(dir) = exe_dir {
            candidates.push(dir.join(log_filename));
        }
    }

    candidates.push(std::env::temp_dir().join(log_filename));
    candidates
}

fn write_raw_line(line: &str) {
    if let Some(lock) = LOG_FILE.get() {
        if let Ok(mut f) = lock.lock() {
            let _ = f.write_all(line.as_bytes());
            let _ = f.flush();
        }
    }
}

/// Logs an informational diagnostic line (flushed immediately).
pub fn log_info(tag: &str, msg: &str) {
    let tid = std::thread::current().id();
    write_raw_line(&format!(
        "[{}] [INFO] [{:?}] [{}] {}\n",
        local_timestamp(),
        tid,
        tag,
        msg
    ));
}

/// Logs a warning diagnostic line (flushed immediately).
pub fn log_warn(tag: &str, msg: &str) {
    let tid = std::thread::current().id();
    write_raw_line(&format!(
        "[{}] [WARN] [{:?}] [{}] {}\n",
        local_timestamp(),
        tid,
        tag,
        msg
    ));
}

/// Logs an error diagnostic line (flushed immediately).
pub fn log_error(tag: &str, msg: &str) {
    let tid = std::thread::current().id();
    write_raw_line(&format!(
        "[{}] [ERROR] [{:?}] [{}] {}\n",
        local_timestamp(),
        tid,
        tag,
        msg
    ));
}

#[cfg(windows)]
unsafe extern "system" fn seh_unhandled_exception_filter(
    info: *const windows_sys::Win32::System::Diagnostics::Debug::EXCEPTION_POINTERS,
) -> i32 {
    let (code, addr) = unsafe {
        if !info.is_null() && !(*info).ExceptionRecord.is_null() {
            let rec = &*(*info).ExceptionRecord;
            (rec.ExceptionCode as u32, rec.ExceptionAddress as usize)
        } else {
            (0, 0)
        }
    };
    let bt = std::backtrace::Backtrace::force_capture();
    let tid = std::thread::current().id();
    let tname = std::thread::current()
        .name()
        .unwrap_or("unnamed")
        .to_string();
    write_raw_line(&format!(
        "\n[{}] [FATAL SEH] thread='{}' ({:?}) exception_code=0x{:08X} addr=0x{:X}\nBacktrace:\n{}\n",
        local_timestamp(),
        tname,
        tid,
        code,
        addr,
        bt
    ));
    0 // EXCEPTION_CONTINUE_SEARCH
}

/// Initializes the file logger, panic hook, and Windows SEH exception filter.
pub fn init_crash_logger(app_display_name: &str, log_filename: &str) -> Option<PathBuf> {
    for candidate in resolve_log_path(log_filename) {
        if let Some(parent) = candidate.parent() {
            let _ = std::fs::create_dir_all(parent);
        }
        if let Ok(file) = OpenOptions::new().create(true).append(true).open(&candidate) {
            let _ = LOG_FILE.set(Mutex::new(file));
            let _ = LOG_PATH.set(candidate.clone());
            break;
        }
    }

    let path = LOG_PATH.get().cloned()?;

    let exe_path = std::env::current_exe()
        .map(|p| p.display().to_string())
        .unwrap_or_else(|_| "<unknown>".to_string());
    let is_portable = std::env::current_exe()
        .ok()
        .and_then(|p| p.parent().map(|d| d.join("portable.txt").is_file()))
        .unwrap_or(false);
    let cpus = std::thread::available_parallelism()
        .map(|n| n.get())
        .unwrap_or(0);
    let ram = total_ram_mb();

    write_raw_line(&format!(
        "\n====================================================================\n\
         [{}] {} v{} starting\n\
         Exe: {}\n\
         Log: {}\n\
         Portable: {} | Arch: {} | CPUs: {} | RAM: {} MB\n\
         ====================================================================\n",
        local_timestamp(),
        app_display_name,
        env!("CARGO_PKG_VERSION"),
        exe_path,
        path.display(),
        is_portable,
        std::env::consts::ARCH,
        cpus,
        ram
    ));

    let prev_hook = std::panic::take_hook();
    std::panic::set_hook(Box::new(move |panic_info| {
        let payload = if let Some(s) = panic_info.payload().downcast_ref::<&str>() {
            (*s).to_string()
        } else if let Some(s) = panic_info.payload().downcast_ref::<String>() {
            s.clone()
        } else {
            "<non-string panic payload>".to_string()
        };
        let location = panic_info
            .location()
            .map(|l| format!("{}:{}:{}", l.file(), l.line(), l.column()))
            .unwrap_or_else(|| "<unknown location>".to_string());
        let tid = std::thread::current().id();
        let tname = std::thread::current()
            .name()
            .unwrap_or("unnamed")
            .to_string();
        let bt = std::backtrace::Backtrace::force_capture();
        write_raw_line(&format!(
            "\n[{}] [FATAL PANIC] thread='{}' ({:?}) at {}: {}\nBacktrace:\n{}\n",
            local_timestamp(),
            tname,
            tid,
            location,
            payload,
            bt
        ));
        prev_hook(panic_info);
    }));

    #[cfg(windows)]
    unsafe {
        windows_sys::Win32::System::Diagnostics::Debug::SetUnhandledExceptionFilter(Some(
            seh_unhandled_exception_filter,
        ));
    }

    Some(path)
}
