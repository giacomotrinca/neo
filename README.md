# NEO

A status bar and control center for Hyprland, built with Quickshell.

![NEO running on an empty Hyprland workspace](docs/screenshots/preview.webp)

NEO is the shell I run on my MSI laptop: a top bar with workspaces, clock, tray, media and system status, plus a control center, Wi-Fi and Bluetooth panels, a calendar and a power menu. It is written in QML and reads its colors from one TOML file that also feeds Hyprland, Ghostty, fish and KDE.

## What it does

The bar is three flat pills: workspaces on the left, the clock in the middle, status on the right. Media controls answer to click and scroll, the Wi-Fi icon shows the current SSID, and the battery turns red below 20%.

The control center has four tabs.

- Controls: quick apps from `quickapps.json`, switches for Wi-Fi, Bluetooth, DND and Caffeine, battery health, keyboard layout, brightness and volume sliders, power actions.
- Media: track info, seek bar, playback buttons and a cava visualizer that stays hidden while the system is silent.
- System: kernel, CPU, RAM and network, live CPU, iGPU and NVIDIA meters, MSI performance and fan modes.
- Notifications: dunst history with a clear action.

Wi-Fi (including the password prompt), Bluetooth, calendar and power panels open from the bar. Volume, brightness and media respond to the scroll wheel. Each panel sizes itself to its content.

## Screenshots

![Top bar](docs/screenshots/bar.png)

<p>
  <img src="docs/screenshots/dashboard-controls.png" width="330" alt="Controls tab">
  <img src="docs/screenshots/dashboard-system.png" width="330" alt="System tab">
</p>
<p>
  <img src="docs/screenshots/wifi.png" width="330" alt="Wi-Fi panel">
  <img src="docs/screenshots/bluetooth.png" width="330" alt="Bluetooth panel">
</p>
<p>
  <img src="docs/screenshots/calendar.png" width="330" alt="Calendar panel">
  <img src="docs/screenshots/power.png" width="330" alt="Power menu">
</p>

## Theme

`config/theme/palette.toml` is the only place where colors are defined. `generate.py` writes `Theme.qml` for Quickshell, `colors.lua` for Hyprland, the Ghostty palette, the fish theme and a KDE color scheme. Change the palette, run the generator, reload Hyprland.

The shell keeps the chrome quiet: a graphite ramp, a single red accent for active states and alerts, Inter for text, JetBrains Mono for figures. The generated files are not tracked.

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

You need Hyprland and these tools on `PATH`: `quickshell`, `jq`, `brightnessctl`, `wpctl` (WirePlumber), `cava`, `dunst`, UPower, NetworkManager and BlueZ. The fonts are Inter and JetBrainsMono Nerd Font. Optional parts: OpenRGB for the RGB profiles, hyprpaper for the wallpaper, hypridle, hyprlauncher and wlogout.

```bash
git clone https://github.com/giacomotrinca/neo.git
cd neo
./install.sh
```

`install.sh` symlinks the tracked files into `~/.config`, keeps the real directories in place and backs up anything it replaces under `~/.config-backup-<timestamp>/`. `--copy` copies instead of linking, `--dry-run` prints the plan, and `--no-generate` skips the theme step. Then start the session:

```bash
hyprctl reload
~/.config/quickshell/launch.sh
```

The Hyprland modules use the 0.5x Lua configuration API.

## Configuration

Most things live in two files:

- `config/theme/palette.toml` for the palette.
- `config/quickshell/quickapps.json` for the six launcher tiles, as `[icon, label, command]`.

The weather card needs an OpenWeather key in `~/.config/quickshell/scripts/.owm_key` and a city in `.owm_city`. Both files are ignored by git. Without them the card shows a placeholder.

`hyprpaper.conf.in` and `hyprlock.conf.in` use `@HOME@` for the wallpaper path; `install.sh` fills in your home directory when it writes them.

The hardware row calls the MSI EC scripts in `config/quickshell/scripts/`. On other laptops those values show as `unknown`, `off` or `0`, and the layout still works.

## Notes

Some keybinds in `config/hypr/binds.lua` point to tools that are not in this repo: `wlogout` and `ising-wallpaper.py`. Remove the binds or install the tools.

The screenshots come from `docs/capture.sh`. It switches to an empty workspace, starts the shell with `NEO_LANG=en NEO_PREVIEW=1`, opens each panel through IPC and crops the result. `NEO_PREVIEW` swaps the hostname and Wi-Fi names for neutral values, and the script restores the workspace and the shell when it exits.

## License

MIT. Inter and JetBrains Mono are distributed under the SIL Open Font License; the icon glyphs come from Nerd Fonts.
