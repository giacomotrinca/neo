<p align="center">
  <img src="./assets/readme/hero.svg" width="100%" alt="NEO, a status bar and control center for Hyprland">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/stack-Quickshell%20%C2%B7%20Hyprland-1B1B1E?style=flat-square&amp;labelColor=0C0C0D" alt="Quickshell and Hyprland">
  <img src="https://img.shields.io/badge/language-QML-1B1B1E?style=flat-square&amp;labelColor=0C0C0D" alt="Written in QML">
  <img src="https://img.shields.io/badge/locale-English%20%7C%20Italiano-1B1B1E?style=flat-square&amp;labelColor=0C0C0D" alt="English and Italian">
  <img src="https://img.shields.io/badge/license-MIT-1B1B1E?style=flat-square&amp;labelColor=0C0C0D" alt="MIT license">
</p>

NEO is a Hyprland status bar and control center written in QML with Quickshell. It is the shell I run on my MSI laptop: a slim bar, a tabbed control center, and separate panels for Wi-Fi, Bluetooth, calendar and power. Colors come from one TOML file that also themes the rest of the desktop.

## What it does

The bar is three capsules: workspaces on the left, the clock in the middle, status on the right. The active workspace stretches into a red capsule and the ones holding windows are lit. Media controls answer to click and scroll, the Wi-Fi icon shows the current SSID, the bell counts unread notifications, and the battery turns red below 20%.

The control center has four tabs.

- Controls: tiles for Wi-Fi, Bluetooth, do not disturb and Caffeine, volume and brightness sliders, audio output picker, quick apps from `quickapps.json`, battery charge, power draw, health and power profile.
- Media: cover art, track info, seek bar, playback buttons and a cava visualizer that stays hidden while the system is silent.
- System: live CPU, RAM, iGPU and NVIDIA meters (click NVIDIA to start or pause its monitoring), fan, turbo and keyboard modes, kernel and network details.
- Notifications: dunst history with icons and age; dismiss one or clear them all.

Wi-Fi (including the password prompt), Bluetooth, calendar with the current weather, and power panels open from the bar. Volume, brightness and media respond to the scroll wheel. The volume, microphone and brightness keys show an on-screen indicator. Log out, restart and shut down ask for a second click. Each panel opens under its button, sizes itself to its content and closes with Esc or a click outside.

## Panels and menus

<p align="center">
  <img src="docs/screenshots/dashboard-controls.png" width="392" alt="Controls tab: switches, sliders, quick apps and battery">&nbsp;&nbsp;
  <img src="docs/screenshots/dashboard-system.png" width="392" alt="System tab: load meters, hardware modes and machine details">
</p>
<p align="center">
  <img src="docs/screenshots/wifi.png" width="360" alt="Wi-Fi panel">&nbsp;&nbsp;
  <img src="docs/screenshots/calendar.png" width="336" alt="Calendar panel with the current weather">
</p>
<p align="center">
  <img src="docs/screenshots/bluetooth.png" width="360" alt="Bluetooth panel">&nbsp;&nbsp;
  <img src="docs/screenshots/power.png" width="248" alt="Power menu">
</p>

## Shortcuts

| Input | Action |
| --- | --- |
| `Super` + `N` | Control center |
| `Super` + `Shift` + `N` | Bluetooth panel |
| `Super` + `K` | Viewer for all the keybinds |
| Right click on the bell | Do not disturb |
| Right click on the volume | `pavucontrol` |
| Right click on the track | Media tab |
| Scroll on the workspaces | Switch workspace |
| Right click on a tray icon | Its menu |
| Trash icon on a network or device, twice | Forget it |
| Arrows, `Enter` | Move in the Wi-Fi, Bluetooth and power panels |
| Arrows, `Tab`, `1`-`4` | Switch control center tab |
| Arrows, `Home` | Change month or year, back to today |

Every panel is also reachable over IPC, which is how you would bind your own keys:

```bash
quickshell ipc call cc toggle        # also toggleWifi, toggleBluetooth, toggleCal, togglePower
quickshell ipc call cc tab 2         # 0 controls, 1 media, 2 system, 3 notifications
quickshell ipc call cc close
```

## Theme

`config/theme/palette.toml` is the only place where colors are defined. `generate.py` writes `Theme.qml` for Quickshell, `colors.lua` for Hyprland, the Ghostty palette, the fish theme and a KDE color scheme. Change the palette, run the generator, reload Hyprland.

![How palette.toml reaches each surface](assets/readme/theme-pipeline.svg)

Chrome stays graphite, layered in tones instead of outlines, and the red accent only marks what is active or needs attention. Figures use tabular digits so they stay still when the value changes. The generated files are not tracked.

```bash
python3 ~/.config/theme/generate.py
hyprctl reload
```

`generate.py --out DIR` writes to another config root, which is handy when testing a clone before installing it.

## Language

The interface follows the system locale: Italian on `it_*`, English everywhere else. `NEO_LANG` overrides the choice.

```bash
NEO_LANG=en ~/.config/quickshell/launch.sh
```

Strings live in `config/quickshell/i18n/En.js` and `It.js`. `scripts/check-i18n.sh` fails when the two key sets differ. Dates and month names come from Qt's locale, not from the dictionaries.

## Install

You need Hyprland and these tools on `PATH`: `quickshell`, `jq`, `brightnessctl`, `wpctl` (WirePlumber), `cava`, `dunst`, `gdbus`, UPower, NetworkManager and BlueZ. The fonts are Inter and JetBrainsMono Nerd Font. Optional parts: OpenRGB for the RGB profiles, hyprpaper for the wallpaper, hypridle, hyprlock, hyprlauncher, `playerctl` for the media keys, `grim`, `slurp` and `wl-copy` for screenshots, `wf-recorder` for screen recording, and `pavucontrol`.

```bash
git clone https://github.com/giacomotrinca/neo.git
cd neo
./install.sh
```

`install.sh` symlinks the tracked files into `~/.config`, keeps the real directories in place and backs up anything it replaces under `~/.config-backup-<timestamp>/`. `--copy` copies instead of linking, `--only quickshell` limits it to one file or folder and can be repeated, `--dry-run` prints the plan, and `--no-generate` skips the theme step. Then start the session:

```bash
hyprctl reload
~/.config/quickshell/launch.sh
```

The Hyprland modules use the 0.5x Lua configuration API.

## Configuration

Most things live in three files:

- `config/theme/palette.toml` for the palette.
- `config/quickshell/quickapps.json` for the quick apps, as `[icon, label, command]`. Six fit in one row.
- `config/quickshell/Ui.qml` for the fonts, radii, spacing and animation timing shared by every panel.

The weather in the calendar panel needs an OpenWeather key in `~/.config/quickshell/scripts/.owm_key` and a city in `.owm_city`. Both files are ignored by git. Without them the weather stays hidden.

`hyprpaper.conf.in` and `hyprlock.conf.in` use `@HOME@` for the wallpaper path; `install.sh` fills in your home directory when it writes them.

The mode list in the System tab calls the scripts in `config/quickshell/scripts/`. The MSI mode and fan rows only appear when the `msi-ec` driver is loaded; on other laptops the remaining values may read `unknown` or `n/a`.

## Notes

Some keybinds in `config/hypr/binds.lua` point to tools that are not in this repo: `wlogout`, `ising-wallpaper.py` and the Omarchy screensaver, which `hypridle.conf` also uses. Remove those lines or install the tools.

Quickshell is tied to the Qt version it was built against. If its log warns about a mismatch after a system update, rebuild the package.

The screenshots come from `docs/capture.sh`. It starts the shell with `NEO_LANG=en NEO_PREVIEW=1`, opens each panel through IPC and crops the result. `NEO_PREVIEW` swaps the hostname and Wi-Fi names for neutral values, and the script restores the workspace and the shell when it exits.

## License

MIT. Inter and JetBrains Mono are distributed under the SIL Open Font License; the icon glyphs come from Nerd Fonts.
