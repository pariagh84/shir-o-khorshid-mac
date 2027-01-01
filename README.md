<p align="center"><img src="docs/icon.png" width="128" alt="Shir o Khorshid icon"></p>
<h1 align="center">Shir o Khorshid</h1>
<p align="center">Free VPN in one press. For Windows, Mac, Linux and Android.</p>
<p align="center"><img src="docs/off.png" width="250" alt="Shir o Khorshid: before connecting"> <img src="docs/on.png" width="250" alt="Shir o Khorshid: connected"> <img src="docs/share.png" width="250" alt="Shir o Khorshid: sharing with phones"></p>

Press one button and your whole device goes through a free Psiphon server. This is an **unofficial** version of [Shir o Khorshid](https://github.com/shirokhorshid/shirokhorshid-android), the Android app, with its lion and sun and its layout, for Mac, Windows, Linux and Android.

It is free and open source, and it has no ads, accounts or analytics.

## What it does

- **Connects in one press.** It finds a working server by itself. You need no account and no server of your own.
- **Lets you choose the country**, or takes the fastest.
- **Gets through when Psiphon is blocked.** In **More options** you can choose how to connect, or give your own CDN edge addresses and site name. The app tests which ones answer.
- **Covers the whole device.** Every app goes through the connection, not only the browser. If the connection drops, traffic waits instead of leaking out.
- **Tests the connection.** See the ping, the download speed, and whether YouTube, Instagram and Telegram open.
- **Shares with phones.** Other phones can use the connection, including the iPhone that gives your computer its hotspot. Scan a code, or type in a proxy address.
- **Cleans up after itself.** Your network settings are put back when you disconnect or quit, and after a crash.

## Install

| System | Download | Then |
|---|---|---|
| **Windows** 10 or later | [`shir-o-khorshid-1.2-windows-amd64-setup.exe`](https://github.com/pariagh84/shir-o-khorshid-mac/releases/download/v1.2/shir-o-khorshid-1.2-windows-amd64-setup.exe) | Open it. If SmartScreen appears, choose **More info > Run anyway** |
| Windows on ARM | [`shir-o-khorshid-1.2-windows-arm64-setup.exe`](https://github.com/pariagh84/shir-o-khorshid-mac/releases/download/v1.2/shir-o-khorshid-1.2-windows-arm64-setup.exe) | The same |
| **Mac** with Apple silicon, macOS 13 or later | [`Shir-o-Khorshid-1.2-arm64.dmg`](https://github.com/pariagh84/shir-o-khorshid-mac/releases/download/v1.2/Shir-o-Khorshid-1.2-arm64.dmg) | Drag **Shir o Khorshid** into **Applications** and open it. Then allow it in **System Settings > Privacy & Security > Open Anyway** |
| **Linux** (Ubuntu 22.04, Debian 12 or later) | [`shir-o-khorshid_1.2_amd64.deb`](https://github.com/pariagh84/shir-o-khorshid-mac/releases/download/v1.2/shir-o-khorshid_1.2_amd64.deb) or [`shir-o-khorshid_1.2_arm64.deb`](https://github.com/pariagh84/shir-o-khorshid-mac/releases/download/v1.2/shir-o-khorshid_1.2_arm64.deb) | `sudo apt install ./shir-o-khorshid_1.2_amd64.deb` |
| **Android** 8 or later | [`shir-o-khorshid-1.2-android-arm64.apk`](https://github.com/pariagh84/shir-o-khorshid-mac/releases/download/v1.2/shir-o-khorshid-1.2-android-arm64.apk) | Open it and allow your browser to install apps. For old phones with a 32-bit processor there is [`shir-o-khorshid-1.2-android-arm.apk`](https://github.com/pariagh84/shir-o-khorshid-mac/releases/download/v1.2/shir-o-khorshid-1.2-android-arm.apk) |

The warnings appear because the apps are not registered with Microsoft or Apple, which costs money every year. You only see them once. A portable `.zip` for Windows, a `.tar.gz` for other Linux systems and the SHA-256 sums are on the [release page](https://github.com/pariagh84/shir-o-khorshid-mac/releases/latest).

<p align="center"><img src="docs/windows.png" height="420" alt="Shir o Khorshid on Windows"> <img src="docs/android.png" height="420" alt="Shir o Khorshid on Android"></p>

## Before you rely on it

- **Your computer asks for permission.** Covering every app needs administrator rights, so Windows, macOS or Linux asks when you connect.
- **The server sees where you go.** Whoever runs it can see which sites you visit, though not what you do on sites that use HTTPS.
- **Video calls may not work.** Psiphon carries web traffic, apps and downloads, but not every kind of connection that calls and games use.
- **What has been tested.** The Windows (x64), Linux and Android versions were tested on GitHub's machines and in an emulator, and the Mac version on a real Mac. Sharing with real phones, Android on a real phone, and Windows on ARM have not been tested yet. If something does not work, please open an issue.

## Build from source

Every push builds the Windows, Linux and Android versions on GitHub, in [`build.yml`](.github/workflows/build.yml). For the Mac version you need [Go](https://go.dev/dl/) and the Xcode command line tools.

```bash
git clone https://github.com/pariagh84/shir-o-khorshid-mac.git
cd shir-o-khorshid-mac
bash packaging/cores.sh cores
CORES="$PWD/cores" bash packaging/build.sh ShirOKhorshid
```

The installer is then in `build/`. Run the tests with `cd engine && go test ./...`.

| Folder | What it does |
|---|---|
| `engine` | The networking, in Go. Several apps share it, so it can do more than this app uses |
| `apps/ShirOKhorshid`, `apps/Kit` | The Mac app, in Swift |
| `ui` | The window on other systems |
| `shell`, `android` | The Windows, Linux and Android apps around it |
| `packaging`, `ci` | Draw the icons, make the installers, and test them |

More apps: [Kabootar](https://github.com/pariagh84/kabootar) finds Telegram proxies and covers the whole device, [MahsaNG](https://github.com/pariagh84/mahsang-desktop-mac) finds free servers, and [NPVT Opener](https://github.com/pariagh84/npvt-opener) opens `.npvt` files.

## License and credits

[GPL-3.0](LICENSE). This app builds on the work of others, listed in [NOTICES](packaging/licenses/NOTICES.txt).
