import AppKit

/// Menu-bar agents launched directly (Xcode Run, scripts, `open -n`) bypass LaunchServices
/// dedupe and each adds its own status item. Last launch wins: hand over from older instances.
func takeOverFromExistingInstances() {
    guard let bundleID = Bundle.main.bundleIdentifier else { return }
    let others = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
        .filter { $0.processIdentifier != getpid() }
    guard !others.isEmpty else { return }

    for running in others {
        running.terminate()
    }
    // Give them a moment to exit gracefully, then force.
    let deadline = Date().addingTimeInterval(1.5)
    while Date() < deadline, others.contains(where: { !$0.isTerminated }) {
        RunLoop.current.run(until: Date().addingTimeInterval(0.05))
    }
    for running in others where !running.isTerminated {
        running.forceTerminate()
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
if CommandLine.arguments.contains("--smoke-retile") {
    delegate.smokeRetileAndQuit = true
}
app.delegate = delegate
app.setActivationPolicy(.accessory)
// Smoke runs are short-lived probes; don't disturb the installed instance.
if !delegate.smokeRetileAndQuit {
    takeOverFromExistingInstances()
}
app.run()