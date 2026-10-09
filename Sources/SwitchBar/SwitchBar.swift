import Cocoa
import SwiftUI

// MARK: - Dark Mode Manager
@MainActor
final class DarkModeManager: ObservableObject {
    @Published var isDarkMode: Bool = false
    
    init() {
        self.isDarkMode = Self.queryDarkMode()
        
        // Listen to macOS system theme changes in real-time
        DistributedNotificationCenter.default().addObserver(
            forName: NSNotification.Name("AppleInterfaceThemeChangedNotification"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.isDarkMode = DarkModeManager.queryDarkMode()
            }
        }
    }
    
    static func queryDarkMode() -> Bool {
        if let mode = CFPreferencesCopyAppValue("AppleInterfaceStyle" as CFString, kCFPreferencesAnyApplication) as? String {
            return mode == "Dark"
        }
        return false
    }
    
    func setDarkMode(_ enabled: Bool) {
        self.isDarkMode = enabled
        DispatchQueue.global(qos: .userInitiated).async {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
            process.arguments = [
                "-e",
                "tell application \"System Events\" to tell appearance preferences to set dark mode to \(enabled)"
            ]
            do {
                try process.run()
            } catch {
                print("Failed to run osascript: \(error)")
            }
        }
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
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}

// MARK: - Individual Switch Row (Control Center style)
struct SwitchRow: View {
    let iconName: String
    let title: String
    var subtitle: String? = nil
    @Binding var isOn: Bool
    var onChange: (Bool) -> Void

    var body: some View {
        HStack(spacing: 14) {
            // Icon
            ZStack {
                Image(systemName: iconName)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(.white)
            }
            .frame(width: 26, height: 26)

            // Text labels
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)

                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(Color.white.opacity(0.55))
                }
            }

            Spacer()

            // Native Apple Toggle with vivid blue accent
            Toggle("", isOn: Binding(
                get: { isOn },
                set: { val in
                    isOn = val
                    onChange(val)
                }
            ))
            .toggleStyle(SwitchToggleStyle(tint: Color(red: 0.0, green: 0.48, blue: 1.0)))
            .labelsHidden()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}

// MARK: - Main Popover View
struct PopoverContentView: View {
    @ObservedObject var darkModeManager: DarkModeManager

    var body: some View {
        ZStack {
            // Visual Effect (macOS dynamic blur)
            VisualEffectView(material: .popover, blendingMode: .behindWindow)
                .ignoresSafeArea()

            // Subtle dark overlay to match screenshot tone
            Color.black.opacity(0.3)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header Bar
                HStack {
                    Text("SwitchBar")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(Color.white.opacity(0.85))
                    
                    Spacer()
                    
                    Button(action: {
                        NSApplication.shared.terminate(nil)
                    }) {
                        Image(systemName: "power")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(Color.white.opacity(0.55))
                            .padding(4)
                    }
                    .buttonStyle(.plain)
                    .help("Փակել ծրագիրը")
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 8)

                Divider()
                    .background(Color.white.opacity(0.12))

                // Switches List
                VStack(spacing: 0) {
                    // Feature 1: Dark Mode
                    SwitchRow(
                        iconName: "moon.stars.fill",
                        title: "Dark Mode",
                        subtitle: darkModeManager.isDarkMode ? "Միացված է" : "Անջատված է",
                        isOn: $darkModeManager.isDarkMode
                    ) { newValue in
                        darkModeManager.setDarkMode(newValue)
                    }

                    Divider()
                        .background(Color.white.opacity(0.08))
                        .padding(.horizontal, 16)
                }
                .padding(.vertical, 2)

                Spacer(minLength: 0)
            }
        }
        .frame(width: 310, height: 110)
        .preferredColorScheme(.dark)
    }
}

// MARK: - App Delegate
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private let darkModeManager = DarkModeManager()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        // Status Item in macOS Menu Bar
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            if let image = NSImage(systemSymbolName: "switch.2", accessibilityDescription: "SwitchBar") {
                image.isTemplate = true
                button.image = image
            }
            button.action = #selector(togglePopover(_:))
            button.target = self
        }

        // Popover Window
        let pop = NSPopover()
        pop.contentSize = NSSize(width: 310, height: 110)
        pop.behavior = .transient
        pop.animates = true
        pop.contentViewController = NSHostingController(
            rootView: PopoverContentView(darkModeManager: darkModeManager)
        )
        self.popover = pop
    }

    @objc func togglePopover(_ sender: AnyObject?) {
        guard let button = statusItem.button else { return }

        if popover.isShown {
            popover.performClose(sender)
        } else {
            NSApp.activate(ignoringOtherApps: true)
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }
}

// MARK: - App Entrypoint
@main
struct SwitchBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}
