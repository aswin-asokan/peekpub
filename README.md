# Trelza PeekPub 🐦

![peekpub_round](https://github.com/user-attachments/assets/21432c25-7332-4708-a8a8-0d6cf079e009)

Trelza PeekPub is a clean and lightweight pub.dev tracker app built to help developers browse, search, and explore Flutter/Dart packages effortlessly. Whether you're looking for the latest package versions, supported platforms, or official links (pub.dev, docs, GitHub), PeekPub helps you quickly find the perfect package for your project.

### 🚀 Features
- Browse and search all packages from pub.dev
- View key package details: version, release date, SDK/Flutter compatibility, platforms
- Quick access to pub.dev, documentation, and GitHub links
- Clearly shows if a package is discontinued
- Save packages offline in Favorites and see when a newer stable version is available
- Choose Projects and Favorites alerts independently under **Settings → Notification settings** on Linux, macOS, Windows, Android and iOS
- Organize dependencies in Projects by importing one or more `pubspec.yaml` files or entering project details manually
- Check package releases, maintenance signals, and Flutter and Dart SDK versions from a project
- Transfer favorites and projects between devices under **Settings → Data & Backup**
- Light and dark themes with a Dark mode switch in Settings (follows system preferences until you choose)
    
### Desktop behavior

PeekPub checks for due updates while running, including when minimized or behind another window. Checks stop when you quit and catch up when you reopen the app. No desktop startup service or scheduled task is required. Android and iOS continue to use OS-managed background checks.

Select a notification to open Favorites or Projects. If you are editing a project, finish the edit first to avoid losing changes. Notification visibility and click actions depend on the desktop notification service and OS settings. Linux notification clicks require a running app. On macOS, grant permission when enabling an alert. On Windows, check system notification settings if banners are hidden.

Use Tab and Enter to navigate, and Escape to leave a detail view. Under **Data & Backup**, choose a destination to save logs. On Windows and macOS you can then select **Share logs**. Linux users can attach the saved file manually. If sharing the app link is unavailable, choose **Copy link**.

### Creating a project

In **Add Project**, choose **Normal** for one package or **Monorepo** for related packages. Use **Manual** to enter details or **Pubspec** to select manifests. Monorepos accept one or more files, including numbered copies such as `pubspec (1).yaml`. Each package needs a unique YAML `name`. Review the sections and tap **Save**.

Use **Choose icon** in the project editor to select a PNG, JPEG, WebP or GIF. PeekPub saves a small, static thumbnail with the project. Remove it to restore the default folder icon.

Re-importing selected monorepo packages updates matching names and adds new ones. Other members stay in the project until you remove them in the editor. SDK dependencies are kept for SDK tracking and hidden from the package list.

### 🧩 Future Plans
- In-app chatbot support for suggestions and help

### 📎 Releases
Download the app from <a href = "https://github.com/aswin-asokan/peekpub/releases/tag/v1.0.0"> latest release </a>.

### Build from source

Install Flutter stable 3.50.2 or later. For Android builds, install JDK 17 and the Android SDK components reported by `flutter doctor`.

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

The platform projects target Android API 24 or later, iOS 15 or later, and macOS 12 or later.

### Desktop builds

Run `flutter doctor -v` on the target host, then use the corresponding command.

| Target | Toolchain | Command |
| --- | --- | --- |
| Linux | Flutter Linux toolchain with GTK 3, Clang, CMake, Ninja and pkg-config | `flutter build linux --release` |
| macOS | Xcode and Flutter macOS tooling | `flutter build macos --release` |
| Windows | Visual Studio with Desktop development with C++ and the Windows SDK | `flutter build windows --release` |

Keep the entire release bundle together. On Linux, run `package_tracker` from the bundle in a graphical session with a notification daemon and an XDG file chooser portal. Optional desktop integration assumes the bundle is installed at `/opt/peekpub`. Install its `share/applications`, `share/dbus-1/services` and `share/pixmaps` entries in the corresponding XDG data directories. For a custom install location, adjust both `Exec` entries. D-Bus activation opens the app on request and does not schedule checks.

When hosting the web build, serve `sqlite3.wasm` as `application/wasm` alongside `drift_worker.js`. When upgrading Drift, replace both web assets with the files from the matching Drift release. [Drift web setup](https://drift.simonbinder.eu/platforms/web/)

### 📷 Screenshots


|<img src="https://github.com/user-attachments/assets/7fc67c64-1872-42ea-8e41-93f6aa211c67" height=500/>|<img src="https://github.com/user-attachments/assets/6326fd24-dd91-48e0-be10-d945c479f97a" height=500/>|
|----------|------------|
|<img src="https://github.com/user-attachments/assets/67ae92ac-3d78-46ec-8021-b3da6acdf895" height=500/>|<img src="https://github.com/user-attachments/assets/226b266f-f755-4747-964b-c5b7c8ccd3e2" height=500/>|

### 🙌 Credits
#### 🎨 Icons Attributions
These icons were used to showcase the platforms supported by a package.
- <a href="https://commons.wikimedia.org/wiki/File:Octicons-mark-github.svg">GitHub Inc.</a>, <a href="http://opensource.org/licenses/mit-license.php">MIT</a>, via Wikimedia Commons
- <a href="https://commons.wikimedia.org/wiki/File:Ubuntu-logo-no-wordmark-solid-o-2022.svg">Canonical Ltd.</a>, <a href="http://www.gnu.org/licenses/gpl-3.0.html">GPLv3</a>, via Wikimedia Commons
- <a href="https://commons.wikimedia.org/wiki/File:Windows_logo_2012-Black.svg">Microsoft</a>, Public domain, via Wikimedia Commons
- <a href="https://commons.wikimedia.org/wiki/File:MacOS_logo.svg">Original:  Apple Inc.</a>, Public domain, via Wikimedia Commons
- <a href="https://commons.wikimedia.org/wiki/File:Cib-google-chrome_(CoreUI_Icons_v1.0.0).svg">CoreUI</a>, <a href="https://creativecommons.org/licenses/by/4.0">CC BY 4.0</a>, via Wikimedia Commons
- <a href="https://commons.wikimedia.org/wiki/File:Apple_logo_black.svg">Original:  Rob Janoff</a>, Public domain, via Wikimedia Commons
- <a href="https://commons.wikimedia.org/wiki/File:Android_Emoji_1f61c.svg">Google</a>, <a href="http://www.apache.org/licenses/LICENSE-2.0">Apache License 2.0</a>, via Wikimedia Commons

#### Icons

📱 Mockup Template
- Business app template from <a href="https://studio.app-mockup.com/">AppMockUp</a>
