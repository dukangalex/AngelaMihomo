pub mod core {
    use once_cell::sync::Lazy;
    use serde::{Deserialize, Serialize};
    use sha2::{Digest, Sha256};
    use std::fs::{File, OpenOptions};
    use std::io::{BufRead, BufReader, Error, Read};
    use std::process::{Command, Stdio};
    use std::sync::atomic::{AtomicBool, Ordering};
    use std::sync::{Arc, Mutex};
    use std::thread;
    use std::time::Duration;

    use super::logs::log_message;

    const HASH_BUFFER_SIZE: usize = 65536;

    #[derive(Debug, Deserialize, Serialize, Clone)]
    pub struct StartParams {
        pub path: String,
        pub arg: String,
        pub home_dir: Option<String>,
        /// Per-start core socket token (T647 slice3 M11),
        /// forwarded to the core via its environment only.
        pub auth_token: Option<String>,
    }

    #[cfg(windows)]
    struct CoreJob(windows::Win32::Foundation::HANDLE);

    #[cfg(windows)]
    impl CoreJob {
        fn bind(child: &std::process::Child) -> Result<Self, std::io::Error> {
            use std::os::windows::io::AsRawHandle;
            use windows::Win32::Foundation::{CloseHandle, HANDLE};
            use windows::Win32::System::JobObjects::{
                AssignProcessToJobObject, CreateJobObjectW, JobObjectExtendedLimitInformation,
                SetInformationJobObject, JOBOBJECT_EXTENDED_LIMIT_INFORMATION,
                JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE,
            };

            unsafe {
                let job = CreateJobObjectW(None, None)
                    .map_err(|e| std::io::Error::new(std::io::ErrorKind::Other, e.to_string()))?;
                let mut limits: JOBOBJECT_EXTENDED_LIMIT_INFORMATION = std::mem::zeroed();
                limits.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
                if let Err(e) = SetInformationJobObject(
                    job,
                    JobObjectExtendedLimitInformation,
                    &limits as *const _ as *const _,
                    std::mem::size_of::<JOBOBJECT_EXTENDED_LIMIT_INFORMATION>() as u32,
                ) {
                    let _ = CloseHandle(job);
                    return Err(std::io::Error::new(std::io::ErrorKind::Other, e.to_string()));
                }
                if let Err(e) = AssignProcessToJobObject(job, HANDLE(child.as_raw_handle() as isize)) {
                    let _ = CloseHandle(job);
                    return Err(std::io::Error::new(std::io::ErrorKind::Other, e.to_string()));
                }
                Ok(Self(job))
            }
        }
    }

    #[cfg(windows)]
    impl Drop for CoreJob {
        fn drop(&mut self) {
            unsafe {
                let _ = windows::Win32::Foundation::CloseHandle(self.0);
            }
        }
    }

    struct ManagedProcess {
        child: std::process::Child,
        #[cfg(windows)]
        _job: Option<CoreJob>,
    }

    static PROCESS: Lazy<Arc<Mutex<Option<ManagedProcess>>>> =
        Lazy::new(|| Arc::new(Mutex::new(None)));

    pub fn start_core(start_params: StartParams) -> String {
        if let Err(e) = validate_absolute_path(&start_params.path) {
            log_message(e.clone());
            return e;
        }
        if let Err(e) = validate_core_arg(&start_params.arg) {
            log_message(e.clone());
            return e;
        }
        if let Err(e) = start_params
            .home_dir
            .as_deref()
            .ok_or_else(|| "home_dir is required".to_string())
            .and_then(validate_absolute_path)
        {
            log_message(e.clone());
            return e;
        }
        // The client always passes its own app data directory as home_dir;
        // require it to be an existing directory so a start request cannot
        // point the core at an arbitrary not-yet-existing location.
        let home_dir = start_params.home_dir.as_deref().unwrap_or_default();
        if !std::path::Path::new(home_dir).is_dir() {
            let msg = "home_dir is not an existing directory".to_string();
            log_message(msg.clone());
            return msg;
        }

        let file = match OpenOptions::new().read(true).open(&start_params.path) {
            Ok(f) => f,
            Err(e) => {
                let msg = format!("Failed to open file: {}", e);
                log_message(msg.clone());
                return msg;
            }
        };

        if let Err(e) = file.lock_shared() {
            let msg = format!("Failed to lock file: {}", e);
            log_message(msg.clone());
            return msg;
        }

        // Security: the hash is always computed from the actual bytes of
        // the locked handle (never cached by path/size/mtime), and the lock
        // is held until the process has been spawned, so the file that was
        // verified is the file that gets executed.
        let sha256 = match sha256_file(&file) {
            Ok(hash) => hash,
            Err(e) => {
                let _ = file.unlock();
                let msg = format!("Failed to calculate SHA256: {}", e);
                log_message(msg.clone());
                return msg;
            }
        };

        if sha256 != env!("TOKEN") {
            let _ = file.unlock();
            let msg = format!("The SHA256 hash of the program requesting execution is: {}. The helper program only allows execution of applications with the SHA256 hash: {}.", sha256, env!("TOKEN"));
            log_message(msg.clone());
            return msg;
        }

        // Hold PROCESS across stop+spawn (T647 slice3 M12):
        // the old stop-then-lock sequence let two concurrent
        // starts both spawn, the second overwriting the first
        // in PROCESS without killing it — an orphaned elevated
        // core whenever job binding had failed.
        let mut process = PROCESS.lock().unwrap_or_else(|e| e.into_inner());
        stop_core_locked(&mut process);

        let mut command = Command::new(&start_params.path);
        command.stderr(Stdio::piped()).arg(&start_params.arg);

        if let Some(home_dir) = &start_params.home_dir {
            command.env("SAFE_PATHS", home_dir);
        }
        if let Some(token) = &start_params.auth_token {
            command.env("CORE_SOCKET_TOKEN", token);
        }

        let result = match command.spawn() {
            Ok(mut child) => {
                // Job binding is part of start success: without
                // KILL_ON_JOB_CLOSE the elevated core outlives
                // the helper as an orphan nobody can stop.
                #[cfg(windows)]
                let job = match CoreJob::bind(&child) {
                    Ok(job) => Some(job),
                    Err(e) => {
                        let _ = child.kill();
                        let _ = child.wait();
                        let msg = format!("Failed to bind core to job object: {}", e);
                        log_message(msg.clone());
                        let _ = file.unlock();
                        return msg;
                    }
                };
                *process = Some(ManagedProcess {
                    child,
                    #[cfg(windows)]
                    _job: job,
                });

                if let Some(ref mut managed) = *process {
                    if let Some(stderr) = managed.child.stderr.take() {
                        let reader = std::io::BufReader::new(stderr);
                        thread::spawn(move || {
                            for line in reader.lines() {
                                match line {
                                    Ok(output) => log_message(output),
                                    Err(_) => break,
                                }
                            }
                        });
                    }
                }
                start_dev_core_exit_watcher();
                "".to_string()
            }
            Err(e) => {
                log_message(e.to_string());
                e.to_string()
            }
        };

        let _ = file.unlock();
        drop(file);
        result
    }

    static WATCHER_STARTED: AtomicBool = AtomicBool::new(false);
    const DEV_EXIT_GRACE: Duration = Duration::from_secs(5);

    fn start_dev_core_exit_watcher() {
        if !should_exit_service_when_core_exits() {
            return;
        }
        if WATCHER_STARTED.swap(true, Ordering::SeqCst) {
            return;
        }

        thread::spawn(|| loop {
            thread::sleep(Duration::from_millis(500));

            let mut process = PROCESS.lock().unwrap_or_else(|e| e.into_inner());
            let Some(managed) = process.as_mut() else {
                WATCHER_STARTED.store(false, Ordering::SeqCst);
                break;
            };

            match managed.child.try_wait() {
                Ok(Some(status)) => {
                    log_message(format!("Core process exited: {}", status));
                    *process = None;
                    drop(process);
                    thread::sleep(DEV_EXIT_GRACE);
                    if PROCESS
                        .lock()
                        .unwrap_or_else(|e| e.into_inner())
                        .is_some()
                    {
                        continue;
                    }
                    log_message("Dev helper service exiting after core exit".to_string());
                    std::process::exit(0);
                }
                Ok(None) => {}
                Err(e) => {
                    log_message(format!("Failed to monitor core process: {}", e));
                    *process = None;
                    drop(process);
                    std::process::exit(1);
                }
            }
        });
    }

    pub fn is_dev_mode() -> bool {
        should_exit_service_when_core_exits()
    }

    fn should_exit_service_when_core_exits() -> bool {
        env_contains_dev("HELPER_SERVICE_NAME")
            || env_contains_dev("HELPER_PIPE_NAME")
            || current_exe_name_contains_dev()
    }

    fn env_contains_dev(name: &str) -> bool {
        std::env::var(name)
            .map(|value| value.contains("Dev"))
            .unwrap_or(false)
    }

    fn current_exe_name_contains_dev() -> bool {
        std::env::current_exe()
            .ok()
            .and_then(|path| {
                path.file_stem()
                    .map(|stem| stem.to_string_lossy().to_string())
            })
            .map(|name| name.contains("Dev"))
            .unwrap_or(false)
    }

    fn validate_absolute_path(path: &str) -> Result<(), String> {
        let path = std::path::Path::new(path);
        if !path.is_absolute() {
            return Err("path must be absolute".to_string());
        }
        if path
            .components()
            .any(|c| matches!(c, std::path::Component::ParentDir))
        {
            return Err("path must not contain '..'".to_string());
        }
        Ok(())
    }

    // The Dart client (lib/clash/service.dart via lib/helper/helper.dart)
    // only ever sends two arg shapes to start_core: a TCP port number, or
    // the absolute path of the unix socket file it created in the system
    // temp directory ("AngelaMihomo_<hex>.sock"). Anything else — flags,
    // shell metacharacters, control characters, other paths — is rejected
    // as defence in depth; the executable itself is already pinned by
    // SHA-256 below and the arg is passed as a single argv element.
    fn validate_core_arg(arg: &str) -> Result<(), String> {
        if arg.parse::<u16>().is_ok() {
            return Ok(());
        }
        if arg.starts_with('-') {
            return Err("core arg must not be a flag".to_string());
        }
        if arg.chars().any(|c| {
            c.is_control()
                || matches!(
                    c,
                    ';' | '&' | '|' | '$' | '`' | '"' | '<' | '>' | '*' | '?'
                )
        }) {
            return Err("core arg contains forbidden characters".to_string());
        }
        validate_absolute_path(arg)?;
        if !arg.ends_with(".sock") {
            return Err("core arg path must be a socket path".to_string());
        }
        Ok(())
    }

    fn stop_core_locked(process: &mut Option<ManagedProcess>) {
        if let Some(mut managed) = process.take() {
            let _ = managed.child.kill();
            let _ = managed.child.wait();
        }
        *process = None;
    }

    pub fn stop_core() -> String {
        let mut process = PROCESS.lock().unwrap_or_else(|e| e.into_inner());
        stop_core_locked(&mut process);
        "".to_string()
    }

    fn sha256_file(file: &File) -> Result<String, Error> {
        let mut hasher = Sha256::new();
        let mut buffer = [0; HASH_BUFFER_SIZE];
        let mut reader = BufReader::new(file);

        loop {
            let bytes_read = reader.read(&mut buffer)?;
            if bytes_read == 0 {
                break;
            }
            hasher.update(&buffer[..bytes_read]);
        }

        Ok(format!("{:x}", hasher.finalize()))
    }
}

pub mod logs {
    use once_cell::sync::Lazy;
    use std::collections::VecDeque;
    use std::sync::{Arc, Mutex};

    const MAX_LOG_ENTRIES: usize = 100;

    static LOGS: Lazy<Arc<Mutex<VecDeque<String>>>> =
        Lazy::new(|| Arc::new(Mutex::new(VecDeque::with_capacity(MAX_LOG_ENTRIES))));

    pub fn log_message(message: String) {
        let mut log_buffer = LOGS.lock().unwrap_or_else(|e| e.into_inner());
        if log_buffer.len() == MAX_LOG_ENTRIES {
            log_buffer.pop_front();
        }
        log_buffer.push_back(message);
    }

    pub fn logs() -> Vec<String> {
        LOGS.lock()
            .unwrap_or_else(|e| e.into_inner())
            .iter()
            .cloned()
            .collect()
    }
}

pub mod process {
    use serde::{Deserialize, Serialize};

    #[derive(Debug, Deserialize, Serialize, Clone)]
    pub struct PriorityParams {
        pub process_name: String,
        pub enable: bool,
    }

    pub fn set_process_priority(process_name: &str, enable: bool) -> String {
        if ![env!("CORE_EXE_NAME"), env!("DEV_CORE_EXE_NAME")]
            .iter()
            .any(|name| name.eq_ignore_ascii_case(process_name))
        {
            return format!("Process {} is not allowed", process_name);
        }
        use windows::Win32::Foundation::CloseHandle;
        use windows::Win32::System::Diagnostics::ToolHelp::{
            CreateToolhelp32Snapshot, Process32FirstW, Process32NextW, PROCESSENTRY32W,
            TH32CS_SNAPPROCESS,
        };
        use windows::Win32::System::Threading::{
            OpenProcess, ProcessMemoryPriority, SetPriorityClass, SetProcessInformation,
            ABOVE_NORMAL_PRIORITY_CLASS, MEMORY_PRIORITY_INFORMATION, MEMORY_PRIORITY_NORMAL,
            NORMAL_PRIORITY_CLASS, PROCESS_SET_INFORMATION,
        };

        let priority_class = if enable {
            ABOVE_NORMAL_PRIORITY_CLASS
        } else {
            NORMAL_PRIORITY_CLASS
        };

        unsafe {
            let snapshot = match CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0) {
                Ok(s) => s,
                Err(e) => return format!("Failed to create snapshot: {}", e),
            };

            let mut entry = PROCESSENTRY32W {
                dwSize: std::mem::size_of::<PROCESSENTRY32W>() as u32,
                ..Default::default()
            };

            let mut found = false;

            if Process32FirstW(snapshot, &mut entry).is_ok() {
                loop {
                    let exe_name = String::from_utf16_lossy(&entry.szExeFile);
                    let exe_name = exe_name.trim_end_matches('\0');

                    if exe_name.eq_ignore_ascii_case(process_name) {
                        let process_handle = match OpenProcess(
                            PROCESS_SET_INFORMATION,
                            false,
                            entry.th32ProcessID,
                        ) {
                            Ok(h) => h,
                            Err(e) => {
                                crate::ops::logs::log_message(format!(
                                    "Failed to open process {}: {}",
                                    entry.th32ProcessID, e
                                ));
                                if Process32NextW(snapshot, &mut entry).is_err() {
                                    break;
                                }
                                continue;
                            }
                        };

                        match SetPriorityClass(process_handle, priority_class) {
                            Ok(_) => {
                                found = true;
                                crate::ops::logs::log_message(format!(
                                    "Set priority for {} (PID: {}) to {}",
                                    process_name,
                                    entry.th32ProcessID,
                                    if enable { "above normal" } else { "normal" }
                                ));
                            }
                            Err(e) => {
                                crate::ops::logs::log_message(format!(
                                    "Failed to set priority for {}: {}",
                                    process_name, e
                                ));
                            }
                        }

                        if enable {
                            let memory_priority = MEMORY_PRIORITY_INFORMATION {
                                MemoryPriority: MEMORY_PRIORITY_NORMAL,
                            };
                            if let Err(e) = SetProcessInformation(
                                process_handle,
                                ProcessMemoryPriority,
                                &memory_priority as *const MEMORY_PRIORITY_INFORMATION as _,
                                std::mem::size_of::<MEMORY_PRIORITY_INFORMATION>() as u32,
                            ) {
                                crate::ops::logs::log_message(format!(
                                    "Failed to set memory priority for {}: {}",
                                    process_name, e
                                ));
                            } else {
                                crate::ops::logs::log_message(format!(
                                    "Set memory priority for {} (PID: {}) to normal",
                                    process_name, entry.th32ProcessID
                                ));
                            }
                        }

                        let _ = CloseHandle(process_handle);
                    }

                    if Process32NextW(snapshot, &mut entry).is_err() {
                        break;
                    }
                }
            }

            let _ = CloseHandle(snapshot);

            if found {
                "".to_string()
            } else {
                format!("Process {} not found", process_name)
            }
        }
    }
}
