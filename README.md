<p align="center"><img src="docs/icon.png" width="128" alt="Shir o Khorshid icon"></p>
<h1 align="center">Shir o Khorshid for Mac</h1>
<p align="center"><img src="docs/off.png" width="250" alt="Shir o Khorshid: the window before connecting"> <img src="docs/on.png" width="250" alt="Shir o Khorshid: connected"> <img src="docs/share.png" width="250" alt="Shir o Khorshid: sharing with iPhones"></p>

Press one button and your whole Mac goes through a free Psiphon server. This is an **unofficial** Mac version of [Shir o Khorshid](https://github.com/shirokhorshid/shirokhorshid-android), the Android app, with its lion and sun and its layout.

It is free and open source, and it has no ads, accounts or analytics.

## What it does

- **Connects in one press.** It finds a working server by itself. You need no account and no server of your own.
- **Lets you choose the country**, or takes the fastest.
- **Covers the whole Mac.** Every app goes through the connection, including games and Terminal. If the connection drops, traffic waits instead of leaking out.
- **Shares with iPhones.** Other phones can use the connection, including the iPhone that gives this Mac its hotspot. Scan a code, or type in a proxy address.
- **Cleans up after itself.** Your network settings are put back when you disconnect or quit, and after a crash.

## Install

You need a Mac with Apple silicon (M1 or later) and macOS 13 or later.

1. Download the `.dmg` file from the [latest release](https://github.com/pariagh84/shir-o-khorshid-mac/releases/latest).
2. Open it and drag **Shir o Khorshid** into **Applications**.
3. Open the app. macOS will block it the first time, because it is not notarized by Apple.
4. Go to **System Settings > Privacy & Security**, scroll down, and click **Open Anyway**. You only do this once.

## Before you rely on it

- **macOS asks for your password.** Covering every app needs administrator rights, so macOS asks once each time you open the app. To do without it, turn off **Whole Mac**. Then only browsers and other apps that follow the Mac's proxy settings are covered.
- **The server sees where you go.** Whoever runs it can see which sites you visit, though not what you do on sites that use HTTPS.
- **Video calls may not work.** Psiphon carries web traffic, apps and downloads, but not every kind of connection that calls and games use.
- **Sharing is tested between programs on a Mac, not yet with real iPhones.** If a phone does not connect, please open an issue.

## Build from source

You need [Go](https://go.dev/dl/) and the Xcode command line tools.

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
| `apps/ShirOKhorshid` | This app's window, in SwiftUI |
| `apps/Kit` | The parts of the window that the apps share |
| `packaging` | Draws the icon and makes the installer |

More Mac apps: [MahsaNG](https://github.com/pariagh84/mahsang-desktop-mac) finds free servers, and [NPVT Opener](https://github.com/pariagh84/npvt-opener) opens `.npvt` files.

## License and credits

[GPL-3.0](LICENSE). This app builds on the work of others, listed in [NOTICES](packaging/licenses/NOTICES.txt).
