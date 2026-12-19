# SwitchBar

<p align="center">
  <img src="Resources/AppIcon.png" width="128" height="128" alt="SwitchBar Icon" />
</p>

<p align="center">
  <strong>A lightweight, native macOS Menu Bar utility for instant system toggles and quick controls.</strong>
</p>

<p align="center">
  <a href="https://github.com/vaxannn/SwitchBar/releases/latest">
    <img src="https://img.shields.io/github/v/release/vaxannn/SwitchBar?style=for-the-badge&label=Download%20DMG&color=2ea44f" alt="Download Latest Release" />
  </a>
  <img src="https://img.shields.io/badge/macOS-13.0%2B-000000?style=for-the-badge&logo=apple&logoColor=white" alt="macOS 13+" />
  <img src="https://img.shields.io/badge/Apple-Notarized-2ea44f?style=for-the-badge&logo=apple&logoColor=white" alt="Apple Notarized" />
  <img src="https://img.shields.io/badge/Swift-SwiftUI-F05138?style=for-the-badge&logo=swift&logoColor=white" alt="Swift" />
</p>

---

## Features

- **Display & Appearance:** One-click toggles for **Dark Mode**, **True Tone**, **Night Shift**, **Hide Desktop Icons**, **Screen Saver**, and **Screen Mirroring**.
- **Focus & Productivity:** **Keep Awake** (with inline duration picker), **Do Not Disturb** live sync, and **Show Hidden Files** in Finder.
- **Audio & Hardware:** **Mute Microphone**, one-tap **AirPods** quick connect via native `IOBluetooth`, and **Screen Clean Mode** (full-screen black overlay that locks keyboard input while cleaning your display).
- **Liquid Glass Themes:** Multiple compact Control Center-inspired themes (*Cupertino Dynamic Pro*, *Cupertino Precision*, *Dynamic Capsule*, *Studio Horizon*) with native `.hudWindow` frosted vibrancy.
- **Bilingual Interface (`EN` / `HY`):** Launches in English by default with instant switching between English (`EN`) and Armenian (`HY`) in Preferences.
- **Zero Dock Clutter:** Runs cleanly as a pure AppKit menu bar accessory app (`LSUIElement`) with minimal memory and CPU footprint.

---

## Download & Install

1. Download **`SwitchBar-1.1.0.dmg`** (or `.zip`) from the [**Latest Release**](https://github.com/vaxannn/SwitchBar/releases/latest).
2. Open the `.dmg`, drag **SwitchBar** into **Applications**, and launch — signed with Apple Developer ID and notarized by Apple for instant Gatekeeper approval.

---

## Requirements

- macOS 13.0 (Ventura) or newer
- Swift 5.9+ / Swift 6 (if building from source)

---

## Build from Source

```bash
# Build release bundle and install to /Applications
./build_app.sh

# Launch SwitchBar
open /Applications/SwitchBar.app
```
