import Cocoa
import SwiftUI
import IOKit.pwr_mgt

// MARK: - System Switches Manager (Zero-Polling, Push Notification Driven)
@MainActor
final class SystemSwitchesManager: ObservableObject {
    @Published var isDarkMode: Bool = false
    @Published var hideDesktopIcons: Bool = false
    @Published var keepAwake: Bool = false
    @Published var showHiddenFiles: Bool = false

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
        if let val = CFPreferencesCopyAppValue("CreateDesktop" as CFString, "com.apple.finder" as CFString) as? Bool {
            return !val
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
        if let val = CFPreferencesCopyAppValue("AppleShowAllFiles" as CFString, "com.apple.finder" as CFString) as? Bool {
            return val
        }
        if let str = CFPreferencesCopyAppValue("AppleShowAllFiles" as CFString, "com.apple.finder" as CFString) as? String {
            return str == "YES" || str == "true"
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

// MARK: - Row Divider
struct RowDivider: View {
    var body: some View {
        Divider()
            .background(Color.white.opacity(0.12))
            .padding(.horizontal, 14)
    }
}

// MARK: - Switch Row (Compact, Exact One Switch / Reference Style)
struct SwitchRow: View {
    let iconName: String
    let title: String
    var subtitle: String? = nil
    @Binding var isOn: Bool
    var onChange: (Bool) -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Icon Container (clean centered alignment)
            ZStack {
                Image(systemName: iconName)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.white)
            }
            .frame(width: 24, height: 24)

            // Text Labels
            VStack(alignment: .leading, spacing: 1.5) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white)

                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.system(size: 10.5))
                        .foregroundColor(Color.white.opacity(0.65))
                }
            }

            Spacer(minLength: 8)

            // Apple Native Blue Switch
            Toggle("", isOn: Binding(
                get: { isOn },
                set: { val in
                    isOn = val
                    onChange(val)
                }
            ))
            .toggleStyle(SwitchToggleStyle(tint: Color(red: 0.05, green: 0.48, blue: 1.0)))
            .labelsHidden()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, subtitle == nil ? 7.5 : 5.5)
        .contentShape(Rectangle())
    }
}

// MARK: - Popover Content View (Translucent, Compact, Zero-Lag)
struct PopoverContentView: View {
    @ObservedObject var switches: SystemSwitchesManager

    var body: some View {
        ZStack {
            // Native macOS vibrant frosted glass (HUD translucency)
            VisualEffectView(material: .hudWindow, blendingMode: .behindWindow)
                .ignoresSafeArea()

            // Subtle luminous glass reflection
            LinearGradient(
                colors: [Color.white.opacity(0.06), Color.white.opacity(0.01), Color.black.opacity(0.04)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Switches List (starts directly at top, no bulky header)
                VStack(spacing: 0) {
                    SwitchRow(
                        iconName: "square.grid.3x3.fill",
                        title: "Hide Desktop Icons",
                        isOn: $switches.hideDesktopIcons
                    ) { val in
                        switches.setHideDesktopIcons(val)
                    }

                    RowDivider()

                    SwitchRow(
                        iconName: "moon.stars.fill",
                        title: "Dark Mode",
                        isOn: $switches.isDarkMode
                    ) { val in
                        switches.setDarkMode(val)
                    }

                    RowDivider()

                    SwitchRow(
                        iconName: "cup.and.saucer.fill",
                        title: "Keep Awake",
                        subtitle: "Activate indefinitely",
                        isOn: $switches.keepAwake
                    ) { val in
                        switches.setKeepAwake(val)
                    }

                    RowDivider()

                    SwitchRow(
                        iconName: "eye.fill",
                        title: "Show Hidden Files",
                        isOn: $switches.showHiddenFiles
                    ) { val in
                        switches.setShowHiddenFiles(val)
                    }
                }
                .padding(.top, 6)

                Spacer(minLength: 2)

                // Ultra-subtle minimal footer
                HStack {
                    Text("SwitchBar")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.25))

                    Spacer()

                    Button(action: {
                        NSApplication.shared.terminate(nil)
                    }) {
                        Image(systemName: "power")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(Color.white.opacity(0.35))
                            .padding(4)
                    }
                    .buttonStyle(.plain)
                    .help("Փակել SwitchBar-ը")
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 6)
            }
        }
        .frame(width: 255, height: 185)
        .preferredColorScheme(.dark)
        .onAppear {
            switches.refreshAll()
        }
    }
}

// MARK: - App Entrypoint & Delegate
@MainActor
@main
final class AppDelegate: NSObject, NSApplicationDelegate {
    static let shared = AppDelegate()

    static func main() {
        let app = NSApplication.shared
        app.delegate = AppDelegate.shared
        app.finishLaunching()
        app.run()
    }

    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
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
        pop.contentSize = NSSize(width: 255, height: 185)
        pop.behavior = .transient
        pop.animates = true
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
            let titleItem = NSMenuItem(title: "SwitchBar", action: nil, keyEquivalent: "")
            titleItem.isEnabled = false
            menu.addItem(titleItem)
            menu.addItem(NSMenuItem.separator())
            menu.addItem(NSMenuItem(title: "Quit SwitchBar", action: #selector(quitApp), keyEquivalent: "q"))

            statusItem.menu = menu
            statusItem.button?.performClick(nil)
            statusItem.menu = nil
            return
        }

        // Left-click or script trigger toggles popover
        guard let button = statusItem.button else { return }

        if popover.isShown {
            popover.performClose(sender)
        } else {
            switchesManager.refreshAll()
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }

    @objc func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}
