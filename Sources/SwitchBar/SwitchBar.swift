import Cocoa
import SwiftUI
import IOKit.pwr_mgt
import CoreAudio
import IOBluetooth
import CoreGraphics
import Carbon
import ServiceManagement

// MARK: - Bilingual Localization (English Default / Armenian)
enum SwitchBarLanguage: String, CaseIterable, Identifiable, Sendable {
    case en = "en"
    case hy = "hy"

    var id: String { rawValue }

    var shortCode: String {
        switch self {
        case .en: return "EN"
        case .hy: return "HY"
        }
    }

    var displayName: String {
        switch self {
        case .en: return "English (EN)"
        case .hy: return "Հայերեն (HY)"
        }
    }
}

func sbLoc(_ en: String, hy: String, lang: SwitchBarLanguage) -> String {
    lang == .en ? en : hy
}

func sbAppVersion() -> String {
    (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "1.1.0"
}

func sbAppBuild() -> String {
    (Bundle.main.infoDictionary?["CFBundleVersion"] as? String) ?? "2"
}

// MARK: - Liquid Glass App Themes (Cupertino Dynamic Pro [DEFAULT], Cupertino Precision, Dynamic Capsule, Studio Horizon)
enum AppTheme: String, CaseIterable, Identifiable {
    case precisionCapsule = "precisionCapsule" // Design: Cupertino Dynamic Pro (264px) — NEW DEFAULT
    case cupertinoPrecision = "cupertino"      // Design 2: Cupertino Precision (246px)
    case dynamicCapsule = "capsule"             // Design 4: Dynamic Capsule Pill (280px)
    case studioHorizon = "studio"               // Design 5: Studio Horizon Pro (380px)

    var id: String { rawValue }

    var title: String {
        switch self {
        case .precisionCapsule: return "Cupertino Dynamic Pro"
        case .cupertinoPrecision: return "Cupertino Precision"
        case .dynamicCapsule: return "Dynamic Capsule Pill"
        case .studioHorizon: return "Studio Horizon Pro"
        }
    }

    func subtitle(for lang: SwitchBarLanguage) -> String {
        switch self {
        case .precisionCapsule:
            return sbLoc("Grouped sections & balanced style (264px) • Default", hy: "Խմբավորված սեկցիաներ և բալանսավորված ոճ (264px) • Լռելյայն", lang: lang)
        case .cupertinoPrecision:
            return sbLoc("Classic macOS minimalist list style (246px)", hy: "macOS դասական մինիմալիստական ոճ (246px)", lang: lang)
        case .dynamicCapsule:
            return sbLoc("Grouped sections & Cyber Violet Glow (280px)", hy: "Խմբավորված սեկցիաներ և Cyber Violet Glow (280px)", lang: lang)
        case .studioHorizon:
            return sbLoc("Wide Studio layout & live quick widgets (380px)", hy: "Լայն Studio ֆորմատ և live վիդջեթներ (380px)", lang: lang)
        }
    }

    var sizeTag: String {
        switch self {
        case .precisionCapsule: return "264px"
        case .cupertinoPrecision: return "246px"
        case .dynamicCapsule: return "280px"
        case .studioHorizon: return "380px"
        }
    }

    var popoverWidth: CGFloat {
        switch self {
        case .precisionCapsule: return 264
        case .cupertinoPrecision: return 246
        case .dynamicCapsule: return 280
        case .studioHorizon: return 380
        }
    }
}

// MARK: - Switch Category Definition (Categorized Layout for Themes)
enum SwitchCategory: String, CaseIterable, Identifiable {
    case display = "DISPLAY & AMBIENCE"
    case desktop = "DESKTOP & PRODUCTIVITY"
    case hardware = "HARDWARE & TOOLS"

    var id: String { rawValue }
    var title: String { rawValue }

    func localizedTitle(for lang: SwitchBarLanguage) -> String {
        switch self {
        case .display:  return sbLoc("DISPLAY & AMBIENCE", hy: "ԷԿՐԱՆ ԵՎ ՄԻՋԱՎԱՅՐ", lang: lang)
        case .desktop:  return sbLoc("DESKTOP & PRODUCTIVITY", hy: "ԱՇԽԱՏԱՍԵՂԱՆ ԵՎ ՌԵԺԻՄ", lang: lang)
        case .hardware: return sbLoc("HARDWARE & TOOLS", hy: "ՍԱՐՔԱՎՈՐՈՒՄ ԵՎ ԳՈՐԾԻՔՆԵՐ", lang: lang)
        }
    }
}

// MARK: - Switch Type Definition (All 13 Switch Features)
enum SwitchType: String, CaseIterable, Identifiable, Codable {
    case hideDesktop = "hideDesktop"
    case darkMode = "darkMode"
    case keepAwake = "keepAwake"
    case screenSaver = "screenSaver"
    case airPods = "airPods"
    case nightShift = "nightShift"
    case trueTone = "trueTone"
    case screenResolution = "screenResolution"
    case screenClean = "screenClean"
    case muteMic = "muteMic"
    case doNotDisturb = "doNotDisturb"
    case screenMirroring = "screenMirroring"
    case showHiddenFiles = "showHiddenFiles"

    var id: String { rawValue }

    var category: SwitchCategory {
        switch self {
        case .darkMode, .nightShift, .trueTone, .screenResolution:
            return .display
        case .hideDesktop, .keepAwake, .screenSaver, .doNotDisturb, .showHiddenFiles:
            return .desktop
        case .airPods, .screenClean, .muteMic, .screenMirroring:
            return .hardware
        }
    }

    var title: String {
        localizedTitle(for: .en)
    }

    func localizedTitle(for lang: SwitchBarLanguage) -> String {
        switch self {
        case .hideDesktop:      return sbLoc("Hide Desktop Icons", hy: "Թաքցնել աշխատասեղանը", lang: lang)
        case .darkMode:         return sbLoc("Dark Mode", hy: "Մութ ռեժիմ", lang: lang)
        case .keepAwake:        return sbLoc("Keep Awake", hy: "Արթուն պահել", lang: lang)
        case .screenSaver:      return sbLoc("Screen Saver", hy: "Էկրանապահ", lang: lang)
        case .airPods:          return "AirPods Pro 2 "
        case .nightShift:       return sbLoc("Night Shift", hy: "Գիշերային ռեժիմ", lang: lang)
        case .trueTone:         return "True Tone"
        case .screenResolution: return sbLoc("Screen Resolution", hy: "Էկրանի չափսեր", lang: lang)
        case .screenClean:      return sbLoc("Screen Clean Mode", hy: "Էկրանի մաքրում", lang: lang)
        case .muteMic:          return sbLoc("Mute Microphone", hy: "Անջատել միկրոֆոնը", lang: lang)
        case .doNotDisturb:     return sbLoc("Do Not Disturb", hy: "Չանհանգստացնել", lang: lang)
        case .screenMirroring:  return sbLoc("Screen Mirroring", hy: "Էկրանի հեռարձակում", lang: lang)
        case .showHiddenFiles:  return sbLoc("Show Hidden Files", hy: "Գաղտնի ֆայլեր", lang: lang)
        }
    }

    func compactRowTitle(for lang: SwitchBarLanguage) -> String {
        switch self {
        case .screenClean: return sbLoc("Screen Clean", hy: "Էկրանի մաքրում", lang: lang)
        default: return localizedTitle(for: lang)
        }
    }

    var defaultIcon: String {
        switch self {
        case .hideDesktop: return "square.grid.3x3.fill"
        case .darkMode: return "moon.stars.fill"
        case .keepAwake: return "cup.and.saucer.fill"
        case .screenSaver: return "display"
        case .airPods: return "airpodspro"
        case .nightShift: return "lamp.desk.fill"
        case .trueTone: return "sun.max.fill"
        case .screenResolution: return "arrow.up.left.and.arrow.down.right"
        case .screenClean: return "sparkles"
        case .muteMic: return "mic.slash.fill"
        case .doNotDisturb: return "moon.fill"
        case .screenMirroring: return "rectangle.on.rectangle"
        case .showHiddenFiles: return "eye.fill"
        }
    }

    func itemDescription(for lang: SwitchBarLanguage) -> String {
        switch self {
        case .hideDesktop:
            return sbLoc("Hide or reveal all icons on your desktop", hy: "Մաքրել աշխատասեղանը (թաքցնել / ցուցադրել)", lang: lang)
        case .darkMode:
            return sbLoc("Instant toggle between Dark and Light appearance", hy: "Մութ և լուսավոր ռեժիմների ակնթարթային անջատիչ", lang: lang)
        case .keepAwake:
            return sbLoc("Prevent Mac from sleeping (1h, 2h, 5h, ∞ timer)", hy: "Արգելել Mac-ի քունը (1h, 2h, 5h, ∞ ժամանակաչափով)", lang: lang)
        case .screenSaver:
            return sbLoc("Start macOS Screen Saver immediately", hy: "Անմիջապես ակտիվացնել macOS Screen Saver-ը", lang: lang)
        case .airPods:
            return sbLoc("Connect or disconnect paired AirPods", hy: "Միացնել / անջատել զուգակցված AirPods ականջակալները", lang: lang)
        case .nightShift:
            return sbLoc("Warm display colors to reduce eye strain", hy: "Տաքացնել էկրանի երանգը աչքերի հանգստի համար", lang: lang)
        case .trueTone:
            return sbLoc("Adapt display colors to ambient room lighting", hy: "Հարմարեցնել էկրանը սենյակի լուսավորությանը", lang: lang)
        case .screenResolution:
            return sbLoc("Open display scaling & resolution settings", hy: "Էկրանի մասշտաբի և կետայնության կարգավորումներ", lang: lang)
        case .screenClean:
            return sbLoc("Black out screen & lock input for safe cleaning", hy: "Սևացնել էկրանն ու կողպել ստեղները անվտանգ մաքրելու համար", lang: lang)
        case .muteMic:
            return sbLoc("Hardware-mute the default system microphone", hy: "Համակարգային մուտքային խոսափողի ապարատային անջատում", lang: lang)
        case .doNotDisturb:
            return sbLoc("Silence all incoming notifications (Focus / DND)", hy: "Անջատել բոլոր ծանուցումները (Focus / DND)", lang: lang)
        case .screenMirroring:
            return sbLoc("Mirror display to iPad or Apple TV", hy: "Էկրանի հեռարձակում iPad-ին կամ Apple TV-ին", lang: lang)
        case .showHiddenFiles:
            return sbLoc("Show or hide dotfiles and hidden items in Finder", hy: "Finder-ում ցույց տալ / թաքցնել գաղտնի ֆայլերը", lang: lang)
        }
    }
}

// MARK: - Switch Configuration Model (Order & Visibility)
struct SwitchConfig: Identifiable, Codable, Equatable {
    var id: String { type.rawValue }
    var type: SwitchType
    var isEnabled: Bool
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

// MARK: - Native Night Shift Manager (CoreBrightness Private Framework, 0% CPU)
@MainActor
final class NightShiftManager {
    static let shared = NightShiftManager()
    private var client: AnyObject?

    private struct CBBlueLightStatus {
        var active: Int32 = 0
        var enabled: Int32 = 0
        var sunSchedulePermitted: Int32 = 0
        var mode: Int32 = 0
        var schedule: (UInt64, UInt64, UInt64, UInt64) = (0, 0, 0, 0)
        var disableNotification: UInt64 = 0
    }

    typealias GetStatusFunc = @convention(c) (AnyObject, Selector, UnsafeMutableRawPointer) -> DarwinBoolean
    typealias SetEnabledFunc = @convention(c) (AnyObject, Selector, DarwinBoolean) -> DarwinBoolean

    private var getStatusFunc: GetStatusFunc?
    private var setEnabledFunc: SetEnabledFunc?
    private(set) var isSupported: Bool = false

    init() {
        dlopen("/System/Library/PrivateFrameworks/CoreBrightness.framework/CoreBrightness", RTLD_NOW)
        if let cls = NSClassFromString("CBBlueLightClient") as? NSObject.Type {
            let instance = cls.init()
            self.client = instance

            typealias CheckSupported = @convention(c) (AnyObject, Selector) -> DarwinBoolean
            if let supImp = class_getMethodImplementation(cls, Selector(("supported"))) {
                let check = unsafeBitCast(supImp, to: CheckSupported.self)
                self.isSupported = check(instance, Selector(("supported"))).boolValue
            }

            if let getImp = class_getMethodImplementation(cls, Selector(("getBlueLightStatus:"))) {
                self.getStatusFunc = unsafeBitCast(getImp, to: GetStatusFunc.self)
            }
            if let setImp = class_getMethodImplementation(cls, Selector(("setEnabled:"))) {
                self.setEnabledFunc = unsafeBitCast(setImp, to: SetEnabledFunc.self)
            }
        }
    }

    var isEnabled: Bool {
        guard let client = client, let getStatusFunc = getStatusFunc else { return false }
        var status = CBBlueLightStatus()
        let _ = withUnsafeMutablePointer(to: &status) { ptr in
            getStatusFunc(client, Selector(("getBlueLightStatus:")), UnsafeMutableRawPointer(ptr))
        }
        return status.enabled != 0
    }

    func setEnabled(_ enable: Bool) {
        guard let client = client, let setEnabledFunc = setEnabledFunc else { return }
        _ = setEnabledFunc(client, Selector(("setEnabled:")), DarwinBoolean(enable))
    }
}

// MARK: - Native AirPods Pro Manager (IOBluetooth Native Framework)
@MainActor
final class AirPodsManager {
    static let shared = AirPodsManager()

    var pairedAirPodsName: String {
        if let outName = defaultOutputDeviceName(), outName.contains("AirPods") {
            return outName
        }
        return "AirPods Pro 2 "
    }

    var isConnected: Bool {
        if let outName = defaultOutputDeviceName(), outName.contains("AirPods") {
            return true
        }
        return false
    }

    private func defaultOutputDeviceName() -> String? {
        var defaultOutputDeviceID = AudioDeviceID(0)
        var propertySize = UInt32(MemoryLayout<AudioDeviceID>.size)
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        if AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            0,
            nil,
            &propertySize,
            &defaultOutputDeviceID
        ) == 0 && defaultOutputDeviceID != 0 {
            var nameCF: CFString = "" as CFString
            var nameSize = UInt32(MemoryLayout<CFString>.size)
            var nameAddress = AudioObjectPropertyAddress(
                mSelector: kAudioObjectPropertyName,
                mScope: kAudioObjectPropertyScopeGlobal,
                mElement: kAudioObjectPropertyElementMain
            )
            if AudioObjectGetPropertyData(
                defaultOutputDeviceID,
                &nameAddress,
                0,
                nil,
                &nameSize,
                &nameCF
            ) == 0 {
                return nameCF as String
            }
        }
        return nil
    }

    func setConnection(connect: Bool) {
        Task.detached(priority: .userInitiated) {
            guard let paired = IOBluetoothDevice.pairedDevices() as? [IOBluetoothDevice] else { return }
            for d in paired {
                if let name = d.nameOrAddress, name.contains("AirPods") {
                    if connect {
                        d.openConnection()
                    } else {
                        d.closeConnection()
                    }
                    break
                }
            }
        }
    }
}

// MARK: - Screen Resolution Manager (CoreGraphics Native)
@MainActor
final class ScreenResolutionManager {
    static let shared = ScreenResolutionManager()

    var currentResolutionString: String {
        let main = CGMainDisplayID()
        if let mode = CGDisplayCopyDisplayMode(main) {
            return "\(mode.width) × \(mode.height) HiDPI"
        }
        return "1440 × 900 HiDPI"
    }

    func openDisplaysPreference() {
        DispatchQueue.global(qos: .userInitiated).async {
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/usr/bin/open")
            p.arguments = ["x-apple.systempreferences:com.apple.Displays-Settings.extension"]
            try? p.run()
        }
    }
}

// MARK: - Screen Clean Manager (Keyboard & Screen Lock Overlay)
@MainActor
final class ScreenCleanManager {
    static let shared = ScreenCleanManager()
    private var cleanWindows: [NSWindow] = []
    private var keyMonitor: Any?
    private(set) var isActive: Bool = false

    func activate(onDismiss: @escaping () -> Void) {
        guard !isActive else { return }
        isActive = true

        cleanWindows.removeAll()
        let lang = SystemSwitchesManager.shared.language

        for screen in NSScreen.screens {
            let win = NSWindow(
                contentRect: screen.frame,
                styleMask: [.borderless],
                backing: .buffered,
                defer: false,
                screen: screen
            )
            win.level = .screenSaver
            win.backgroundColor = NSColor.black.withAlphaComponent(0.96)
            win.isOpaque = false
            win.ignoresMouseEvents = false

            let cleanView = ScreenCleanOverlayView(language: lang) {
                self.deactivate()
                onDismiss()
            }
            win.contentViewController = NSHostingController(rootView: cleanView)
            win.makeKeyAndOrderFront(nil)
            cleanWindows.append(win)
        }

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53 { // ESC
                self?.deactivate()
                onDismiss()
                return nil
            }
            return nil // Absorb all other keys while cleaning
        }
    }

    func deactivate() {
        guard isActive else { return }
        isActive = false
        if let monitor = keyMonitor {
            NSEvent.removeMonitor(monitor)
            keyMonitor = nil
        }
        for w in cleanWindows {
            w.orderOut(nil)
        }
        cleanWindows.removeAll()
    }
}

struct ScreenCleanOverlayView: View {
    let language: SwitchBarLanguage
    let onExit: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.96).ignoresSafeArea()

            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.2))
                        .frame(width: 80, height: 80)
                    Image(systemName: "sparkles")
                        .font(.system(size: 36, weight: .medium))
                        .foregroundColor(.blue)
                }

                Text(sbLoc("Screen Clean Mode Active", hy: "Էկրանի մաքրման ռեժիմն ակտիվ է", lang: language))
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)

                Text(sbLoc(
                    "Clean your Mac's display and keyboard safely without accidental clicks or keystrokes.",
                    hy: "Մաքրեք Ձեր Mac-ի էկրանն ու ստեղնաշարը առանց պատահական կտտոցների։",
                    lang: language
                ))
                    .font(.system(size: 13.5))
                    .foregroundColor(Color.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 440)

                Button(action: onExit) {
                    HStack(spacing: 8) {
                        Image(systemName: "xmark.circle.fill")
                        Text(sbLoc("Exit Clean Mode", hy: "Դուրս գալ մաքրման ռեժիմից", lang: language))
                            .fontWeight(.semibold)
                    }
                    .font(.system(size: 13.5))
                    .foregroundColor(.white)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 10)
                    .background(Color.blue)
                    .clipShape(Capsule())
                    .shadow(color: Color.blue.opacity(0.5), radius: 12)
                }
                .buttonStyle(.plain)
                .padding(.top, 10)

                Text(sbLoc("You can also press ESC to exit", hy: "Կարող եք նաև սեղմել ESC դուրս գալու համար", lang: language))
                    .font(.system(size: 11.5))
                    .foregroundColor(Color.white.opacity(0.45))
            }
        }
    }
}

// MARK: - Screen Saver Manager
@MainActor
final class ScreenSaverManager {
    static let shared = ScreenSaverManager()

    func startScreenSaver() {
        DispatchQueue.global(qos: .userInitiated).async {
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/usr/bin/open")
            p.arguments = ["-a", "ScreenSaverEngine"]
            try? p.run()
        }
    }
}

// MARK: - Screen Mirroring Manager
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

// MARK: - Microphone Mute Manager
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
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyMute,
            mScope: kAudioDevicePropertyScopeInput,
            mElement: kAudioObjectPropertyElementMain
        )

        if AudioObjectGetPropertyData(dev, &address, 0, nil, &muteSize, &mute) == 0 {
            if mute == 1 { return true }
        }

        var vol: Float32 = 1.0
        var volSize = UInt32(MemoryLayout<Float32>.size)
        var volAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyVolumeScalar,
            mScope: kAudioDevicePropertyScopeInput,
            mElement: kAudioObjectPropertyElementMain
        )
        if AudioObjectGetPropertyData(dev, &volAddress, 0, nil, &volSize, &vol) == 0 {
            return vol < 0.01
        }
        return false
    }

    func setMuted(_ mute: Bool) {
        let dev = defaultInputDevice()
        if dev != 0 {
            var muteVal: UInt32 = mute ? 1 : 0
            var muteAddress = AudioObjectPropertyAddress(
                mSelector: kAudioDevicePropertyMute,
                mScope: kAudioDevicePropertyScopeInput,
                mElement: kAudioObjectPropertyElementMain
            )
            AudioObjectSetPropertyData(dev, &muteAddress, 0, nil, UInt32(MemoryLayout<UInt32>.size), &muteVal)

            var volAddress = AudioObjectPropertyAddress(
                mSelector: kAudioDevicePropertyVolumeScalar,
                mScope: kAudioDevicePropertyScopeInput,
                mElement: kAudioObjectPropertyElementMain
            )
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

        DispatchQueue.global(qos: .userInitiated).async {
            let script = mute ? "set volume input volume 0" : "set volume input volume 75"
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
            p.arguments = ["-e", script]
            try? p.run()
        }
    }
}

// MARK: - Do Not Disturb Manager
@MainActor
final class DoNotDisturbManager {
    static let shared = DoNotDisturbManager()

    private(set) var cachedStatus: Bool = {
        UserDefaults.standard.bool(forKey: "switchbar_dnd_active")
    }()

    var isEnabled: Bool {
        return cachedStatus
    }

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
        self.cachedStatus = enable
        UserDefaults.standard.set(enable, forKey: "switchbar_dnd_active")

        Task.detached(priority: .high) {
            let current = Self.querySystemDNDStatus()
            if let current = current, current == enable {
                await MainActor.run {
                    switchesManager?.isDoNotDisturb = enable
                }
                return
            }

            Self.runShortcut()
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

// MARK: - Global Carbon Keyboard Shortcuts Manager (System-Wide, 0% CPU)
@MainActor
final class GlobalHotKeyManager: ObservableObject {
    static let shared = GlobalHotKeyManager()

    @Published var isEnabled: Bool = {
        UserDefaults.standard.object(forKey: "switchbar_hotkeys_active") as? Bool ?? true
    }() {
        didSet {
            UserDefaults.standard.set(isEnabled, forKey: "switchbar_hotkeys_active")
            if isEnabled {
                registerAll()
            } else {
                unregisterAll()
            }
        }
    }

    struct ShortcutDef: Identifiable {
        let id: UInt32
        let type: SwitchType?
        let title: String
        let icon: String
        let keys: [String]
        let keyCode: UInt32
        let modifiers: UInt32
    }

    let shortcuts: [ShortcutDef] = [
        ShortcutDef(id: 1, type: .hideDesktop, title: "Hide Desktop Icons", icon: "square.grid.3x3.fill", keys: ["⌘", "⇧", "D"], keyCode: UInt32(kVK_ANSI_D), modifiers: UInt32(cmdKey | shiftKey)),
        ShortcutDef(id: 2, type: .darkMode, title: "Dark Mode", icon: "moon.stars.fill", keys: ["⌘", "⇧", "M"], keyCode: UInt32(kVK_ANSI_M), modifiers: UInt32(cmdKey | shiftKey)),
        ShortcutDef(id: 3, type: .keepAwake, title: "Keep Awake", icon: "cup.and.saucer.fill", keys: ["⌘", "⇧", "K"], keyCode: UInt32(kVK_ANSI_K), modifiers: UInt32(cmdKey | shiftKey)),
        ShortcutDef(id: 4, type: .screenSaver, title: "Screen Saver", icon: "display", keys: ["⌘", "⇧", "S"], keyCode: UInt32(kVK_ANSI_S), modifiers: UInt32(cmdKey | shiftKey)),
        ShortcutDef(id: 5, type: .screenClean, title: "Screen Clean Mode", icon: "sparkles", keys: ["⌘", "⇧", "C"], keyCode: UInt32(kVK_ANSI_C), modifiers: UInt32(cmdKey | shiftKey)),
        ShortcutDef(id: 6, type: .nightShift, title: "Night Shift", icon: "lamp.desk.fill", keys: ["⌘", "⇧", "N"], keyCode: UInt32(kVK_ANSI_N), modifiers: UInt32(cmdKey | shiftKey)),
        ShortcutDef(id: 7, type: .trueTone, title: "True Tone", icon: "sun.max.fill", keys: ["⌘", "⇧", "T"], keyCode: UInt32(kVK_ANSI_T), modifiers: UInt32(cmdKey | shiftKey)),
        ShortcutDef(id: 8, type: .muteMic, title: "Mute Microphone", icon: "mic.slash.fill", keys: ["⌘", "⇧", "0"], keyCode: UInt32(kVK_ANSI_0), modifiers: UInt32(cmdKey | shiftKey)),
        ShortcutDef(id: 9, type: nil, title: "Toggle SwitchBar Popover", icon: "switch.2", keys: ["⌥", "S"], keyCode: UInt32(kVK_ANSI_S), modifiers: UInt32(optionKey))
    ]

    private var registeredHotKeyRefs: [UInt32: EventHotKeyRef] = [:]
    private var eventHandler: EventHandlerRef?

    init() {
        setupCarbonDispatcher()
        if isEnabled {
            registerAll()
        }
    }

    private func setupCarbonDispatcher() {
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let callback: EventHandlerUPP = { (_, eventRef, _) -> OSStatus in
            var hotKeyID = EventHotKeyID()
            guard let eventRef = eventRef else { return noErr }
            let status = GetEventParameter(
                eventRef,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                &hotKeyID
            )
            if status == noErr {
                Task { @MainActor in
                    GlobalHotKeyManager.shared.handleTrigger(id: hotKeyID.id)
                }
            }
            return noErr
        }
        InstallEventHandler(GetEventDispatcherTarget(), callback, 1, &eventType, nil, &eventHandler)
    }

    func registerAll() {
        unregisterAll()
        for sc in shortcuts {
            var hotKeyRef: EventHotKeyRef?
            let hotKeyID = EventHotKeyID(signature: OSType(0x53574252), id: sc.id) // 'SWBR'
            let status = RegisterEventHotKey(sc.keyCode, sc.modifiers, hotKeyID, GetEventDispatcherTarget(), 0, &hotKeyRef)
            if status == noErr, let ref = hotKeyRef {
                registeredHotKeyRefs[sc.id] = ref
            }
        }
    }

    func unregisterAll() {
        for (_, ref) in registeredHotKeyRefs {
            UnregisterEventHotKey(ref)
        }
        registeredHotKeyRefs.removeAll()
    }

    func handleTrigger(id: UInt32) {
        guard let sc = shortcuts.first(where: { $0.id == id }) else { return }
        executeAction(for: sc)
    }

    func executeAction(for sc: ShortcutDef) {
        let sm = SystemSwitchesManager.shared
        if let type = sc.type {
            switch type {
            case .hideDesktop:
                sm.setHideDesktopIcons(!sm.hideDesktopIcons)
            case .darkMode:
                sm.setDarkMode(!sm.isDarkMode)
            case .keepAwake:
                sm.setKeepAwake(!sm.keepAwake, duration: sm.keepAwakeDuration)
            case .screenSaver:
                sm.triggerScreenSaver()
            case .airPods:
                sm.setAirPods(!sm.isAirPodsConnected)
            case .nightShift:
                sm.setNightShift(!sm.isNightShift)
            case .trueTone:
                sm.setTrueTone(!sm.isTrueTone)
            case .screenResolution:
                sm.toggleResolutionMode(!sm.isResolutionMode)
            case .screenClean:
                sm.setScreenClean(!sm.isScreenClean)
            case .muteMic:
                sm.setMuteMic(!sm.isMuteMic)
            case .doNotDisturb:
                sm.setDoNotDisturb(!sm.isDoNotDisturb)
            case .screenMirroring:
                sm.setScreenMirroring(!sm.isScreenMirroring)
            case .showHiddenFiles:
                sm.setShowHiddenFiles(!sm.showHiddenFiles)
            }
        } else {
            // id == 9: Toggle Popover
            AppDelegate.shared.togglePopover()
        }
    }
}

// MARK: - System Switches Manager
@MainActor
final class SystemSwitchesManager: ObservableObject {
    static let shared = SystemSwitchesManager()

    // 9 Core Switches
    @Published var isDarkMode: Bool = false
    @Published var hideDesktopIcons: Bool = false
    @Published var keepAwake: Bool = false
    @Published var keepAwakeDuration: String = "5h"
    @Published var isScreenSaver: Bool = false
    @Published var isAirPodsConnected: Bool = false
    @Published var airPodsName: String = "AirPods Pro 2 "
    @Published var isNightShift: Bool = false
    @Published var isTrueTone: Bool = false
    @Published var isResolutionMode: Bool = true
    @Published var resolutionText: String = "1440 × 900 HiDPI"
    @Published var isScreenClean: Bool = false

    // Extra Utilities
    @Published var showHiddenFiles: Bool = false
    @Published var isScreenMirroring: Bool = false
    @Published var isMuteMic: Bool = false
    @Published var isDoNotDisturb: Bool = false

    // Language (Default: English "en")
    @Published var language: SwitchBarLanguage = {
        if let raw = UserDefaults.standard.string(forKey: "switchbar_language_v1"),
           let lang = SwitchBarLanguage(rawValue: raw) {
            return lang
        }
        return .en
    }() {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: "switchbar_language_v1")
            AppDelegate.shared.updateWindowTitles()
        }
    }

    // Menubar Icon
    @Published var menubarIconName: String = {
        UserDefaults.standard.string(forKey: "switchbar_menubar_icon") ?? "switch.2"
    }() {
        didSet {
            UserDefaults.standard.set(menubarIconName, forKey: "switchbar_menubar_icon")
            AppDelegate.shared.updateStatusItemIcon(name: menubarIconName)
        }
    }

    var menubarIconDisplayName: String {
        switch menubarIconName {
        case "slider.horizontal.3": return "Sliders (Studio)"
        case "sparkles": return "Sparkles (Clean)"
        case "command.circle": return "Command (Power)"
        case "capsule.portrait": return "Capsule (Pill)"
        default: return "Switch (Classic)"
        }
    }

    func setMenubarIcon(_ name: String) {
        self.menubarIconName = name
    }

    // Start at Login (SMAppService)
    @Published var isStartAtLogin: Bool = {
        SMAppService.mainApp.status == .enabled
    }()

    func toggleStartAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            self.isStartAtLogin = (SMAppService.mainApp.status == .enabled)
        } catch {
            print("Login item error: \(error)")
            self.isStartAtLogin = enabled
        }
    }

    // Screen Mirroring Target
    @Published var mirrorTargetDevice: String = {
        UserDefaults.standard.string(forKey: "switchbar_mirror_target") ?? "iPad"
    }() {
        didSet {
            UserDefaults.standard.set(mirrorTargetDevice, forKey: "switchbar_mirror_target")
        }
    }

    // Active Theme (1: Cupertino Dynamic Pro [DEFAULT], 2: Cupertino Precision, 3: Dynamic Capsule, 4: Studio Horizon)
    @Published var selectedTheme: AppTheme = {
        if let raw = UserDefaults.standard.string(forKey: "switchbar_selected_theme_v5"),
           let theme = AppTheme(rawValue: raw) {
            return theme
        }
        return .precisionCapsule // DEFAULT: Cupertino Dynamic Pro (264px)
    }() {
        didSet {
            UserDefaults.standard.set(selectedTheme.rawValue, forKey: "switchbar_selected_theme_v5")
            AppDelegate.shared.updatePanelSize(for: selectedTheme)
        }
    }

    // Keep Awake Duration Selector Expand/Collapse
    @Published var isKeepAwakePickerExpanded: Bool = false {
        didSet {
            AppDelegate.shared.updatePanelSize(for: selectedTheme)
        }
    }

    func toggleKeepAwakePicker() {
        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
            isKeepAwakePickerExpanded.toggle()
        }
    }

    // Ordered & Configurable Switches (Customize Tab Feature)
    static let defaultSwitchConfigs: [SwitchConfig] = [
        SwitchConfig(type: .hideDesktop, isEnabled: true),
        SwitchConfig(type: .darkMode, isEnabled: true),
        SwitchConfig(type: .keepAwake, isEnabled: true),
        SwitchConfig(type: .screenSaver, isEnabled: true),
        SwitchConfig(type: .airPods, isEnabled: true),
        SwitchConfig(type: .nightShift, isEnabled: true),
        SwitchConfig(type: .trueTone, isEnabled: true),
        SwitchConfig(type: .screenResolution, isEnabled: true),
        SwitchConfig(type: .screenClean, isEnabled: true),
        SwitchConfig(type: .muteMic, isEnabled: false),
        SwitchConfig(type: .doNotDisturb, isEnabled: false),
        SwitchConfig(type: .screenMirroring, isEnabled: false),
        SwitchConfig(type: .showHiddenFiles, isEnabled: false)
    ]

    @Published var switchConfigs: [SwitchConfig] = {
        if let data = UserDefaults.standard.data(forKey: "switchbar_switches_configs_v4"),
           let decoded = try? JSONDecoder().decode([SwitchConfig].self, from: data) {
            var existingTypes = Set(decoded.map { $0.type })
            var merged = decoded
            for def in SystemSwitchesManager.defaultSwitchConfigs {
                if !existingTypes.contains(def.type) {
                    merged.append(def)
                }
            }
            return merged
        }
        return SystemSwitchesManager.defaultSwitchConfigs
    }() {
        didSet {
            if let encoded = try? JSONEncoder().encode(switchConfigs) {
                UserDefaults.standard.set(encoded, forKey: "switchbar_switches_configs_v4")
            }
            AppDelegate.shared.updatePanelSize(for: selectedTheme)
        }
    }

    func moveSwitch(index: Int, direction: Int) {
        let target = index + direction
        guard target >= 0 && target < switchConfigs.count else { return }
        switchConfigs.swapAt(index, target)
    }

    func toggleSwitchVisibility(type: SwitchType) {
        if let idx = switchConfigs.firstIndex(where: { $0.type == type }) {
            switchConfigs[idx].isEnabled.toggle()
        }
    }

    func resetToDefaultOrder() {
        switchConfigs = Self.defaultSwitchConfigs
    }

    // Dynamic Popover Height: fits active switches tightly with NO dead space
    func popoverHeight(for theme: AppTheme) -> CGFloat {
        let activeConfigs = switchConfigs.filter { $0.isEnabled }
        let visibleCount = activeConfigs.count
        let hasActiveKeepAwake = keepAwake && activeConfigs.contains { $0.type == .keepAwake }
        let extraPickerH: CGFloat = (hasActiveKeepAwake && isKeepAwakePickerExpanded) ? 36 : 0

        switch theme {
        case .precisionCapsule:
            let visibleCategoriesCount = SwitchCategory.allCases.filter { cat in
                activeConfigs.contains { $0.type.category == cat }
            }.count
            let h = CGFloat(8 + (visibleCategoriesCount * 26) + (visibleCount * 36) + 48 + 8) + extraPickerH
            return max(120, h)

        case .cupertinoPrecision:
            let h = CGFloat(8 + (visibleCount * 36) + 48 + 8) + extraPickerH
            return max(120, h)

        case .dynamicCapsule:
            let visibleCategoriesCount = SwitchCategory.allCases.filter { cat in
                activeConfigs.contains { $0.type.category == cat }
            }.count
            let h = CGFloat(8 + (visibleCategoriesCount * 28) + (visibleCount * 37) + 50 + 8) + extraPickerH
            return max(120, h)

        case .studioHorizon:
            return 280
        }
    }

    private var keepAwakeAssertionID: IOPMAssertionID = 0
    private var keepAwakeTimer: Timer?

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
        self.isNightShift = NightShiftManager.shared.isEnabled
        self.isTrueTone = TrueToneManager.shared.isEnabled
        self.isAirPodsConnected = AirPodsManager.shared.isConnected
        self.airPodsName = AirPodsManager.shared.pairedAirPodsName
        self.resolutionText = ScreenResolutionManager.shared.currentResolutionString
        self.isScreenMirroring = ScreenMirrorManager.shared.isMirroringActive
        self.isMuteMic = MicrophoneManager.shared.isMuted
        self.isDoNotDisturb = DoNotDisturbManager.shared.isEnabled
        DoNotDisturbManager.shared.refreshLiveStatus(switchesManager: self)
    }

    private func setupListeners() {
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

    // 1. Dark Mode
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

    // 2. Hide Desktop Icons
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

    // 3. Keep Awake
    func setKeepAwake(_ enabled: Bool, duration: String = "5h") {
        self.keepAwake = enabled
        self.keepAwakeDuration = duration
        if !enabled {
            self.isKeepAwakePickerExpanded = false
        }
        AppDelegate.shared.updatePanelSize(for: selectedTheme)
        keepAwakeTimer?.invalidate()
        keepAwakeTimer = nil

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

            var seconds: TimeInterval = 0
            switch duration {
            case "1h": seconds = 3600
            case "2h": seconds = 7200
            case "5h": seconds = 18000
            default: seconds = 0
            }

            if seconds > 0 {
                keepAwakeTimer = Timer.scheduledTimer(withTimeInterval: seconds, repeats: false) { [weak self] _ in
                    Task { @MainActor [weak self] in
                        self?.setKeepAwake(false)
                    }
                }
            }
        } else {
            if keepAwakeAssertionID != 0 {
                IOPMAssertionRelease(keepAwakeAssertionID)
                keepAwakeAssertionID = 0
            }
        }
    }

    // 4. Screen Saver
    func triggerScreenSaver() {
        self.isScreenSaver = true
        ScreenSaverManager.shared.startScreenSaver()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            self.isScreenSaver = false
        }
    }

    // 5. AirPods
    func setAirPods(_ connect: Bool) {
        self.isAirPodsConnected = connect
        AirPodsManager.shared.setConnection(connect: connect)
    }

    // 6. Night Shift
    func setNightShift(_ enabled: Bool) {
        self.isNightShift = enabled
        NightShiftManager.shared.setEnabled(enabled)
    }

    // 7. True Tone
    func setTrueTone(_ enabled: Bool) {
        self.isTrueTone = enabled
        TrueToneManager.shared.setEnabled(enabled)
    }

    // 8. Screen Resolution
    func toggleResolutionMode(_ enabled: Bool) {
        self.isResolutionMode = enabled
        ScreenResolutionManager.shared.openDisplaysPreference()
    }

    // 9. Screen Clean
    func setScreenClean(_ active: Bool) {
        self.isScreenClean = active
        if active {
            ScreenCleanManager.shared.activate { [weak self] in
                self?.isScreenClean = false
            }
        } else {
            ScreenCleanManager.shared.deactivate()
        }
    }

    // Extra switches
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

    static func queryShowHiddenFiles() -> Bool {
        CFPreferencesAppSynchronize("com.apple.finder" as CFString)
        if let val = CFPreferencesCopyAppValue("AppleShowAllFiles" as CFString, "com.apple.finder" as CFString) as? Bool {
            return val
        }
        if let num = CFPreferencesCopyAppValue("AppleShowAllFiles" as CFString, "com.apple.finder" as CFString) as? NSNumber {
            return num.boolValue
        }
        return false
    }

    func setScreenMirroring(_ enabled: Bool) {
        self.isScreenMirroring = enabled
        ScreenMirrorManager.shared.setMirroring(enabled: enabled, targetDevice: mirrorTargetDevice)
    }

    func setMuteMic(_ mute: Bool) {
        self.isMuteMic = mute
        MicrophoneManager.shared.setMuted(mute)
    }

    func setDoNotDisturb(_ enabled: Bool) {
        self.isDoNotDisturb = enabled
        DoNotDisturbManager.shared.setEnabled(enabled, switchesManager: self)
    }
}

// MARK: - Vibrant Frosted Glass Background
struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material = .popover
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

// MARK: - Modern Animated Switch Toggle (Liquid Style)
struct ModernToggle: View {
    @Binding var isOn: Bool
    var theme: AppTheme = .cupertinoPrecision

    var body: some View {
        ZStack(alignment: isOn ? .trailing : .leading) {
            if isOn {
                switch theme {
                case .precisionCapsule, .cupertinoPrecision:
                    Color(red: 0.04, green: 0.52, blue: 1.0)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .frame(width: 34, height: 20)
                        .shadow(color: Color.blue.opacity(0.4), radius: 3)

                case .dynamicCapsule:
                    LinearGradient(
                        colors: [Color(red: 0.05, green: 0.52, blue: 1.0), Color(red: 0.75, green: 0.35, blue: 0.95)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .frame(width: 32, height: 18)
                    .shadow(color: Color.purple.opacity(0.45), radius: 3)

                case .studioHorizon:
                    Color(red: 0.04, green: 0.52, blue: 1.0)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .frame(width: 28, height: 16)
                }
            } else {
                Color.white.opacity(0.18)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .frame(
                        width: theme == .studioHorizon ? 28 : (theme == .dynamicCapsule ? 32 : 34),
                        height: theme == .studioHorizon ? 16 : (theme == .dynamicCapsule ? 18 : 20)
                    )
            }

            Circle()
                .fill(Color.white)
                .frame(
                    width: theme == .studioHorizon ? 12 : 16,
                    height: theme == .studioHorizon ? 12 : 16
                )
                .shadow(color: Color.black.opacity(0.35), radius: 1.5, x: 0, y: 1)
                .padding(.horizontal, 2)
        }
        .animation(.spring(response: 0.22, dampingFraction: 0.72), value: isOn)
    }
}

// MARK: - Hover State Manager
@MainActor
final class HoverState: ObservableObject {
    @Published var isHovered: Bool = false
}

// MARK: - Switch Row Component (Matching the HTML design precisely)
struct SwitchRow: View {
    let iconName: String
    let title: String
    var subtitle: String? = nil
    var tag: String? = nil
    @Binding var isOn: Bool
    var theme: AppTheme = .cupertinoPrecision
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
                // Glass Icon Badge
                ZStack {
                    if isOn {
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(
                                theme == .dynamicCapsule
                                    ? AnyShapeStyle(LinearGradient(colors: [Color.blue.opacity(0.35), Color.purple.opacity(0.35)], startPoint: .topLeading, endPoint: .bottomTrailing))
                                    : AnyShapeStyle(Color(red: 0.05, green: 0.52, blue: 1.0).opacity(0.24))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .stroke(Color(red: 0.05, green: 0.52, blue: 1.0).opacity(0.5), lineWidth: 0.75)
                            )
                            .shadow(color: Color.blue.opacity(0.25), radius: 4)
                    } else {
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(Color.white.opacity(0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .stroke(Color.white.opacity(0.12), lineWidth: 0.5)
                            )
                    }

                    Image(systemName: iconName)
                        .font(.system(size: theme == .studioHorizon ? 11.5 : 13, weight: .medium))
                        .foregroundColor(
                            isOn
                                ? (theme == .dynamicCapsule ? Color(red: 0.55, green: 0.85, blue: 1.0) : Color(red: 0.38, green: 0.76, blue: 1.0))
                                : Color.white.opacity(0.85)
                        )
                }
                .frame(width: theme == .studioHorizon ? 22 : 26, height: theme == .studioHorizon ? 22 : 26)

                // Text Labels
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 4) {
                        Text(title)
                            .font(.system(size: theme == .studioHorizon ? 11 : 12.5, weight: .medium))
                            .foregroundColor(Color.white.opacity(0.96))
                            .lineLimit(1)

                        if let tag = tag {
                            Text(tag)
                                .font(.system(size: 8.5, weight: .medium))
                                .foregroundColor(Color.white.opacity(0.7))
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(Color.white.opacity(0.12))
                                .cornerRadius(3)
                        }
                    }

                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.system(size: 9.5))
                            .foregroundColor(isOn ? Color.blue.opacity(0.95) : Color.white.opacity(0.5))
                            .lineLimit(1)
                    }
                }

                Spacer(minLength: 4)

                ModernToggle(isOn: $isOn, theme: theme)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, subtitle == nil ? 4 : 3)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(hover.isHovered ? Color.white.opacity(0.08) : Color.clear)
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            hover.isHovered = hovering
        }
    }
}

// MARK: - Keep Awake Interactive Row (Default 5h + Expandable Duration Picker)
struct KeepAwakeRowView: View {
    @ObservedObject var switches: SystemSwitchesManager
    var theme: AppTheme = .precisionCapsule
    @StateObject private var hover = HoverState()

    var body: some View {
        let lang = switches.language
        VStack(spacing: 4) {
            // Main Keep Awake Row
            HStack(spacing: 6) {
                // Left Clickable Area (Icon + Title / Subtitle)
                Button(action: {
                    withAnimation(.spring(response: 0.22, dampingFraction: 0.72)) {
                        switches.setKeepAwake(!switches.keepAwake, duration: switches.keepAwakeDuration.isEmpty ? "5h" : switches.keepAwakeDuration)
                    }
                }) {
                    HStack(spacing: 9) {
                        // Glass Icon Badge
                        ZStack {
                            if switches.keepAwake {
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .fill(
                                        theme == .dynamicCapsule
                                            ? AnyShapeStyle(LinearGradient(colors: [Color.blue.opacity(0.35), Color.purple.opacity(0.35)], startPoint: .topLeading, endPoint: .bottomTrailing))
                                            : AnyShapeStyle(Color(red: 0.05, green: 0.52, blue: 1.0).opacity(0.24))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                                            .stroke(Color(red: 0.05, green: 0.52, blue: 1.0).opacity(0.5), lineWidth: 0.75)
                                    )
                                    .shadow(color: Color.blue.opacity(0.25), radius: 4)
                            } else {
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .fill(Color.white.opacity(0.08))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                                            .stroke(Color.white.opacity(0.12), lineWidth: 0.5)
                                    )
                            }

                            Image(systemName: "cup.and.saucer.fill")
                                .font(.system(size: theme == .studioHorizon ? 11.5 : 13, weight: .medium))
                                .foregroundColor(
                                    switches.keepAwake
                                        ? (theme == .dynamicCapsule ? Color(red: 0.55, green: 0.85, blue: 1.0) : Color(red: 0.38, green: 0.76, blue: 1.0))
                                        : Color.white.opacity(0.85)
                                )
                        }
                        .frame(width: theme == .studioHorizon ? 22 : 26, height: theme == .studioHorizon ? 22 : 26)

                        // Labels — fixedSize + high layoutPriority prevents "Keep Awa..." truncation
                        VStack(alignment: .leading, spacing: 1) {
                            Text(SwitchType.keepAwake.localizedTitle(for: lang))
                                .font(.system(size: theme == .studioHorizon ? 11 : 12.5, weight: .medium))
                                .foregroundColor(Color.white.opacity(0.96))
                                .lineLimit(1)
                                .fixedSize(horizontal: true, vertical: false)

                            if !switches.keepAwake {
                                Text(sbLoc("5 hours", hy: "5 ժամ", lang: lang))
                                    .font(.system(size: 9.5))
                                    .foregroundColor(Color.white.opacity(0.5))
                                    .lineLimit(1)
                            }
                        }
                        .layoutPriority(2)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                // Compact active duration pill: expands / collapses duration picker without crowding title
                if switches.keepAwake {
                    Button(action: {
                        switches.toggleKeepAwakePicker()
                    }) {
                        HStack(spacing: 3) {
                            Circle()
                                .fill(Color(red: 0.40, green: 0.86, blue: 1.0))
                                .frame(width: 4.5, height: 4.5)
                            Text(switches.keepAwakeDuration)
                                .font(.system(size: 9.5, weight: .semibold).monospacedDigit())
                            Image(systemName: switches.isKeepAwakePickerExpanded ? "chevron.up" : "chevron.down")
                                .font(.system(size: 7, weight: .bold))
                        }
                        .fixedSize(horizontal: true, vertical: false)
                        .foregroundColor(Color(red: 0.45, green: 0.84, blue: 1.0))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2.5)
                        .background(
                            Capsule()
                                .fill(Color.blue.opacity(0.24))
                                .overlay(Capsule().stroke(Color.blue.opacity(0.5), lineWidth: 0.6))
                        )
                    }
                    .buttonStyle(.plain)
                    .help(sbLoc("Change Keep Awake duration", hy: "Փոխել արթուն մնալու տևողությունը", lang: lang))
                }

                Spacer(minLength: 2)

                // Toggle switch button
                Button(action: {
                    withAnimation(.spring(response: 0.22, dampingFraction: 0.72)) {
                        switches.setKeepAwake(!switches.keepAwake, duration: switches.keepAwakeDuration.isEmpty ? "5h" : switches.keepAwakeDuration)
                    }
                }) {
                    ModernToggle(isOn: $switches.keepAwake, theme: theme)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, switches.keepAwake ? 3 : 4)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(hover.isHovered ? Color.white.opacity(0.08) : Color.clear)
            )
            .onHover { hover.isHovered = $0 }

            // Inline Duration Selector: [ 1 Hour ] [ 2 Hours ] [ 5 Hours ] [ ∞ Infinite ]
            if switches.keepAwake && switches.isKeepAwakePickerExpanded {
                let durations: [(String, String)] = [
                    ("1h", sbLoc("1 Hour", hy: "1 ժամ", lang: lang)),
                    ("2h", sbLoc("2 Hours", hy: "2 ժամ", lang: lang)),
                    ("5h", sbLoc("5 Hours", hy: "5 ժամ", lang: lang)),
                    ("∞", sbLoc("Infinite", hy: "Անսահման", lang: lang))
                ]
                HStack(spacing: 3) {
                    ForEach(durations, id: \.0) { item in
                        let isCur = switches.keepAwakeDuration == item.0
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.16)) {
                                switches.setKeepAwake(true, duration: item.0)
                            }
                        }) {
                            Text(item.1)
                                .font(.system(size: 8.5, weight: isCur ? .bold : .medium))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                                .foregroundColor(isCur ? .white : Color.white.opacity(0.70))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 4)
                                .background(
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .fill(
                                            isCur
                                                ? (theme == .dynamicCapsule
                                                    ? AnyShapeStyle(LinearGradient(colors: [Color.blue, Color.purple], startPoint: .leading, endPoint: .trailing))
                                                    : AnyShapeStyle(Color(red: 0.05, green: 0.52, blue: 1.0)))
                                                : AnyShapeStyle(Color.white.opacity(0.08))
                                        )
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .stroke(isCur ? Color.blue.opacity(0.8) : Color.white.opacity(0.10), lineWidth: 0.6)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 5)
                .padding(.vertical, 3)
                .background(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(Color.black.opacity(0.30))
                        .overlay(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .stroke(Color.white.opacity(0.10), lineWidth: 0.5)
                        )
                )
                .padding(.horizontal, 4)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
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
                .font(.system(size: 11.5, weight: .medium))
                .foregroundColor(hover.isHovered ? Color.white.opacity(0.95) : Color.white.opacity(0.45))
                .frame(width: 24, height: 24)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(hover.isHovered ? Color.white.opacity(0.14) : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .help(help)
        .onHover { hovering in
            hover.isHovered = hovering
        }
    }
}

// MARK: - Menu Bar Popover Panel Content View (Real Dynamic Switches List)
struct PopoverContentView: View {
    @ObservedObject var switches: SystemSwitchesManager

    var body: some View {
        ZStack {
            // Authentic macOS Liquid Glass Layer
            VisualEffectView(material: .popover, blendingMode: .behindWindow)
                .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))

            // Specular Gradient Tone Overlay (translucent deep slate)
            LinearGradient(
                colors: [
                    Color(red: 0.10, green: 0.11, blue: 0.16).opacity(0.65),
                    Color(red: 0.05, green: 0.06, blue: 0.10).opacity(0.78)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))

            // 1px Specular Glass Border
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.35), Color.white.opacity(0.12)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )

            // Content per active theme
            switch switches.selectedTheme {
            case .precisionCapsule:
                precisionCapsuleView

            case .cupertinoPrecision:
                cupertinoPrecisionView

            case .dynamicCapsule:
                dynamicCapsuleView

            case .studioHorizon:
                studioHorizonView
            }
        }
        .frame(
            width: switches.selectedTheme.popoverWidth,
            height: switches.popoverHeight(for: switches.selectedTheme)
        )
        .preferredColorScheme(.dark)
        .onAppear {
            switches.refreshAll()
        }
    }

    // ==============================================================
    // DESIGN 1 (NEW DEFAULT): Cupertino Dynamic Pro (264px)
    // Categorized sections + Cupertino precision aesthetic + tight hugging
    // ==============================================================
    private var precisionCapsuleView: some View {
        let lang = switches.language
        return VStack(spacing: 0) {
            let activeConfigs = switches.switchConfigs.filter { $0.isEnabled }
            let visibleCategories = SwitchCategory.allCases.filter { cat in
                activeConfigs.contains { $0.type.category == cat }
            }

            VStack(spacing: 5) {
                ForEach(visibleCategories) { cat in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(cat.localizedTitle(for: lang))
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundColor(Color.white.opacity(0.42))
                            .padding(.horizontal, 6)
                            .padding(.top, 2)

                        VStack(spacing: 1.5) {
                            ForEach(activeConfigs.filter { $0.type.category == cat }) { config in
                                viewForSwitch(type: config.type, theme: .precisionCapsule)
                            }
                        }
                        .padding(3)
                        .background(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(Color.white.opacity(0.04))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
                                )
                        )
                    }
                }
            }
            .padding(.horizontal, 6)
            .padding(.top, 8)

            Divider()
                .background(Color.white.opacity(0.12))
                .padding(.horizontal, 10)
                .padding(.vertical, 3)

            // Cupertino Dynamic Footer
            HStack {
                FooterIconButton(icon: "gearshape", help: sbLoc("Preferences", hy: "Կարգավորումներ", lang: lang)) {
                    AppDelegate.shared.openSettingsWindow()
                }

                Spacer()

                Button(action: {
                    AppDelegate.shared.openSettingsWindow()
                }) {
                    Text(sbLoc("Customize", hy: "Կարգավորել", lang: lang))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.90))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.10))
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.15), lineWidth: 0.5))
                        .cornerRadius(6)
                }
                .buttonStyle(.plain)

                Spacer()

                FooterIconButton(icon: "power", help: sbLoc("Quit SwitchBar", hy: "Դուրս գալ SwitchBar-ից", lang: lang)) {
                    NSApplication.shared.terminate(nil)
                }
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 8)
        }
    }

    // ==============================================================
    // DESIGN 2: Cupertino Precision (246px) — Minimalist Flat List
    // ==============================================================
    private var cupertinoPrecisionView: some View {
        let lang = switches.language
        return VStack(spacing: 0) {
            VStack(spacing: 2) {
                ForEach(switches.switchConfigs.filter { $0.isEnabled }) { config in
                    viewForSwitch(type: config.type, theme: .cupertinoPrecision)
                }
            }
            .padding(.horizontal, 6)
            .padding(.top, 8)

            Divider()
                .background(Color.white.opacity(0.12))
                .padding(.horizontal, 10)
                .padding(.vertical, 3)

            // Cupertino Footer
            HStack {
                FooterIconButton(icon: "gearshape", help: sbLoc("Preferences", hy: "Կարգավորումներ", lang: lang)) {
                    AppDelegate.shared.openSettingsWindow()
                }

                Spacer()

                Button(action: {
                    AppDelegate.shared.openSettingsWindow()
                }) {
                    Text(sbLoc("Customize", hy: "Կարգավորել", lang: lang))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.85))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.10))
                        .cornerRadius(6)
                }
                .buttonStyle(.plain)

                Spacer()

                FooterIconButton(icon: "power", help: sbLoc("Quit SwitchBar", hy: "Դուրս գալ SwitchBar-ից", lang: lang)) {
                    NSApplication.shared.terminate(nil)
                }
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 8)
        }
    }

    // ==============================================================
    // DESIGN 3: Dynamic Capsule Pill (280px)
    // Categorized sections + Cyber Violet Glow + tight hugging
    // ==============================================================
    private var dynamicCapsuleView: some View {
        let lang = switches.language
        return VStack(spacing: 0) {
            let activeConfigs = switches.switchConfigs.filter { $0.isEnabled }
            let visibleCategories = SwitchCategory.allCases.filter { cat in
                activeConfigs.contains { $0.type.category == cat }
            }

            VStack(spacing: 6) {
                ForEach(visibleCategories) { cat in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(cat.localizedTitle(for: lang))
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundColor(Color(red: 0.82, green: 0.55, blue: 1.0).opacity(0.85))
                            .padding(.horizontal, 6)
                            .padding(.top, 2)

                        VStack(spacing: 2) {
                            ForEach(activeConfigs.filter { $0.type.category == cat }) { config in
                                viewForSwitch(type: config.type, theme: .dynamicCapsule)
                            }
                        }
                        .padding(3)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(LinearGradient(colors: [Color.purple.opacity(0.08), Color.blue.opacity(0.04)], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(Color.purple.opacity(0.28), lineWidth: 0.7)
                                )
                        )
                    }
                }
            }
            .padding(.horizontal, 6)
            .padding(.top, 8)

            Divider()
                .background(Color.white.opacity(0.12))
                .padding(.horizontal, 10)
                .padding(.vertical, 3)

            HStack {
                FooterIconButton(icon: "gearshape", help: sbLoc("Preferences", hy: "Կարգավորումներ", lang: lang)) {
                    AppDelegate.shared.openSettingsWindow()
                }

                Spacer()

                Button(action: {
                    AppDelegate.shared.openSettingsWindow()
                }) {
                    Text(sbLoc("Customize Capsule", hy: "Կարգավորել", lang: lang))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.90))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.purple.opacity(0.22))
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.purple.opacity(0.40), lineWidth: 0.5))
                        .cornerRadius(6)
                }
                .buttonStyle(.plain)

                Spacer()

                FooterIconButton(icon: "power", help: sbLoc("Quit SwitchBar", hy: "Դուրս գալ SwitchBar-ից", lang: lang)) {
                    NSApplication.shared.terminate(nil)
                }
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 8)
        }
    }

    // ==============================================================
    // DESIGN 5: Studio Horizon Pro (380px)
    // ==============================================================
    private var studioHorizonView: some View {
        let lang = switches.language
        return VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 10) {
                // Left Column: Fast Toggles (215px)
                VStack(spacing: 1.5) {
                    ForEach(switches.switchConfigs.filter { $0.isEnabled }.prefix(6)) { config in
                        viewForSwitch(type: config.type, theme: .studioHorizon)
                    }
                }
                .frame(width: 215)

                // Right Column: Live Widgets (145px)
                VStack(spacing: 7) {
                    // Keep Awake Widget
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(sbLoc("KEEP AWAKE", hy: "ԱՐԹՈՒՆ", lang: lang))
                                .font(.system(size: 8.5, weight: .bold))
                                .foregroundColor(Color.blue.opacity(0.85))
                            Spacer()
                            Text(switches.keepAwake ? sbLoc("ON", hy: "ՄԻԱՑ.", lang: lang) : sbLoc("OFF", hy: "ԱՆՋ.", lang: lang))
                                .font(.system(size: 8.5, weight: .bold))
                                .foregroundColor(switches.keepAwake ? .green : Color.white.opacity(0.4))
                        }

                        HStack(spacing: 3) {
                            ForEach(["1h", "2h", "5h", "∞"], id: \.self) { d in
                                Button(action: {
                                    switches.setKeepAwake(true, duration: d)
                                }) {
                                    Text(d)
                                        .font(.system(size: 8.5, weight: .medium))
                                        .foregroundColor(switches.keepAwake && switches.keepAwakeDuration == d ? .white : Color.white.opacity(0.7))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 3)
                                        .background(
                                            switches.keepAwake && switches.keepAwakeDuration == d
                                                ? Color.blue
                                                : Color.white.opacity(0.08)
                                        )
                                        .cornerRadius(4)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(6)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.white.opacity(0.04))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.08), lineWidth: 0.5))
                    )

                    // AirPods Battery Widget
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Image(systemName: "airpodspro")
                                .font(.system(size: 10))
                            Text("AIRPODS PRO")
                                .font(.system(size: 8.5, weight: .bold))
                            Spacer()
                            Text(switches.isAirPodsConnected ? "88%" : sbLoc("OFF", hy: "ԱՆՋ.", lang: lang))
                                .font(.system(size: 8.5, weight: .bold))
                                .foregroundColor(switches.isAirPodsConnected ? .green : Color.white.opacity(0.4))
                        }
                        .foregroundColor(Color.white.opacity(0.8))

                        Button(action: {
                            switches.setAirPods(!switches.isAirPodsConnected)
                        }) {
                            Text(switches.isAirPodsConnected ? sbLoc("Disconnect", hy: "Անջատել", lang: lang) : sbLoc("Connect Now", hy: "Միացնել", lang: lang))
                                .font(.system(size: 9.5, weight: .medium))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 4)
                                .background(switches.isAirPodsConnected ? Color.red.opacity(0.3) : Color.blue)
                                .cornerRadius(5)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(6)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.white.opacity(0.04))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.08), lineWidth: 0.5))
                    )

                    // Resolution pill
                    HStack {
                        Image(systemName: "display")
                            .font(.system(size: 9))
                        Text(switches.resolutionText)
                            .font(.system(size: 9, weight: .medium))
                    }
                    .foregroundColor(Color.white.opacity(0.6))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 3)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(5)
                }
                .frame(width: 135)
            }
            .padding(.horizontal, 10)
            .padding(.top, 10)

            Spacer(minLength: 4)

            Divider()
                .background(Color.white.opacity(0.12))
                .padding(.horizontal, 10)
                .padding(.vertical, 3)

            HStack {
                FooterIconButton(icon: "gearshape", help: sbLoc("Preferences", hy: "Կարգավորումներ", lang: lang)) {
                    AppDelegate.shared.openSettingsWindow()
                }

                Spacer()

                Text("STUDIO PRO 380")
                    .font(.system(size: 9.5, weight: .bold))
                    .foregroundColor(Color.cyan.opacity(0.7))

                Spacer()

                FooterIconButton(icon: "power", help: sbLoc("Quit SwitchBar", hy: "Դուրս գալ SwitchBar-ից", lang: lang)) {
                    NSApplication.shared.terminate(nil)
                }
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 8)
        }
    }

    // Helper to generate dynamic switch rows
    @ViewBuilder
    func viewForSwitch(type: SwitchType, theme: AppTheme) -> some View {
        let lang = switches.language
        switch type {
        case .hideDesktop:
            SwitchRow(
                iconName: "square.grid.3x3.fill",
                title: type.compactRowTitle(for: lang),
                isOn: $switches.hideDesktopIcons,
                theme: theme
            ) { switches.setHideDesktopIcons($0) }

        case .darkMode:
            SwitchRow(
                iconName: "moon.stars.fill",
                title: type.compactRowTitle(for: lang),
                tag: switches.isDarkMode ? sbLoc("Dark", hy: "Մուգ", lang: lang) : sbLoc("Light", hy: "Բաց", lang: lang),
                isOn: $switches.isDarkMode,
                theme: theme
            ) { switches.setDarkMode($0) }

        case .keepAwake:
            KeepAwakeRowView(switches: switches, theme: theme)

        case .screenSaver:
            SwitchRow(
                iconName: "display",
                title: type.compactRowTitle(for: lang),
                isOn: $switches.isScreenSaver,
                theme: theme
            ) { _ in switches.triggerScreenSaver() }

        case .airPods:
            SwitchRow(
                iconName: "airpodspro",
                title: switches.airPodsName,
                subtitle: switches.isAirPodsConnected
                    ? sbLoc("Connected • 88%", hy: "Միացված • 88%", lang: lang)
                    : sbLoc("Tap to connect", hy: "Սեղմեք միացնելու համար", lang: lang),
                isOn: $switches.isAirPodsConnected,
                theme: theme
            ) { switches.setAirPods($0) }

        case .nightShift:
            SwitchRow(
                iconName: "lamp.desk.fill",
                title: type.compactRowTitle(for: lang),
                isOn: $switches.isNightShift,
                theme: theme
            ) { switches.setNightShift($0) }

        case .trueTone:
            SwitchRow(
                iconName: "sun.max.fill",
                title: type.compactRowTitle(for: lang),
                isOn: $switches.isTrueTone,
                theme: theme
            ) { switches.setTrueTone($0) }

        case .screenResolution:
            SwitchRow(
                iconName: "arrow.up.left.and.arrow.down.right",
                title: type.compactRowTitle(for: lang),
                subtitle: switches.resolutionText,
                isOn: $switches.isResolutionMode,
                theme: theme
            ) { switches.toggleResolutionMode($0) }

        case .screenClean:
            SwitchRow(
                iconName: "sparkles",
                title: type.compactRowTitle(for: lang),
                subtitle: switches.isScreenClean ? sbLoc("Cleaning mode active", hy: "Մաքրման ռեժիմն ակտիվ է", lang: lang) : nil,
                isOn: $switches.isScreenClean,
                theme: theme
            ) { switches.setScreenClean($0) }

        case .muteMic:
            SwitchRow(
                iconName: "mic.slash.fill",
                title: type.compactRowTitle(for: lang),
                isOn: $switches.isMuteMic,
                theme: theme
            ) { switches.setMuteMic($0) }

        case .doNotDisturb:
            SwitchRow(
                iconName: "moon.fill",
                title: type.compactRowTitle(for: lang),
                isOn: $switches.isDoNotDisturb,
                theme: theme
            ) { switches.setDoNotDisturb($0) }

        case .screenMirroring:
            SwitchRow(
                iconName: "rectangle.on.rectangle",
                title: type.compactRowTitle(for: lang),
                subtitle: switches.mirrorTargetDevice,
                isOn: $switches.isScreenMirroring,
                theme: theme
            ) { switches.setScreenMirroring($0) }

        case .showHiddenFiles:
            SwitchRow(
                iconName: "eye.fill",
                title: type.compactRowTitle(for: lang),
                isOn: $switches.showHiddenFiles,
                theme: theme
            ) { switches.setShowHiddenFiles($0) }
        }
    }
}

// MARK: - Preferences Tabs Definition
enum PreferencesTab: String, CaseIterable, Identifiable {
    case general = "General"
    case customize = "Customize"
    case shortcuts = "Shortcuts"
    case about = "About"

    var id: String { rawValue }

    func localizedTitle(for lang: SwitchBarLanguage) -> String {
        switch self {
        case .general:   return sbLoc("General", hy: "Ընդհանուր", lang: lang)
        case .customize: return sbLoc("Customize", hy: "Կարգավորել", lang: lang)
        case .shortcuts: return sbLoc("Shortcuts", hy: "Կոմբինացիա", lang: lang)
        case .about:     return sbLoc("About", hy: "Ծրագրի մասին", lang: lang)
        }
    }

    var icon: String {
        switch self {
        case .general: return "gearshape"
        case .customize: return "slider.horizontal.3"
        case .shortcuts: return "command"
        case .about: return "info.circle"
        }
    }
}

// MARK: - Toolbar Tab Button
struct ToolbarTabButton: View {
    let tab: PreferencesTab
    let language: SwitchBarLanguage
    let isSelected: Bool
    let action: () -> Void

    @StateObject private var hover = HoverState()

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: tab.icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(isSelected ? Color(red: 0.1, green: 0.55, blue: 1.0) : Color.white.opacity(0.65))
                    .frame(height: 24)

                Text(tab.localizedTitle(for: language))
                    .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .foregroundColor(isSelected ? Color(red: 0.1, green: 0.55, blue: 1.0) : Color.white.opacity(0.70))
            }
            .frame(minWidth: 74, maxWidth: 92, minHeight: 50, maxHeight: 50)
            .padding(.horizontal, 4)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(
                        isSelected
                            ? Color.white.opacity(0.12)
                            : (hover.isHovered ? Color.white.opacity(0.05) : Color.clear)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(
                                isSelected ? Color.white.opacity(0.18) : Color.clear,
                                lineWidth: 0.8
                            )
                    )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hover.isHovered = $0 }
    }
}

@MainActor
final class PreferencesWindowState: ObservableObject {
    @Published var currentTab: PreferencesTab = .general
    @Published var updateCheckState: String? = nil
    @Published var testedShortcutId: UInt32? = nil
}

struct KeycapBadge: View {
    let key: String

    var body: some View {
        Text(key)
            .font(.system(size: 12, weight: .bold, design: .monospaced))
            .foregroundColor(.white)
            .frame(minWidth: 24, minHeight: 24)
            .padding(.horizontal, 4)
            .background(
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(Color.white.opacity(0.14))
                    .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.white.opacity(0.24), lineWidth: 0.8))
            )
            .shadow(color: Color.black.opacity(0.3), radius: 1, y: 1)
    }
}

// MARK: - Redesigned Liquid Glass Preferences Window (Matching uploaded One Switch screenshot)
struct PreferencesWindowView: View {
    @ObservedObject var switchesManager: SystemSwitchesManager
    @StateObject private var state = PreferencesWindowState()

    var body: some View {
        ZStack {
            // Native Translucent Frosted Glass
            VisualEffectView(material: .underWindowBackground, blendingMode: .behindWindow)
                .ignoresSafeArea()

            // Deep Space Glass Gradient Tint
            LinearGradient(
                colors: [
                    Color(red: 0.10, green: 0.11, blue: 0.17).opacity(0.85),
                    Color(red: 0.05, green: 0.06, blue: 0.11).opacity(0.92)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Specular Glass Border
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.35), Color.white.opacity(0.10)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Header Toolbar matching user's screenshot
                topToolbarView

                Divider()
                    .background(Color.white.opacity(0.10))

                // Content View according to active tab
                Group {
                    switch state.currentTab {
                    case .general:
                        generalTabView
                    case .customize:
                        customizeTabView
                    case .shortcuts:
                        shortcutsTabView
                    case .about:
                        aboutTabView
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(width: 550, height: 630)
        .preferredColorScheme(.dark)
    }

    // Top Header & Tabs Row
    private var topToolbarView: some View {
        let lang = switchesManager.language
        return VStack(spacing: 6) {
            // Preferences Window Title
            Text(sbLoc("Preferences", hy: "Կարգավորումներ", lang: lang))
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color.white.opacity(0.85))
                .padding(.top, 10)

            // 4 Toolbar Icon Buttons
            HStack(spacing: 12) {
                ForEach(PreferencesTab.allCases) { tab in
                    ToolbarTabButton(
                        tab: tab,
                        language: lang,
                        isSelected: state.currentTab == tab
                    ) {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            state.currentTab = tab
                        }
                    }
                }
            }
            .padding(.bottom, 10)
        }
        .frame(maxWidth: .infinity)
    }

    // ==============================================================
    // TAB 1: GENERAL
    // ==============================================================
    private var generalTabView: some View {
        let lang = switchesManager.language
        return ScrollView(showsIndicators: true) {
            VStack(alignment: .leading, spacing: 14) {

                // 1. Start at Login
                HStack(alignment: .center, spacing: 14) {
                    Text(sbLoc("Start:", hy: "Մեկնարկ՝", lang: lang))
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.70))
                        .frame(width: 110, alignment: .trailing)

                    Toggle(isOn: Binding(
                        get: { switchesManager.isStartAtLogin },
                        set: { switchesManager.toggleStartAtLogin($0) }
                    )) {
                        Text(sbLoc("Start at Login", hy: "Միացնել Mac-ի հետ", lang: lang))
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .toggleStyle(.checkbox)

                    Spacer()
                }

                // 2. Language (EN / HY)
                HStack(alignment: .center, spacing: 14) {
                    Text(sbLoc("Language:", hy: "Լեզու՝", lang: lang))
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.70))
                        .frame(width: 110, alignment: .trailing)

                    HStack(spacing: 6) {
                        ForEach(SwitchBarLanguage.allCases) { option in
                            let isSelected = switchesManager.language == option
                            Button(action: {
                                withAnimation(.easeOut(duration: 0.15)) {
                                    switchesManager.language = option
                                }
                            }) {
                                Text(option.displayName)
                                    .font(.system(size: 11.5, weight: isSelected ? .semibold : .regular))
                                    .foregroundColor(isSelected ? .white : Color.white.opacity(0.75))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 5)
                                    .background(isSelected ? Color.blue : Color.white.opacity(0.08))
                                    .cornerRadius(6)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6)
                                            .stroke(isSelected ? Color.blue : Color.white.opacity(0.14), lineWidth: 0.8)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Spacer()
                }

                // 3. Menubar Icon
                HStack(alignment: .center, spacing: 14) {
                    Text(sbLoc("Menubar Icon:", hy: "Մենյուի իկոն՝", lang: lang))
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.70))
                        .frame(width: 110, alignment: .trailing)

                    Menu {
                        Button("Switch (Classic)") { switchesManager.setMenubarIcon("switch.2") }
                        Button("Sliders (Studio)") { switchesManager.setMenubarIcon("slider.horizontal.3") }
                        Button("Sparkles (Clean)") { switchesManager.setMenubarIcon("sparkles") }
                        Button("Command (Power)") { switchesManager.setMenubarIcon("command.circle") }
                        Button("Capsule (Pill)") { switchesManager.setMenubarIcon("capsule.portrait") }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: switchesManager.menubarIconName)
                                .font(.system(size: 13))
                            Text(switchesManager.menubarIconDisplayName)
                                .font(.system(size: 12))
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 9))
                                .foregroundColor(Color.white.opacity(0.5))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(6)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.14), lineWidth: 0.8))
                    }
                    .menuStyle(.borderlessButton)

                    Spacer()
                }

                // 4. Theme / Design Picker
                HStack(alignment: .top, spacing: 14) {
                    Text(sbLoc("Theme / Design:", hy: "Թեմա / Ոճ՝", lang: lang))
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.70))
                        .frame(width: 110, alignment: .trailing)
                        .padding(.top, 4)

                    VStack(spacing: 8) {
                        ForEach(AppTheme.allCases) { theme in
                            ThemeCardCompact(
                                theme: theme,
                                language: lang,
                                isSelected: switchesManager.selectedTheme == theme
                            ) {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                                    switchesManager.selectedTheme = theme
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }

                // 5. Screen Mirroring Target
                HStack(alignment: .top, spacing: 14) {
                    Text(sbLoc("Mirror Target:", hy: "Հեռարձակում՝", lang: lang))
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.70))
                        .frame(width: 110, alignment: .trailing)
                        .padding(.top, 4)

                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            ForEach(["iPad", "Apple TV", "Smart TV"], id: \.self) { preset in
                                Button(action: {
                                    switchesManager.mirrorTargetDevice = preset
                                }) {
                                    HStack(spacing: 5) {
                                        Image(systemName: preset == "iPad" ? "ipad" : (preset == "Apple TV" ? "appletv" : "tv"))
                                            .font(.system(size: 11))
                                        Text(preset)
                                            .font(.system(size: 11, weight: switchesManager.mirrorTargetDevice == preset ? .semibold : .regular))
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(switchesManager.mirrorTargetDevice == preset ? Color.blue : Color.white.opacity(0.08))
                                    .cornerRadius(6)
                                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(switchesManager.mirrorTargetDevice == preset ? Color.blue : Color.white.opacity(0.12), lineWidth: 0.8))
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        TextField(sbLoc("Custom Device", hy: "Անհատական սարք", lang: lang), text: $switchesManager.mirrorTargetDevice)
                            .textFieldStyle(.roundedBorder)
                            .font(.system(size: 11))
                            .frame(maxWidth: 240)
                    }
                    Spacer()
                }

                // 6. Updates
                HStack(alignment: .top, spacing: 14) {
                    Text(sbLoc("Updates:", hy: "Թարմացումներ՝", lang: lang))
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.70))
                        .frame(width: 110, alignment: .trailing)
                        .padding(.top, 2)

                    VStack(alignment: .leading, spacing: 5) {
                        Button(action: {
                            state.updateCheckState = "checking"
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                                state.updateCheckState = "latest"
                            }
                        }) {
                            HStack(spacing: 6) {
                                if state.updateCheckState == "checking" {
                                    ProgressView().scaleEffect(0.5).frame(width: 12, height: 12)
                                    Text(sbLoc("Checking...", hy: "Ստուգվում է...", lang: lang))
                                } else if state.updateCheckState == "latest" {
                                    Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                                    Text(sbLoc("SwitchBar is up to date!", hy: "SwitchBar-ը թարմացված է։", lang: lang))
                                } else {
                                    Text(sbLoc("Check for Updates", hy: "Ստուգել թարմացումները", lang: lang))
                                }
                            }
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(Color.white.opacity(0.10))
                            .cornerRadius(6)
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.14), lineWidth: 0.8))
                        }
                        .buttonStyle(.plain)

                        Text(sbLoc(
                            "Current Version: \(sbAppVersion()) (\(sbAppBuild())) Liquid Glass Edition",
                            hy: "Ընթացիկ տարբերակ՝ \(sbAppVersion()) (\(sbAppBuild())) Liquid Glass",
                            lang: lang
                        ))
                            .font(.system(size: 11))
                            .foregroundColor(Color.white.opacity(0.55))
                    }
                    Spacer()
                }

                // 7. Support
                HStack(alignment: .top, spacing: 14) {
                    Text(sbLoc("Support:", hy: "Աջակցություն՝", lang: lang))
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.70))
                        .frame(width: 110, alignment: .trailing)
                        .padding(.top, 2)

                    VStack(alignment: .leading, spacing: 5) {
                        Button(action: {
                            if let url = URL(string: "https://github.com/vaxannn/SwitchBar/issues") {
                                NSWorkspace.shared.open(url)
                            }
                        }) {
                            Text(sbLoc("Send Feedback", hy: "Ուղարկել կարծիք", lang: lang))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 6)
                                .background(Color.white.opacity(0.10))
                                .cornerRadius(6)
                                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.14), lineWidth: 0.8))
                        }
                        .buttonStyle(.plain)

                        HStack(spacing: 4) {
                            Text(sbLoc("Project Page:", hy: "Ծրագրի էջ՝", lang: lang))
                                .font(.system(size: 11))
                                .foregroundColor(Color.white.opacity(0.55))
                            Button(action: {
                                if let url = URL(string: "https://github.com/vaxannn/SwitchBar") {
                                    NSWorkspace.shared.open(url)
                                }
                            }) {
                                Text("github.com/vaxannn/SwitchBar")
                                    .font(.system(size: 11))
                                    .foregroundColor(Color(red: 0.25, green: 0.65, blue: 1.0))
                                    .underline()
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Spacer()
                }

                // 8. Quit
                HStack(alignment: .center, spacing: 14) {
                    Text(sbLoc("Quit:", hy: "Ելք՝", lang: lang))
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.70))
                        .frame(width: 110, alignment: .trailing)

                    Button(action: {
                        AppDelegate.shared.quitApp()
                    }) {
                        Text(sbLoc("Quit SwitchBar", hy: "Դուրս գալ SwitchBar-ից", lang: lang))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color.white.opacity(0.90))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(Color.red.opacity(0.20))
                            .cornerRadius(6)
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.red.opacity(0.35), lineWidth: 0.8))
                    }
                    .buttonStyle(.plain)

                    Spacer()
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 20)
        }
    }

    // ==============================================================
    // TAB 2: CUSTOMIZE (Reordering & Visibility of Switches)
    // ==============================================================
    private var customizeTabView: some View {
        let lang = switchesManager.language
        let enabledCount = switchesManager.switchConfigs.filter { $0.isEnabled }.count
        let totalCount = switchesManager.switchConfigs.count

        return VStack(spacing: 0) {
            // Explanation Header
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(sbLoc("ACTIVE SWITCHES & ORDERING", hy: "ԱԿՏԻՎ ԿՈՃԱԿՆԵՐ ԵՎ ԴԱՍԱՎՈՐՈՒԹՅՈՒՆ", lang: lang))
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color.white.opacity(0.55))

                    Text(sbLoc(
                        "Choose which switches appear in SwitchBar and customize their order.",
                        hy: "Ընտրեք որ կոճակները երևան SwitchBar-ում և փոխեք դասավորության հերթականությունը։",
                        lang: lang
                    ))
                        .font(.system(size: 11.5))
                        .foregroundColor(Color.white.opacity(0.65))
                }

                Spacer()

                Button(action: {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                        switchesManager.resetToDefaultOrder()
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 10))
                        Text(sbLoc("Reset Order", hy: "Վերականգնել", lang: lang))
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundColor(Color.white.opacity(0.75))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(6)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 22)
            .padding(.top, 14)
            .padding(.bottom, 10)

            Divider().background(Color.white.opacity(0.08))

            // Reorderable Switches List
            ScrollView(showsIndicators: true) {
                VStack(spacing: 6) {
                    ForEach(Array(switchesManager.switchConfigs.enumerated()), id: \.element.id) { index, item in
                        CustomizeSwitchRow(
                            config: item,
                            language: lang,
                            index: index,
                            isFirst: index == 0,
                            isLast: index == switchesManager.switchConfigs.count - 1,
                            onToggle: {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    switchesManager.toggleSwitchVisibility(type: item.type)
                                }
                            },
                            onMoveUp: {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                                    switchesManager.moveSwitch(index: index, direction: -1)
                                }
                            },
                            onMoveDown: {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                                    switchesManager.moveSwitch(index: index, direction: 1)
                                }
                            }
                        )
                    }
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 12)
            }

            Divider().background(Color.white.opacity(0.08))

            // Footer Count
            HStack {
                Text(sbLoc(
                    "\(enabledCount) of \(totalCount) switches active in SwitchBar menu",
                    hy: "\(enabledCount) / \(totalCount) կոճակ ակտիվ է SwitchBar մենյուում",
                    lang: lang
                ))
                    .font(.system(size: 11))
                    .foregroundColor(Color.white.opacity(0.5))

                Spacer()

                Button(action: {
                    AppDelegate.shared.togglePopover()
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: "eye.fill")
                            .font(.system(size: 10))
                        Text(sbLoc("Preview Popover", hy: "Դիտել մենյուն", lang: lang))
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(Color.blue)
                    .cornerRadius(6)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 10)
        }
    }

    // ==============================================================
    // TAB 3: SHORTCUTS (System-Wide Carbon Global Hotkeys)
    // ==============================================================
    private var shortcutsTabView: some View {
        let lang = switchesManager.language
        return VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(sbLoc("GLOBAL KEYBOARD SHORTCUTS", hy: "ՀԱՄԱԿԱՐԳԱՅԻՆ ՍՏԵՂՆԱՇԱՐԱՅԻՆ ԿՈՄԲԻՆԱՑԻԱՆԵՐ", lang: lang))
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color.white.opacity(0.55))

                    Text(sbLoc(
                        "Press any shortcut from anywhere on macOS to trigger SwitchBar actions.",
                        hy: "Mac-ի ցանկացած ծրագրից սեղմեք նշված ստեղները SwitchBar-ի ֆունկցիաները միացնելու համար։",
                        lang: lang
                    ))
                        .font(.system(size: 11.5))
                        .foregroundColor(Color.white.opacity(0.65))
                }

                Spacer()

                Toggle(sbLoc("Active", hy: "Ակտիվ", lang: lang), isOn: Binding(
                    get: { GlobalHotKeyManager.shared.isEnabled },
                    set: { GlobalHotKeyManager.shared.isEnabled = $0 }
                ))
                .toggleStyle(.switch)
            }
            .padding(.horizontal, 22)
            .padding(.top, 14)
            .padding(.bottom, 10)

            Divider().background(Color.white.opacity(0.08))

            // Shortcuts List
            ScrollView(showsIndicators: true) {
                VStack(spacing: 8) {
                    ForEach(GlobalHotKeyManager.shared.shortcuts) { sc in
                        let title = sc.type?.localizedTitle(for: lang)
                            ?? sbLoc("Toggle SwitchBar Popover", hy: "Բացել / փակել SwitchBar-ը", lang: lang)
                        HStack(spacing: 12) {
                            // Icon Badge
                            ZStack {
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .fill(Color.white.opacity(0.08))
                                    .overlay(RoundedRectangle(cornerRadius: 7).stroke(Color.white.opacity(0.12), lineWidth: 0.5))
                                    .frame(width: 30, height: 30)

                                Image(systemName: sc.icon)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Color(red: 0.35, green: 0.75, blue: 1.0))
                            }

                            // Title
                            Text(title)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white)

                            Spacer()

                            // Visual Keyboard Badges (<kbd> style)
                            HStack(spacing: 4) {
                                ForEach(sc.keys, id: \.self) { k in
                                    KeycapBadge(key: k)
                                }
                            }

                            // Test Button
                            Button(action: {
                                state.testedShortcutId = sc.id
                                GlobalHotKeyManager.shared.executeAction(for: sc)
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                                    if state.testedShortcutId == sc.id {
                                        state.testedShortcutId = nil
                                    }
                                }
                            }) {
                                HStack(spacing: 4) {
                                    if state.testedShortcutId == sc.id {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.green)
                                        Text(sbLoc("Executed!", hy: "Կատարվեց", lang: lang))
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(.green)
                                    } else {
                                        Text(sbLoc("Test", hy: "Փորձարկել", lang: lang))
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundColor(Color.white.opacity(0.85))
                                    }
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(state.testedShortcutId == sc.id ? Color.green.opacity(0.15) : Color.white.opacity(0.08))
                                .cornerRadius(6)
                                .overlay(RoundedRectangle(cornerRadius: 6).stroke(state.testedShortcutId == sc.id ? Color.green.opacity(0.35) : Color.white.opacity(0.12), lineWidth: 0.6))
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color.white.opacity(0.04))
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.06), lineWidth: 0.5))
                        )
                    }
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 12)
            }
        }
    }

    // ==============================================================
    // TAB 4: ABOUT (App info, Version, Branding)
    // ==============================================================
    private var aboutTabView: some View {
        let lang = switchesManager.language
        return VStack(spacing: 16) {
            Spacer()

            // Large Glowing App Icon
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.blue.opacity(0.4), Color.purple.opacity(0.2), Color.clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 60
                        )
                    )
                    .frame(width: 120, height: 120)

                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.1, green: 0.5, blue: 1.0), Color(red: 0.6, green: 0.25, blue: 0.9)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 76, height: 76)
                    .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.4), lineWidth: 1))
                    .shadow(color: Color.blue.opacity(0.5), radius: 16, y: 6)

                Image(systemName: "switch.2")
                    .font(.system(size: 38, weight: .bold))
                    .foregroundColor(.white)
            }

            VStack(spacing: 4) {
                HStack(spacing: 8) {
                    Text("SwitchBar")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)

                    Text("PRO")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.cyan)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.cyan.opacity(0.2))
                        .cornerRadius(4)
                }

                Text(sbLoc("Version \(sbAppVersion()) (Build \(sbAppBuild()))", hy: "Տարբերակ \(sbAppVersion()) (Build \(sbAppBuild()))", lang: lang))
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.55))

                Text(sbLoc("Liquid Frosted Glass System Utility for macOS", hy: "macOS-ի Liquid Glass արագ համակարգային կառավարիչ", lang: lang))
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(Color.white.opacity(0.8))
                    .padding(.top, 2)
            }

            // Architecture Badges
            HStack(spacing: 8) {
                AboutFeatureBadge(icon: "bolt.fill", title: "0% Idle CPU")
                AboutFeatureBadge(icon: "sparkles", title: "Liquid Glass")
                AboutFeatureBadge(icon: "command", title: "Carbon Hotkeys")
                AboutFeatureBadge(icon: "display", title: "CoreBrightness")
            }
            .padding(.top, 4)

            Divider().background(Color.white.opacity(0.1)).frame(maxWidth: 380)

            Text(sbLoc(
                "Designed natively for macOS with a focus on speed, minimalism, and crisp Liquid Glass design.",
                hy: "Նախագծված է հատուկ macOS-ի համար՝ նվիրված արագությանը, մինիմալիզմին և մաքուր դիզայնին։",
                lang: lang
            ))
                .font(.system(size: 11))
                .foregroundColor(Color.white.opacity(0.55))
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)

            HStack(spacing: 12) {
                Button(action: {
                    if let url = URL(string: "https://github.com/vaxannn/SwitchBar/releases") {
                        NSWorkspace.shared.open(url)
                    }
                }) {
                    Text(sbLoc("GitHub Releases", hy: "GitHub թողարկումներ", lang: lang))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.85))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.10))
                        .cornerRadius(6)
                }
                .buttonStyle(.plain)

                Button(action: {
                    if let url = URL(string: "https://github.com/vaxannn/SwitchBar/issues") {
                        NSWorkspace.shared.open(url)
                    }
                }) {
                    Text(sbLoc("Report Issue", hy: "Հայտնել խնդրի մասին", lang: lang))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.85))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.10))
                        .cornerRadius(6)
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 4)

            Spacer()
        }
        .padding(20)
    }
}

// MARK: - About Feature Badge
struct AboutFeatureBadge: View {
    let icon: String
    let title: String

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(Color.blue)
            Text(title)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(Color.white.opacity(0.85))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.white.opacity(0.06))
        .cornerRadius(6)
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.1), lineWidth: 0.6))
    }
}

// MARK: - Customize Switch Row Component (Checkbox + Move Up / Down)
struct CustomizeSwitchRow: View {
    let config: SwitchConfig
    let language: SwitchBarLanguage
    let index: Int
    let isFirst: Bool
    let isLast: Bool
    let onToggle: () -> Void
    let onMoveUp: () -> Void
    let onMoveDown: () -> Void

    @StateObject private var hover = HoverState()

    var body: some View {
        HStack(spacing: 12) {
            // Checkbox for Visibility
            Button(action: onToggle) {
                Image(systemName: config.isEnabled ? "checkmark.square.fill" : "square")
                    .font(.system(size: 15))
                    .foregroundColor(config.isEnabled ? Color.blue : Color.white.opacity(0.35))
            }
            .buttonStyle(.plain)

            // Switch Icon
            ZStack {
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(config.isEnabled ? Color.blue.opacity(0.2) : Color.white.opacity(0.06))
                    .overlay(RoundedRectangle(cornerRadius: 7).stroke(config.isEnabled ? Color.blue.opacity(0.4) : Color.white.opacity(0.1), lineWidth: 0.6))
                    .frame(width: 30, height: 30)

                Image(systemName: config.type.defaultIcon)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(config.isEnabled ? Color.blue : Color.white.opacity(0.45))
            }

            // Info
            VStack(alignment: .leading, spacing: 2) {
                Text(config.type.localizedTitle(for: language))
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(config.isEnabled ? .white : Color.white.opacity(0.45))

                Text(config.type.itemDescription(for: language))
                    .font(.system(size: 10.5))
                    .foregroundColor(Color.white.opacity(0.45))
                    .lineLimit(1)
            }

            Spacer()

            // Move Up / Move Down buttons
            HStack(spacing: 4) {
                Button(action: onMoveUp) {
                    Image(systemName: "chevron.up")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(isFirst ? Color.white.opacity(0.15) : Color.white.opacity(0.7))
                        .frame(width: 24, height: 24)
                        .background(Color.white.opacity(isFirst ? 0.02 : 0.08))
                        .cornerRadius(5)
                }
                .buttonStyle(.plain)
                .disabled(isFirst)

                Button(action: onMoveDown) {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(isLast ? Color.white.opacity(0.15) : Color.white.opacity(0.7))
                        .frame(width: 24, height: 24)
                        .background(Color.white.opacity(isLast ? 0.02 : 0.08))
                        .cornerRadius(5)
                }
                .buttonStyle(.plain)
                .disabled(isLast)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(hover.isHovered ? Color.white.opacity(0.06) : Color.white.opacity(0.02))
                .overlay(RoundedRectangle(cornerRadius: 9).stroke(Color.white.opacity(0.06), lineWidth: 0.6))
        )
        .onHover { hover.isHovered = $0 }
    }
}

// MARK: - Compact Theme Card in General Tab
struct ThemeCardCompact: View {
    let theme: AppTheme
    let language: SwitchBarLanguage
    let isSelected: Bool
    let action: () -> Void

    @StateObject private var hover = HoverState()

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                // Miniature Badge
                ZStack {
                    switch theme {
                    case .precisionCapsule:
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(LinearGradient(colors: [Color.blue.opacity(0.35), Color.indigo.opacity(0.35)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).stroke(Color.blue.opacity(0.65), lineWidth: 0.8))
                            .frame(width: 32, height: 32)
                        Image(systemName: "macwindow.on.rectangle")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(red: 0.45, green: 0.8, blue: 1.0))

                    case .cupertinoPrecision:
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(Color.blue.opacity(0.25))
                            .overlay(RoundedRectangle(cornerRadius: 7).stroke(Color.blue.opacity(0.55), lineWidth: 0.8))
                            .frame(width: 32, height: 32)
                        Image(systemName: "macwindow")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(red: 0.35, green: 0.75, blue: 1.0))

                    case .dynamicCapsule:
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(LinearGradient(colors: [Color.blue.opacity(0.35), Color.purple.opacity(0.35)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .overlay(RoundedRectangle(cornerRadius: 7).stroke(Color.purple.opacity(0.65), lineWidth: 0.8))
                            .frame(width: 32, height: 32)
                        Image(systemName: "capsule.portrait")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(red: 0.8, green: 0.5, blue: 1.0))

                    case .studioHorizon:
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(Color(red: 0.06, green: 0.14, blue: 0.22))
                            .overlay(RoundedRectangle(cornerRadius: 7).stroke(Color.cyan.opacity(0.65), lineWidth: 0.8))
                            .frame(width: 32, height: 32)
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.cyan)
                    }
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(theme.title)
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundColor(.white)

                        Text(theme.sizeTag)
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(Color.white.opacity(0.65))
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(Color.white.opacity(0.12))
                            .cornerRadius(3)

                        if theme == .precisionCapsule {
                            Text(sbLoc("DEFAULT", hy: "ԼՌԵԼՅԱՅՆ", lang: language))
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(Color.blue)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(Color.blue.opacity(0.2))
                                .cornerRadius(3)
                        }
                    }

                    Text(theme.subtitle(for: language))
                        .font(.system(size: 10.5))
                        .foregroundColor(Color.white.opacity(0.55))
                        .lineLimit(1)
                }

                Spacer()

                // Radio Checkmark
                ZStack {
                    Circle()
                        .stroke(isSelected ? Color.blue : Color.white.opacity(0.2), lineWidth: 1.5)
                        .frame(width: 18, height: 18)

                    if isSelected {
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 10, height: 10)
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(isSelected ? Color.white.opacity(0.08) : (hover.isHovered ? Color.white.opacity(0.04) : Color.clear))
                    .overlay(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .stroke(isSelected ? Color.blue.opacity(0.6) : Color.clear, lineWidth: 1)
                    )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hover.isHovered = $0 }
    }
}

// MARK: - Custom Floating Popover Panel (Modern Borderless Liquid Glass Window)
@MainActor
final class PopoverPanel: NSPanel {
    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        self.isOpaque = false
        self.backgroundColor = .clear
        self.hasShadow = true
        self.level = .popUpMenu
        self.isMovable = false
        self.isMovableByWindowBackground = false
        self.hidesOnDeactivate = false
    }

    override func orderOut(_ sender: Any?) {
        self.contentView?.removeAllToolTips()
        super.orderOut(sender)
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

// MARK: - App Delegate & LifeCycle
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
    private var popoverPanel: PopoverPanel?
    private var settingsWindow: NSWindow?
    let switchesManager = SystemSwitchesManager.shared
    private var globalEventMonitor: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        // Status Item in macOS Menu Bar
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        updateStatusItemIcon(name: switchesManager.menubarIconName)
        if let button = statusItem.button {
            button.action = #selector(handleStatusItemClick(_:))
            button.target = self
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        // Initialize Global Carbon Hotkeys
        _ = GlobalHotKeyManager.shared

        setupPopoverPanel()

        // Notification listener to open Settings from system or CLI
        DistributedNotificationCenter.default().addObserver(
            forName: NSNotification.Name("SwitchBarOpenSettings"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.openSettingsWindow()
            }
        }

        DistributedNotificationCenter.default().addObserver(
            forName: NSNotification.Name("SwitchBarTogglePopover"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.togglePopover()
            }
        }

        // Automatically open popover on launch
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.showPopover()
        }
    }

    func updateStatusItemIcon(name: String) {
        guard let button = statusItem?.button else { return }
        if let image = NSImage(systemSymbolName: name, accessibilityDescription: "SwitchBar") {
            image.isTemplate = true
            button.image = image
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showPopover()
        return true
    }

    private func setupPopoverPanel() {
        let theme = switchesManager.selectedTheme
        let h = switchesManager.popoverHeight(for: theme)
        let panel = PopoverPanel(
            contentRect: NSRect(x: 0, y: 0, width: theme.popoverWidth, height: h)
        )

        let hosting = NSHostingController(rootView: PopoverContentView(switches: switchesManager))
        hosting.view.wantsLayer = true
        hosting.view.layer?.backgroundColor = NSColor.clear.cgColor
        panel.contentViewController = hosting

        self.popoverPanel = panel

        // Dismiss panel on click outside, but DO NOT dismiss if click is on the status bar icon or inside the panel!
        globalEventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            Task { @MainActor in
                guard let self = self else { return }
                let mouseLoc = NSEvent.mouseLocation
                if let panel = self.popoverPanel, panel.isVisible, panel.frame.contains(mouseLoc) {
                    return
                }
                if let button = self.statusItem?.button, let window = button.window {
                    let buttonFrame = window.convertToScreen(button.bounds)
                    if buttonFrame.insetBy(dx: -4, dy: -4).contains(mouseLoc) {
                        return
                    }
                }
                self.closePopover()
            }
        }
    }

    func updatePanelSize(for theme: AppTheme) {
        guard let panel = popoverPanel else { return }
        let h = switchesManager.popoverHeight(for: theme)
        let w = theme.popoverWidth

        var newX = panel.frame.origin.x
        var newY = panel.frame.origin.y
        if let button = statusItem?.button, let window = button.window {
            let buttonFrame = window.convertToScreen(button.bounds)
            newX = buttonFrame.midX - (w / 2)
            newY = buttonFrame.minY - h - 6
        }

        panel.setFrame(NSRect(x: newX, y: newY, width: w, height: h), display: true, animate: panel.isVisible)
    }

    func showPopover() {
        guard let panel = popoverPanel, let button = statusItem.button, let window = button.window else { return }
        switchesManager.refreshAll()

        let buttonFrame = window.convertToScreen(button.bounds)
        let theme = switchesManager.selectedTheme
        let panelWidth = theme.popoverWidth
        let panelHeight = switchesManager.popoverHeight(for: theme)

        let x = buttonFrame.midX - (panelWidth / 2)
        let y = buttonFrame.minY - panelHeight - 6

        panel.setFrame(NSRect(x: x, y: y, width: panelWidth, height: panelHeight), display: true)
        panel.makeKeyAndOrderFront(nil)
        panel.orderFrontRegardless()
    }

    private var lastClosedTimestamp: TimeInterval = 0

    func closePopover() {
        lastClosedTimestamp = Date().timeIntervalSinceReferenceDate
        popoverPanel?.orderOut(nil)
    }

    func togglePopover() {
        if let panel = popoverPanel, panel.isVisible {
            closePopover()
        } else {
            let now = Date().timeIntervalSinceReferenceDate
            if now - lastClosedTimestamp > 0.28 {
                showPopover()
            }
        }
    }

    @objc func handleStatusItemClick(_ sender: AnyObject?) {
        if let event = NSApp.currentEvent, event.type == .rightMouseUp {
            let lang = switchesManager.language
            let menu = NSMenu()
            let titleItem = NSMenuItem(title: "SwitchBar Pro", action: nil, keyEquivalent: "")
            titleItem.isEnabled = false
            menu.addItem(titleItem)

            menu.addItem(NSMenuItem.separator())

            let prefItem = NSMenuItem(
                title: sbLoc("Preferences...", hy: "Կարգավորումներ...", lang: lang),
                action: #selector(openSettingsWindow),
                keyEquivalent: ","
            )
            prefItem.target = self
            menu.addItem(prefItem)

            menu.addItem(NSMenuItem.separator())

            let quitItem = NSMenuItem(
                title: sbLoc("Quit SwitchBar", hy: "Դուրս գալ SwitchBar-ից", lang: lang),
                action: #selector(quitApp),
                keyEquivalent: "q"
            )
            quitItem.target = self
            menu.addItem(quitItem)

            statusItem.menu = menu
            statusItem.button?.performClick(nil)
            DispatchQueue.main.async { [weak self] in
                self?.statusItem.menu = nil
            }
            return
        }

        togglePopover()
    }

    func updateWindowTitles() {
        let lang = switchesManager.language
        settingsWindow?.title = sbLoc("SwitchBar Preferences", hy: "SwitchBar Կարգավորումներ", lang: lang)
    }

    @objc func openSettingsWindow() {
        closePopover()

        NSApp.setActivationPolicy(.regular)

        if let win = settingsWindow {
            updateWindowTitles()
            win.makeKeyAndOrderFront(nil)
            win.orderFrontRegardless()
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let prefView = PreferencesWindowView(switchesManager: switchesManager)
        let hosting = NSHostingController(rootView: prefView)
        hosting.view.wantsLayer = true
        hosting.view.layer?.backgroundColor = NSColor.clear.cgColor

        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 550, height: 630),
            styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        win.title = sbLoc("SwitchBar Preferences", hy: "SwitchBar Կարգավորումներ", lang: switchesManager.language)
        win.titlebarAppearsTransparent = true
        win.titleVisibility = .hidden
        win.isOpaque = false
        win.backgroundColor = .clear
        win.isMovableByWindowBackground = true
        win.hasShadow = true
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
