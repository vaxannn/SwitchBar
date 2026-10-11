import Cocoa
import SwiftUI
import IOKit.pwr_mgt
import CoreAudio

// MARK: - Liquid Glass App Themes
enum AppTheme: String, CaseIterable, Identifiable {
    case sequoiaFrost = "sequoia"
    case obsidianCyber = "obsidian"
    case visionSpatial = "vision"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sequoiaFrost: return "Sequoia Liquid Frost"
        case .obsidianCyber: return "Obsidian Cyber Glow"
        case .visionSpatial: return "VisionOS Spatial Glass"
        }
    }

    var subtitle: String {
        switch self {
        case .sequoiaFrost: return "Apple Cupertino frosted glass (Default)"
        case .obsidianCyber: return "Smoked obsidian glass with neon violet glow"
        case .visionSpatial: return "3D holographic bevel/emboss & spatial depth"
        }
    }
}

// MARK: - Native True Tone Manager (CoreBrightness Private Framework, 0% CPU)
@MainActor
final class TrueToneManager {
    static let shared = TrueToneManager()
    private var client: AnyObject?

    typealias GetBool = @convention(c) (AnyObject, Selector) -> Bool
    typealias SetBool = @convention(c) (AnyObject, Selector, Bool) -> Void

    private var getEnabledFunc: GetBool?
    private var setEnabledFunc: SetBool?
    private(set) var isSupported: Bool = false

    init() {
        dlopen("/System/Library/PrivateFrameworks/CoreBrightness.framework/CoreBrightness", RTLD_NOW)
        if let cls = NSClassFromString("CBTrueToneClient") as? NSObject.Type {
            let instance = cls.init()
            self.client = instance

            if let supportedImp = class_getMethodImplementation(cls, Selector(("supported"))) {
                let checkSupported = unsafeBitCast(supportedImp, to: GetBool.self)
                self.isSupported = checkSupported(instance, Selector(("supported")))
            }

            if let enabledImp = class_getMethodImplementation(cls, Selector(("enabled"))) {
                self.getEnabledFunc = unsafeBitCast(enabledImp, to: GetBool.self)
            }
            if let setImp = class_getMethodImplementation(cls, Selector(("setEnabled:"))) {
                self.setEnabledFunc = unsafeBitCast(setImp, to: SetBool.self)
            }
        }
    }

    var isEnabled: Bool {
        guard let client = client, let getEnabledFunc = getEnabledFunc else { return false }
        return getEnabledFunc(client, Selector(("enabled")))
    }

    func setEnabled(_ enable: Bool) {
        guard let client = client, let setEnabledFunc = setEnabledFunc else { return }
        setEnabledFunc(client, Selector(("setEnabled:")), enable)
    }
}

// MARK: - Screen Mirroring Manager (CoreGraphics & System AirPlay / Sidecar)
@MainActor
final class ScreenMirrorManager {
    static let shared = ScreenMirrorManager()

    var isMirroringActive: Bool {
        var onlineDisplays = [CGDirectDisplayID](repeating: 0, count: 16)
        var displayCount: UInt32 = 0
        CGGetOnlineDisplayList(16, &onlineDisplays, &displayCount)
        if displayCount > 1 {
            for i in 0..<Int(displayCount) {
                let d = onlineDisplays[i]
                if CGDisplayIsInMirrorSet(d) != 0 || CGDisplayMirrorsDisplay(d) != 0 {
                    return true
                }
            }
        }
        return false
    }

    func setMirroring(enabled: Bool, targetDevice: String) {
        var onlineDisplays = [CGDirectDisplayID](repeating: 0, count: 16)
        var displayCount: UInt32 = 0
        CGGetOnlineDisplayList(16, &onlineDisplays, &displayCount)

        let mainDisplay = CGMainDisplayID()
        var secondaryDisplay: CGDirectDisplayID?
        for i in 0..<Int(displayCount) {
            let d = onlineDisplays[i]
            if d != mainDisplay {
                secondaryDisplay = d
                break
            }
        }

        if let secondary = secondaryDisplay {
            var configRef: CGDisplayConfigRef?
            if CGBeginDisplayConfiguration(&configRef) == .success {
                if enabled {
                    CGConfigureDisplayMirrorOfDisplay(configRef, secondary, mainDisplay)
                } else {
                    CGConfigureDisplayMirrorOfDisplay(configRef, secondary, 0)
                }
                CGCompleteDisplayConfiguration(configRef, .permanently)
            }
        }

        // Trigger Shortcuts action (like "Mirror Mac to iPad" or user custom device)
        DispatchQueue.global(qos: .userInitiated).async {
            let deviceClean = targetDevice.trimmingCharacters(in: .whitespacesAndNewlines)
            let candidates = [
                "Mirror Mac to \(deviceClean)",
                "Mirror to \(deviceClean)",
                deviceClean
            ]

            let pList = Process()
            pList.executableURL = URL(fileURLWithPath: "/usr/bin/shortcuts")
            pList.arguments = ["list"]
            let pipe = Pipe()
            pList.standardOutput = pipe
            try? pList.run()
            pList.waitUntilExit()

            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            let output = String(data: data, encoding: .utf8) ?? ""
            let available = output.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }

            for candidate in candidates {
                if available.contains(candidate) {
                    let pRun = Process()
                    pRun.executableURL = URL(fileURLWithPath: "/usr/bin/shortcuts")
                    pRun.arguments = ["run", candidate]
                    try? pRun.run()
                    pRun.waitUntilExit()
                    break
                }
            }
        }
    }
}

// MARK: - Microphone Mute Manager (CoreAudio Native, 0% CPU)
@MainActor
final class MicrophoneManager {
    static let shared = MicrophoneManager()
    private var lastNonZeroVolume: Float32 = 0.5

    private func defaultInputDevice() -> AudioDeviceID {
        var defaultInputDeviceID = AudioDeviceID(0)
        var propertySize = UInt32(MemoryLayout<AudioDeviceID>.size)
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultInputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            0,
            nil,
            &propertySize,
            &defaultInputDeviceID
        )
        return defaultInputDeviceID
    }

    var isMuted: Bool {
        let dev = defaultInputDevice()
        guard dev != 0 else { return false }

        var mute: UInt32 = 0
        var muteSize = UInt32(MemoryLayout<UInt32>.size)
        var muteAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyMute,
            mScope: kAudioDevicePropertyScopeInput,
            mElement: kAudioObjectPropertyElementMain
        )
        let errMute = AudioObjectGetPropertyData(dev, &muteAddress, 0, nil, &muteSize, &mute)
        if errMute == 0 && mute == 1 {
            return true
        }

        var vol: Float32 = 0
        var volSize = UInt32(MemoryLayout<Float32>.size)
        var volAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyVolumeScalar,
            mScope: kAudioDevicePropertyScopeInput,
            mElement: kAudioObjectPropertyElementMain
        )
        let errVol = AudioObjectGetPropertyData(dev, &volAddress, 0, nil, &volSize, &vol)
        if errVol == 0 && vol < 0.01 {
            return true
        }

        return false
    }

    func setMuted(_ mute: Bool) {
        let dev = defaultInputDevice()
        guard dev != 0 else { return }

        // Set hardware mute if available
        var muteAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyMute,
            mScope: kAudioDevicePropertyScopeInput,
            mElement: kAudioObjectPropertyElementMain
        )
        var isMuteSettable: DarwinBoolean = false
        AudioObjectIsPropertySettable(dev, &muteAddress, &isMuteSettable)
        if isMuteSettable.boolValue {
            var muteVal: UInt32 = mute ? 1 : 0
            AudioObjectSetPropertyData(dev, &muteAddress, 0, nil, UInt32(MemoryLayout<UInt32>.size), &muteVal)
        }

        // Set volume scalar
        var volAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyVolumeScalar,
            mScope: kAudioDevicePropertyScopeInput,
            mElement: kAudioObjectPropertyElementMain
        )
        var isVolSettable: DarwinBoolean = false
        AudioObjectIsPropertySettable(dev, &volAddress, &isVolSettable)
        if isVolSettable.boolValue {
            if mute {
                var currentVol: Float32 = 0
                var currentSize = UInt32(MemoryLayout<Float32>.size)
                if AudioObjectGetPropertyData(dev, &volAddress, 0, nil, &currentSize, &currentVol) == 0 && currentVol > 0.01 {
                    lastNonZeroVolume = currentVol
                }
                var zeroVol: Float32 = 0
                AudioObjectSetPropertyData(dev, &volAddress, 0, nil, UInt32(MemoryLayout<Float32>.size), &zeroVol)
            } else {
                var restoreVol = max(0.2, min(1.0, lastNonZeroVolume))
                AudioObjectSetPropertyData(dev, &volAddress, 0, nil, UInt32(MemoryLayout<Float32>.size), &restoreVol)
            }
        }

        // Fallback to AppleScript
        DispatchQueue.global(qos: .userInitiated).async {
            let script = mute ? "set volume input volume 0" : "set volume input volume 75"
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
            p.arguments = ["-e", script]
            try? p.run()
        }
    }
}

// MARK: - Do Not Disturb / Focus Mode Manager (Live macOS State Detection & Reconciliation)
@MainActor
final class DoNotDisturbManager {
    static let shared = DoNotDisturbManager()

    private(set) var cachedStatus: Bool = {
        UserDefaults.standard.bool(forKey: "switchbar_dnd_active")
    }()

    var isEnabled: Bool {
        return cachedStatus
    }

    /// Queries the unified system log for donotdisturbd's active assertion state.
    /// Returns true if DND / Focus mode has active assertions, false if empty/inactive, or nil if unreadable.
    nonisolated static func querySystemDNDStatus() -> Bool? {
        func parseLog(duration: String) -> Bool? {
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/usr/bin/log")
            p.arguments = [
                "show",
                "--predicate", "process == \"donotdisturbd\" and eventMessage contains \"activeAssertionUUIDs=\"",
                "--last", duration,
                "--style", "compact"
            ]
            let pipe = Pipe()
            p.standardOutput = pipe
            try? p.run()
            p.waitUntilExit()

            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            guard let out = String(data: data, encoding: .utf8), !out.isEmpty else { return nil }
            guard let range = out.range(of: "activeAssertionUUIDs=(", options: .backwards) else { return nil }

            let snippet = String(out[range.lowerBound...])
            if snippet.contains("activeAssertionUUIDs=(\n)") || snippet.contains("activeAssertionUUIDs=()") {
                return false
            } else {
                return true
            }
        }

        if let fast = parseLog(duration: "5m") {
            return fast
        }
        return parseLog(duration: "2h")
    }

    /// Asynchronously refreshes the state from macOS ground truth without blocking UI
    func refreshLiveStatus(switchesManager: SystemSwitchesManager?) {
        Task.detached(priority: .userInitiated) {
            if let liveState = Self.querySystemDNDStatus() {
                await MainActor.run {
                    self.cachedStatus = liveState
                    UserDefaults.standard.set(liveState, forKey: "switchbar_dnd_active")
                    switchesManager?.isDoNotDisturb = liveState
                }
            }
        }
    }

    nonisolated private static func runShortcut() {
        let pList = Process()
        pList.executableURL = URL(fileURLWithPath: "/usr/bin/shortcuts")
        pList.arguments = ["list"]
        let pipe = Pipe()
        pList.standardOutput = pipe
        try? pList.run()
        pList.waitUntilExit()

        let output = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        let list = output.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }

        let candidates = ["Do Not Disturb", "Toggle Do Not Disturb", "Focus", "Set Focus", "DND", "Не беспокоить"]
        var target: String?
        for c in candidates {
            if list.contains(c) {
                target = c
                break
            }
        }

        if let targetShortcut = target {
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/usr/bin/shortcuts")
            p.arguments = ["run", targetShortcut]
            try? p.run()
            p.waitUntilExit()
        }
    }

    func setEnabled(_ enable: Bool, switchesManager: SystemSwitchesManager?) {
        // Immediate snappy UI update
        self.cachedStatus = enable
        UserDefaults.standard.set(enable, forKey: "switchbar_dnd_active")

        Task.detached(priority: .high) {
            // Check what macOS state is right now
            let current = Self.querySystemDNDStatus()

            // If macOS is already in the requested state, do NOT toggle
            if let current = current, current == enable {
                await MainActor.run {
                    switchesManager?.isDoNotDisturb = enable
                }
                return
            }

            // Otherwise, run the shortcut to change the state
            Self.runShortcut()

            // Wait 0.5s for donotdisturbd to record the state, then verify
            try? await Task.sleep(nanoseconds: 500_000_000)

            if let verified = Self.querySystemDNDStatus() {
                await MainActor.run {
                    self.cachedStatus = verified
                    UserDefaults.standard.set(verified, forKey: "switchbar_dnd_active")
                    switchesManager?.isDoNotDisturb = verified
                }
            }
        }
    }
}

// MARK: - System Switches Manager (Zero-Polling, Push Notification Driven)
@MainActor
final class SystemSwitchesManager: ObservableObject {
    @Published var isDarkMode: Bool = false
    @Published var hideDesktopIcons: Bool = false
    @Published var keepAwake: Bool = false
    @Published var showHiddenFiles: Bool = false
    @Published var isTrueTone: Bool = false
    @Published var isScreenMirroring: Bool = false
    @Published var isMuteMic: Bool = false
    @Published var isDoNotDisturb: Bool = false

    @Published var mirrorTargetDevice: String = {
        UserDefaults.standard.string(forKey: "switchbar_mirror_target") ?? "iPad"
    }() {
        didSet {
            UserDefaults.standard.set(mirrorTargetDevice, forKey: "switchbar_mirror_target")
        }
    }

    @Published var selectedTheme: AppTheme = {
        if let raw = UserDefaults.standard.string(forKey: "switchbar_selected_theme"),
           let theme = AppTheme(rawValue: raw) {
            return theme
        }
        return .sequoiaFrost
    }() {
        didSet {
            UserDefaults.standard.set(selectedTheme.rawValue, forKey: "switchbar_selected_theme")
        }
    }

    private var keepAwakeAssertionID: IOPMAssertionID = 0

    init() {
        refreshAll()
        setupListeners()
    }

    deinit {
        if keepAwakeAssertionID != 0 {
            IOPMAssertionRelease(keepAwakeAssertionID)
        }
    }

    func refreshAll() {
        self.isDarkMode = Self.queryDarkMode()
        self.hideDesktopIcons = Self.queryHideDesktop()
        self.showHiddenFiles = Self.queryShowHiddenFiles()
        self.isTrueTone = TrueToneManager.shared.isEnabled
        self.isScreenMirroring = ScreenMirrorManager.shared.isMirroringActive
        self.isMuteMic = MicrophoneManager.shared.isMuted
        self.isDoNotDisturb = DoNotDisturbManager.shared.isEnabled
        DoNotDisturbManager.shared.refreshLiveStatus(switchesManager: self)
    }

    private func setupListeners() {
        // Event-driven macOS system notification for dark mode change - 0% CPU polling
        DistributedNotificationCenter.default().addObserver(
            forName: NSNotification.Name("AppleInterfaceThemeChangedNotification"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.isDarkMode = SystemSwitchesManager.queryDarkMode()
            }
        }
    }

    // MARK: - Dark Mode
    static func queryDarkMode() -> Bool {
        CFPreferencesAppSynchronize(kCFPreferencesAnyApplication)
        if let mode = CFPreferencesCopyAppValue("AppleInterfaceStyle" as CFString, kCFPreferencesAnyApplication) as? String {
            return mode == "Dark"
        }
        return false
    }

    func setDarkMode(_ enabled: Bool) {
        self.isDarkMode = enabled
        DispatchQueue.global(qos: .userInitiated).async {
            let script = "tell application \"System Events\" to tell appearance preferences to set dark mode to \(enabled)"
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
            process.arguments = ["-e", script]
            try? process.run()
        }
    }

    // MARK: - Hide Desktop Icons
    static func queryHideDesktop() -> Bool {
        CFPreferencesAppSynchronize("com.apple.finder" as CFString)
        if let val = CFPreferencesCopyAppValue("CreateDesktop" as CFString, "com.apple.finder" as CFString) as? Bool {
            return !val
        }
        if let num = CFPreferencesCopyAppValue("CreateDesktop" as CFString, "com.apple.finder" as CFString) as? NSNumber {
            return !num.boolValue
        }
        return false
    }

    func setHideDesktopIcons(_ hide: Bool) {
        self.hideDesktopIcons = hide
        DispatchQueue.global(qos: .userInitiated).async {
            let createDesktop = !hide
            let p1 = Process()
            p1.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
            p1.arguments = ["write", "com.apple.finder", "CreateDesktop", "-bool", createDesktop ? "true" : "false"]
            try? p1.run()
            p1.waitUntilExit()

            let p2 = Process()
            p2.executableURL = URL(fileURLWithPath: "/usr/bin/killall")
            p2.arguments = ["Finder"]
            try? p2.run()
        }
    }

    // MARK: - Keep Awake (Pure macOS IOKit C API, 0% CPU, 0 Energy Impact)
    func setKeepAwake(_ enabled: Bool) {
        self.keepAwake = enabled
        if enabled {
            if keepAwakeAssertionID == 0 {
                var assertionID: IOPMAssertionID = 0
                let result = IOPMAssertionCreateWithName(
                    kIOPMAssertionTypePreventUserIdleSystemSleep as CFString,
                    IOPMAssertionLevel(kIOPMAssertionLevelOn),
                    "SwitchBar Keep Awake" as CFString,
                    &assertionID
                )
                if result == kIOReturnSuccess {
                    self.keepAwakeAssertionID = assertionID
                }
            }
        } else {
            if keepAwakeAssertionID != 0 {
                IOPMAssertionRelease(keepAwakeAssertionID)
                keepAwakeAssertionID = 0
            }
        }
    }

    // MARK: - Show Hidden Files
    static func queryShowHiddenFiles() -> Bool {
        CFPreferencesAppSynchronize("com.apple.finder" as CFString)
        if let val = CFPreferencesCopyAppValue("AppleShowAllFiles" as CFString, "com.apple.finder" as CFString) as? Bool {
            return val
        }
        if let num = CFPreferencesCopyAppValue("AppleShowAllFiles" as CFString, "com.apple.finder" as CFString) as? NSNumber {
            return num.boolValue
        }
        if let str = CFPreferencesCopyAppValue("AppleShowAllFiles" as CFString, "com.apple.finder" as CFString) as? String {
            return str == "YES" || str == "true" || str == "1"
        }
        return false
    }

    func setShowHiddenFiles(_ show: Bool) {
        self.showHiddenFiles = show
        DispatchQueue.global(qos: .userInitiated).async {
            let p1 = Process()
            p1.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
            p1.arguments = ["write", "com.apple.finder", "AppleShowAllFiles", "-bool", show ? "true" : "false"]
            try? p1.run()
            p1.waitUntilExit()

            let p2 = Process()
            p2.executableURL = URL(fileURLWithPath: "/usr/bin/killall")
            p2.arguments = ["Finder"]
            try? p2.run()
        }
    }

    // MARK: - True Tone
    func setTrueTone(_ enabled: Bool) {
        self.isTrueTone = enabled
        TrueToneManager.shared.setEnabled(enabled)
    }

    // MARK: - Screen Mirroring
    func setScreenMirroring(_ enabled: Bool) {
        self.isScreenMirroring = enabled
        ScreenMirrorManager.shared.setMirroring(enabled: enabled, targetDevice: mirrorTargetDevice)
    }

    func setMirrorTargetDevice(_ device: String) {
        self.mirrorTargetDevice = device
    }

    // MARK: - Mute Microphone
    func setMuteMic(_ mute: Bool) {
        self.isMuteMic = mute
        MicrophoneManager.shared.setMuted(mute)
    }

    // MARK: - Do Not Disturb
    func setDoNotDisturb(_ enabled: Bool) {
        self.isDoNotDisturb = enabled
        DoNotDisturbManager.shared.setEnabled(enabled, switchesManager: self)
    }
}

// MARK: - Vibrant Frosted Glass Background
struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material = .hudWindow
    var blendingMode: NSVisualEffectView.BlendingMode = .behindWindow

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        view.wantsLayer = true
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}

// MARK: - Modern Animated Switch Toggle (Zero Native KeyWindow Graying Bug, 0% CPU)
struct ModernToggle: View {
    @Binding var isOn: Bool
    var theme: AppTheme = .sequoiaFrost

    var body: some View {
        ZStack(alignment: isOn ? .trailing : .leading) {
            if isOn {
                switch theme {
                case .sequoiaFrost:
                    Color(red: 0.05, green: 0.50, blue: 1.0)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .frame(width: 34, height: 19)

                case .obsidianCyber:
                    LinearGradient(
                        colors: [Color(red: 0.0, green: 0.44, blue: 0.95), Color(red: 0.47, green: 0.16, blue: 0.79)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .frame(width: 34, height: 19)
                    .shadow(color: Color.purple.opacity(0.55), radius: 4)

                case .visionSpatial:
                    LinearGradient(
                        colors: [Color(red: 0.1, green: 0.55, blue: 1.0), Color(red: 0.0, green: 0.38, blue: 0.9)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .frame(width: 34, height: 19)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.white.opacity(0.35), lineWidth: 0.75)
                    )
                    .shadow(color: Color.blue.opacity(0.6), radius: 4)
                }
            } else {
                Color.white.opacity(theme == .obsidianCyber ? 0.12 : 0.16)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .frame(width: 34, height: 19)
            }

            Circle()
                .fill(Color.white)
                .frame(width: 15, height: 15)
                .shadow(color: Color.black.opacity(theme == .visionSpatial ? 0.4 : 0.3), radius: 1.5, x: 0, y: 1)
                .padding(.horizontal, 2)
        }
        .animation(.spring(response: 0.22, dampingFraction: 0.72), value: isOn)
    }
}

// MARK: - Hover State Manager (CLI Swift 6 Compatible)
class HoverState: ObservableObject {
    @Published var isHovered: Bool = false
}

// MARK: - Themed Badge Background
struct BadgeBackground: View {
    let isOn: Bool
    let theme: AppTheme

    var body: some View {
        if isOn {
            switch theme {
            case .sequoiaFrost:
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color(red: 0.05, green: 0.50, blue: 1.0).opacity(0.20))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .stroke(Color(red: 0.05, green: 0.50, blue: 1.0).opacity(0.45), lineWidth: 0.5)
                    )
            case .obsidianCyber:
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(LinearGradient(colors: [Color(red: 0.0, green: 0.43, blue: 1.0).opacity(0.35), Color(red: 0.35, green: 0.0, blue: 1.0).opacity(0.25)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .stroke(Color(red: 0.05, green: 0.50, blue: 1.0), lineWidth: 0.75)
                    )
                    .shadow(color: Color.blue.opacity(0.5), radius: 5)
            case .visionSpatial:
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(LinearGradient(colors: [Color(red: 0.1, green: 0.58, blue: 1.0), Color(red: 0.0, green: 0.32, blue: 0.85)], startPoint: .top, endPoint: .bottom))
                    .overlay(
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .stroke(Color.white.opacity(0.4), lineWidth: 0.75)
                    )
                    .shadow(color: Color.blue.opacity(0.55), radius: 4, y: 1.5)
            }
        } else {
            switch theme {
            case .sequoiaFrost:
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .stroke(Color.white.opacity(0.12), lineWidth: 0.5)
                    )
            case .obsidianCyber:
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color(red: 0.06, green: 0.08, blue: 0.13))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .stroke(Color.white.opacity(0.1), lineWidth: 0.75)
                    )
            case .visionSpatial:
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(Color.white.opacity(0.12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .stroke(Color.white.opacity(0.25), lineWidth: 0.75)
                    )
            }
        }
    }
}

// MARK: - Switch Row (Compact, Interactive Row, Luminous Icon & Apple-Clean)
struct SwitchRow: View {
    let iconName: String
    let title: String
    var subtitle: String? = nil
    @Binding var isOn: Bool
    var theme: AppTheme = .sequoiaFrost
    var onChange: (Bool) -> Void

    @StateObject private var hover = HoverState()

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.22, dampingFraction: 0.72)) {
                isOn.toggle()
            }
            onChange(isOn)
        }) {
            HStack(spacing: 10) {
                // Sleek Icon Badge with active luminescence
                ZStack {
                    BadgeBackground(isOn: isOn, theme: theme)
                        .frame(width: 25, height: 25)

                    Image(systemName: iconName)
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(
                            isOn
                                ? (theme == .visionSpatial ? Color.white : (theme == .obsidianCyber ? Color(red: 0.38, green: 0.72, blue: 1.0) : Color(red: 0.28, green: 0.70, blue: 1.0)))
                                : Color.white.opacity(theme == .obsidianCyber ? 0.75 : 0.85)
                        )
                }

                // Text Labels
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.95))
                        .lineLimit(1)

                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.system(size: 9.5))
                            .foregroundColor(Color.white.opacity(0.48))
                            .lineLimit(1)
                    }
                }

                Spacer(minLength: 4)

                // Modern Crisp Toggle Switch
                ModernToggle(isOn: $isOn, theme: theme)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, subtitle == nil ? 3.5 : 2.5)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(hover.isHovered ? (theme == .obsidianCyber ? Color.white.opacity(0.06) : Color.white.opacity(0.08)) : Color.clear)
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            hover.isHovered = hovering
        }
    }
}

// MARK: - Footer Icon Button
struct FooterIconButton: View {
    let icon: String
    let help: String
    let action: () -> Void

    @StateObject private var hover = HoverState()

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 10.5, weight: .medium))
                .foregroundColor(hover.isHovered ? Color.white.opacity(0.9) : Color.white.opacity(0.38))
                .frame(width: 20, height: 20)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(hover.isHovered ? Color.white.opacity(0.12) : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            hover.isHovered = hovering
        }
    }
}

// MARK: - Popover Content View (Translucent, Compact, Instant-Load)
struct PopoverContentView: View {
    @ObservedObject var switches: SystemSwitchesManager

    var body: some View {
        ZStack {
            // Theme Backgrounds
            switch switches.selectedTheme {
            case .sequoiaFrost:
                VisualEffectView(material: .hudWindow, blendingMode: .behindWindow)
                    .ignoresSafeArea()

                LinearGradient(
                    colors: [Color.white.opacity(0.07), Color.clear, Color.black.opacity(0.06)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

            case .obsidianCyber:
                VisualEffectView(material: .hudWindow, blendingMode: .behindWindow)
                    .ignoresSafeArea()

                Color(red: 0.04, green: 0.05, blue: 0.08).opacity(0.78)
                    .ignoresSafeArea()

                LinearGradient(
                    colors: [Color.blue.opacity(0.10), Color.purple.opacity(0.06), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

            case .visionSpatial:
                VisualEffectView(material: .hudWindow, blendingMode: .behindWindow)
                    .ignoresSafeArea()

                LinearGradient(
                    colors: [Color.white.opacity(0.20), Color.white.opacity(0.02), Color.black.opacity(0.16)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            }

            VStack(spacing: 0) {
                // Switches List (Compact, zero wasted space)
                VStack(spacing: 2) {
                    SwitchRow(
                        iconName: "square.grid.3x3.fill",
                        title: "Hide Desktop Icons",
                        isOn: $switches.hideDesktopIcons,
                        theme: switches.selectedTheme
                    ) { val in
                        switches.setHideDesktopIcons(val)
                    }

                    SwitchRow(
                        iconName: "moon.stars.fill",
                        title: "Dark Mode",
                        isOn: $switches.isDarkMode,
                        theme: switches.selectedTheme
                    ) { val in
                        switches.setDarkMode(val)
                    }

                    SwitchRow(
                        iconName: "sun.max.fill",
                        title: "True Tone",
                        subtitle: "Auto-adapt color",
                        isOn: $switches.isTrueTone,
                        theme: switches.selectedTheme
                    ) { val in
                        switches.setTrueTone(val)
                    }

                    SwitchRow(
                        iconName: "moon.fill",
                        title: "Do Not Disturb",
                        subtitle: switches.isDoNotDisturb ? "Active" : "Apple Focus",
                        isOn: $switches.isDoNotDisturb,
                        theme: switches.selectedTheme
                    ) { val in
                        switches.setDoNotDisturb(val)
                    }

                    SwitchRow(
                        iconName: "mic.slash.fill",
                        title: "Mute Microphone",
                        subtitle: "System input: 0%",
                        isOn: $switches.isMuteMic,
                        theme: switches.selectedTheme
                    ) { val in
                        switches.setMuteMic(val)
                    }

                    SwitchRow(
                        iconName: "cup.and.saucer.fill",
                        title: "Keep Awake",
                        subtitle: "Indefinitely",
                        isOn: $switches.keepAwake,
                        theme: switches.selectedTheme
                    ) { val in
                        switches.setKeepAwake(val)
                    }

                    SwitchRow(
                        iconName: "rectangle.on.rectangle",
                        title: "Screen Mirroring",
                        subtitle: "To: \(switches.mirrorTargetDevice)",
                        isOn: $switches.isScreenMirroring,
                        theme: switches.selectedTheme
                    ) { val in
                        switches.setScreenMirroring(val)
                    }

                    SwitchRow(
                        iconName: "eye.fill",
                        title: "Show Hidden Files",
                        isOn: $switches.showHiddenFiles,
                        theme: switches.selectedTheme
                    ) { val in
                        switches.setShowHiddenFiles(val)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.top, 10)

                Spacer(minLength: 4)

                // Ultra-thin subtle divider line
                Divider()
                    .background(Color.white.opacity(switches.selectedTheme == .visionSpatial ? 0.12 : 0.08))
                    .padding(.horizontal, 12)
                    .padding(.top, 3)
                    .padding(.bottom, 2)

                // Ultra-compact minimal footer
                HStack(spacing: 6) {
                    Text("SwitchBar")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.35))

                    Spacer()

                    // Settings Button
                    FooterIconButton(icon: "gearshape", help: "Settings (Կարգավորումներ)") {
                        AppDelegate.shared.openSettingsWindow()
                    }

                    // Quit Button
                    FooterIconButton(icon: "power", help: "Փակել SwitchBar-ը") {
                        NSApplication.shared.terminate(nil)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
            }
        }
        .frame(width: 260, height: 335)
        .preferredColorScheme(.dark)
        .onAppear {
            switches.refreshAll()
        }
    }
}

// MARK: - Settings Helper Components
struct SettingsSection<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Color.white.opacity(0.45))
                .padding(.horizontal, 4)

            VStack(alignment: .leading, spacing: 0) {
                content
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.04))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
                    )
            )
        }
    }
}

struct SettingsSwitchItem: View {
    let icon: String
    let title: String
    let desc: String
    @Binding var isOn: Bool
    var theme: AppTheme = .sequoiaFrost
    var onChange: (Bool) -> Void

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.22, dampingFraction: 0.72)) {
                isOn.toggle()
            }
            onChange(isOn)
        }) {
            HStack(spacing: 12) {
                ZStack {
                    BadgeBackground(isOn: isOn, theme: theme)
                        .frame(width: 28, height: 28)

                    Image(systemName: icon)
                        .font(.system(size: 13.5))
                        .foregroundColor(
                            isOn
                                ? (theme == .visionSpatial ? Color.white : (theme == .obsidianCyber ? Color(red: 0.38, green: 0.72, blue: 1.0) : Color(red: 0.28, green: 0.70, blue: 1.0)))
                                : Color.white.opacity(theme == .obsidianCyber ? 0.75 : 0.9)
                        )
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white)

                    Text(desc)
                        .font(.system(size: 11))
                        .foregroundColor(Color.white.opacity(0.55))
                }

                Spacer()

                ModernToggle(isOn: $isOn, theme: theme)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Theme Selection Card
struct ThemeSelectionCard: View {
    let theme: AppTheme
    let isSelected: Bool
    let action: () -> Void

    @StateObject private var hover = HoverState()

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                // Miniature visual preview badge
                ZStack {
                    switch theme {
                    case .sequoiaFrost:
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color(red: 0.05, green: 0.50, blue: 1.0).opacity(0.2))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(Color(red: 0.05, green: 0.50, blue: 1.0).opacity(0.4), lineWidth: 0.75)
                            )
                            .frame(width: 32, height: 32)

                        Image(systemName: "macwindow")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(red: 0.28, green: 0.70, blue: 1.0))

                    case .obsidianCyber:
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(LinearGradient(colors: [Color(red: 0.0, green: 0.43, blue: 1.0).opacity(0.4), Color(red: 0.4, green: 0.0, blue: 1.0).opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(Color(red: 0.05, green: 0.50, blue: 1.0), lineWidth: 0.75)
                            )
                            .frame(width: 32, height: 32)

                        Image(systemName: "sparkles")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(red: 0.38, green: 0.72, blue: 1.0))

                    case .visionSpatial:
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(LinearGradient(colors: [Color(red: 0.1, green: 0.58, blue: 1.0), Color(red: 0.0, green: 0.32, blue: 0.85)], startPoint: .top, endPoint: .bottom))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(Color.white.opacity(0.45), lineWidth: 0.75)
                            )
                            .frame(width: 32, height: 32)

                        Image(systemName: "cube.transparent")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white)
                    }
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(theme.title)
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundColor(.white)

                        if theme == .sequoiaFrost {
                            Text("DEFAULT")
                                .font(.system(size: 8.5, weight: .bold))
                                .foregroundColor(Color(red: 0.2, green: 0.65, blue: 1.0))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1.5)
                                .background(Color.blue.opacity(0.18))
                                .cornerRadius(4)
                        }
                    }

                    Text(theme.subtitle)
                        .font(.system(size: 10.5))
                        .foregroundColor(Color.white.opacity(0.55))
                }

                Spacer()

                // Selection checkmark
                ZStack {
                    Circle()
                        .stroke(isSelected ? Color(red: 0.05, green: 0.50, blue: 1.0) : Color.white.opacity(0.2), lineWidth: 1.5)
                        .frame(width: 18, height: 18)

                    if isSelected {
                        Circle()
                            .fill(Color(red: 0.05, green: 0.50, blue: 1.0))
                            .frame(width: 10, height: 10)
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isSelected ? Color.white.opacity(0.08) : (hover.isHovered ? Color.white.opacity(0.04) : Color.clear))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(isSelected ? Color(red: 0.05, green: 0.50, blue: 1.0).opacity(0.5) : Color.clear, lineWidth: 1)
                    )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hover.isHovered = $0 }
    }
}

// MARK: - Settings / Main App Window View
struct SettingsView: View {
    @ObservedObject var switchesManager: SystemSwitchesManager

    var body: some View {
        ZStack {
            VisualEffectView(material: .hudWindow, blendingMode: .behindWindow)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header Bar with App Icon & Title
                HStack(spacing: 14) {
                    if let appIcon = NSImage(named: "AppIcon") ?? NSImage(contentsOfFile: Bundle.main.path(forResource: "AppIcon", ofType: "png") ?? "") {
                        Image(nsImage: appIcon)
                            .resizable()
                            .frame(width: 44, height: 44)
                            .cornerRadius(10)
                    } else {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(LinearGradient(colors: [Color.blue, Color.purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 44, height: 44)
                            Image(systemName: "switch.2")
                                .font(.system(size: 20))
                                .foregroundColor(.white)
                        }
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("SwitchBar")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)

                        Text("Version 1.0 • macOS Menu Bar Controls")
                            .font(.system(size: 11))
                            .foregroundColor(Color.white.opacity(0.55))
                    }

                    Spacer()
                }
                .padding(.horizontal, 22)
                .padding(.top, 20)
                .padding(.bottom, 12)

                Divider()
                    .background(Color.white.opacity(0.1))

                // Scrollable Content
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        // Section: Liquid Glass Theme Selection
                        SettingsSection(title: "Liquid Glass Design (Դիզայն և Ոճ)") {
                            VStack(spacing: 6) {
                                ForEach(AppTheme.allCases) { theme in
                                    ThemeSelectionCard(
                                        theme: theme,
                                        isSelected: switchesManager.selectedTheme == theme
                                    ) {
                                        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                                            switchesManager.selectedTheme = theme
                                        }
                                    }
                                }
                            }
                        }

                        // Section: Screen Mirroring Target Device
                        SettingsSection(title: "Screen Mirroring Target (Միրորինգի սարք)") {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Ընտրեք կամ նշեք սարքը, որին SwitchBar-ը կմիանա Screen Mirroring-ը սեղմելիս։ Այն կհիշվի և ավտոմատ կօգտագործվի։")
                                    .font(.system(size: 11))
                                    .foregroundColor(Color.white.opacity(0.6))
                                    .lineSpacing(2)

                                HStack(spacing: 8) {
                                    ForEach(["iPad", "Apple TV", "Smart TV"], id: \.self) { preset in
                                        Button(action: {
                                            withAnimation(.spring(response: 0.2, dampingFraction: 0.75)) {
                                                switchesManager.mirrorTargetDevice = preset
                                            }
                                        }) {
                                            HStack(spacing: 5) {
                                                Image(systemName: preset == "iPad" ? "ipad" : (preset == "Apple TV" ? "appletv" : "tv"))
                                                    .font(.system(size: 11))
                                                Text(preset)
                                                    .font(.system(size: 11.5, weight: switchesManager.mirrorTargetDevice == preset ? .semibold : .regular))
                                            }
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(
                                                RoundedRectangle(cornerRadius: 6)
                                                    .fill(switchesManager.mirrorTargetDevice == preset ? Color(red: 0.05, green: 0.50, blue: 1.0) : Color.white.opacity(0.08))
                                            )
                                            .foregroundColor(.white)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }

                                HStack(spacing: 8) {
                                    Text("Անհատական սարք:")
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundColor(Color.white.opacity(0.7))

                                    TextField("Օր․՝ iPad-ս", text: $switchesManager.mirrorTargetDevice)
                                        .textFieldStyle(.roundedBorder)
                                        .font(.system(size: 11.5))
                                }
                            }
                        }

                        // Section: Active Switches
                        SettingsSection(title: "Active Switches") {
                            VStack(spacing: 12) {
                                SettingsSwitchItem(
                                    icon: "square.grid.3x3.fill",
                                    title: "Hide Desktop Icons",
                                    desc: "Quickly hide or show icons on the desktop",
                                    isOn: $switchesManager.hideDesktopIcons,
                                    theme: switchesManager.selectedTheme
                                ) { val in
                                    switchesManager.setHideDesktopIcons(val)
                                }

                                Divider().background(Color.white.opacity(0.06))

                                SettingsSwitchItem(
                                    icon: "moon.stars.fill",
                                    title: "Dark Mode",
                                    desc: "Toggle macOS Dark and Light appearance",
                                    isOn: $switchesManager.isDarkMode,
                                    theme: switchesManager.selectedTheme
                                ) { val in
                                    switchesManager.setDarkMode(val)
                                }

                                Divider().background(Color.white.opacity(0.06))

                                SettingsSwitchItem(
                                    icon: "sun.max.fill",
                                    title: "True Tone",
                                    desc: "Automatically adapt display colors to ambient light",
                                    isOn: $switchesManager.isTrueTone,
                                    theme: switchesManager.selectedTheme
                                ) { val in
                                    switchesManager.setTrueTone(val)
                                }

                                Divider().background(Color.white.opacity(0.06))

                                SettingsSwitchItem(
                                    icon: "moon.fill",
                                    title: "Do Not Disturb",
                                    desc: "Silence incoming notifications and focus without interruptions",
                                    isOn: $switchesManager.isDoNotDisturb,
                                    theme: switchesManager.selectedTheme
                                ) { val in
                                    switchesManager.setDoNotDisturb(val)
                                }

                                Divider().background(Color.white.opacity(0.06))

                                SettingsSwitchItem(
                                    icon: "mic.slash.fill",
                                    title: "Mute Microphone",
                                    desc: "Instantly mute system-wide microphone input (0% volume)",
                                    isOn: $switchesManager.isMuteMic,
                                    theme: switchesManager.selectedTheme
                                ) { val in
                                    switchesManager.setMuteMic(val)
                                }

                                Divider().background(Color.white.opacity(0.06))

                                SettingsSwitchItem(
                                    icon: "cup.and.saucer.fill",
                                    title: "Keep Awake",
                                    desc: "Prevent Mac from sleeping while working",
                                    isOn: $switchesManager.keepAwake,
                                    theme: switchesManager.selectedTheme
                                ) { val in
                                    switchesManager.setKeepAwake(val)
                                }

                                Divider().background(Color.white.opacity(0.06))

                                SettingsSwitchItem(
                                    icon: "rectangle.on.rectangle",
                                    title: "Screen Mirroring",
                                    desc: "Mirror display to \(switchesManager.mirrorTargetDevice)",
                                    isOn: $switchesManager.isScreenMirroring,
                                    theme: switchesManager.selectedTheme
                                ) { val in
                                    switchesManager.setScreenMirroring(val)
                                }

                                Divider().background(Color.white.opacity(0.06))

                                SettingsSwitchItem(
                                    icon: "eye.fill",
                                    title: "Show Hidden Files",
                                    desc: "Reveal hidden dotfiles and system files in Finder",
                                    isOn: $switchesManager.showHiddenFiles,
                                    theme: switchesManager.selectedTheme
                                ) { val in
                                    switchesManager.setShowHiddenFiles(val)
                                }
                            }
                        }

                        // Section: Preferences
                        SettingsSection(title: "Preferences") {
                            HStack {
                                Label("Menu Bar Shortcut", systemImage: "keyboard")
                                    .font(.system(size: 12.5))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("Right-Click on Menu Bar")
                                    .font(.system(size: 11.5, weight: .medium))
                                    .foregroundColor(Color.white.opacity(0.45))
                            }
                        }
                    }
                    .padding(20)
                }
            }
        }
        .frame(width: 500, height: 640)
        .preferredColorScheme(.dark)
    }
}

// MARK: - App Entrypoint & Delegate
@MainActor
@main
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    static let shared = AppDelegate()

    static func main() {
        let app = NSApplication.shared
        app.delegate = AppDelegate.shared
        app.finishLaunching()
        app.run()
    }

    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var settingsWindow: NSWindow?
    private let switchesManager = SystemSwitchesManager()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        // Status Item in macOS Menu Bar
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            if let image = NSImage(systemSymbolName: "switch.2", accessibilityDescription: "SwitchBar") {
                image.isTemplate = true
                button.image = image
            }
            button.action = #selector(handleStatusItemClick(_:))
            button.target = self
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        // Native Translucent Popover
        let pop = NSPopover()
        pop.contentSize = NSSize(width: 260, height: 335)
        pop.behavior = .transient
        pop.animates = false
        pop.appearance = NSAppearance(named: .vibrantDark)

        let hostingController = NSHostingController(
            rootView: PopoverContentView(switches: switchesManager)
        )
        hostingController.view.wantsLayer = true
        hostingController.view.layer?.backgroundColor = NSColor.clear.cgColor
        pop.contentViewController = hostingController

        self.popover = pop
    }

    @objc func handleStatusItemClick(_ sender: AnyObject?) {
        if let event = NSApp.currentEvent, event.type == .rightMouseUp {
            let menu = NSMenu()
            
            // Title
            let titleItem = NSMenuItem(title: "SwitchBar", action: nil, keyEquivalent: "")
            titleItem.isEnabled = false
            menu.addItem(titleItem)
            
            menu.addItem(NSMenuItem.separator())

            // Settings... (Right before Quit)
            let settingsItem = NSMenuItem(title: "Settings...", action: #selector(openSettingsWindow), keyEquivalent: ",")
            settingsItem.target = self
            menu.addItem(settingsItem)

            menu.addItem(NSMenuItem.separator())
            
            // Quit
            let quitItem = NSMenuItem(title: "Quit SwitchBar", action: #selector(quitApp), keyEquivalent: "q")
            quitItem.target = self
            menu.addItem(quitItem)

            statusItem.menu = menu
            statusItem.button?.performClick(nil)
            DispatchQueue.main.async { [weak self] in
                self?.statusItem.menu = nil
            }
            return
        }

        // Left-click toggles popover
        guard let button = statusItem.button else { return }

        if popover.isShown {
            popover.performClose(sender)
        } else {
            switchesManager.refreshAll()
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    @objc func openSettingsWindow() {
        if popover.isShown {
            popover.performClose(nil)
        }

        NSApp.setActivationPolicy(.regular)

        if let win = settingsWindow {
            win.makeKeyAndOrderFront(nil)
            win.orderFrontRegardless()
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let settingsView = SettingsView(switchesManager: switchesManager)
        let hosting = NSHostingController(rootView: settingsView)

        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 500, height: 640),
            styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        win.title = "SwitchBar Settings"
        win.titlebarAppearsTransparent = true
        win.titleVisibility = .visible
        win.isReleasedWhenClosed = false
        win.delegate = self
        win.center()
        win.contentViewController = hosting

        self.settingsWindow = win
        win.makeKeyAndOrderFront(nil)
        win.orderFrontRegardless()
        NSApp.activate(ignoringOtherApps: true)
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }

    @objc func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}
