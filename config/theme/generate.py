#!/usr/bin/env python3
"""NEO — generator of derived color files from palette.toml.

Single source of truth:  <script dir>/palette.toml
Emitted artifacts:      colors.lua/.scss  (theme dir)
                        colors.lua       (Hyprland `require`)
                        Theme.qml        (Quickshell singleton)
                        ghostty colors   (ANSI + bg/fg/cursor/selection)
                        fish theme       (syntax highlighting + prompt vars)
                        NEO.colors       (KDE color scheme: Dolphin & Qt/KDE)

Usage: python3 generate.py [--out DIR]
       --out defaults to ~/.config; eww/ghostty/fish outputs are skipped
       when those directories do not exist.
"""
from __future__ import annotations

import argparse
import tomllib
import textwrap
from pathlib import Path

HERE = Path(__file__).resolve().parent
PALETTE = HERE / "palette.toml"


def load() -> dict[str, str]:
    with PALETTE.open("rb") as f:
        data = tomllib.load(f)
    flat: dict[str, str] = {}
    for group in data.values():
        for key, value in group.items():
            flat[key] = value.strip()
    return flat


def rgba_hex(h: str, a: float) -> str:
    """rgba(rrggbbaa) — formato colore nativo di Hyprland."""
    return f"rgba({h.lstrip('#')}{round(a * 255):02x})"


def emit_lua(c: dict[str, str]) -> str:
    header = textwrap.dedent(
        """\
        -- ============================================================
        --  NEO — colori generati da palette.toml (NON editare).
        --  Rigenera con: python3 ~/.config/theme/generate.py
        -- ============================================================

        local M = {}

        M.hex = {
        """
    )
    body = "\n".join(f"    {k:<22} = \"{v}\"," for k, v in sorted(c.items()))
    body += "\n}"

    body += "\n\n-- RGBA trasparenze (formato nativo Hyprland rgba(rrggbbaa))\nM.rgba = {\n"
    body += f"    background   = \"{rgba_hex(c['background'], 0.55)}\",\n"
    body += f"    surface      = \"{rgba_hex(c['surface_container'], 0.72)}\",\n"
    body += f"    surface_hi   = \"{rgba_hex(c['surface_bright'], 0.85)}\",\n"
    body += f"    accent       = \"{rgba_hex(c['accent'], 1.0)}\",\n"
    body += f"    accent_soft  = \"{rgba_hex(c['accent'], 0.15)}\",\n"
    body += f"    cyan         = \"{rgba_hex(c['cyan'], 1.0)}\",\n"
    body += f"    on_surface   = \"{rgba_hex(c['on_surface'], 1.0)}\",\n"
    body += f"    muted        = \"{rgba_hex(c['on_surface_variant'], 1.0)}\",\n"
    body += f"    outline      = \"{rgba_hex(c['outline'], 0.66)}\",\n"
    body += f"    danger       = \"{rgba_hex(c['danger'], 1.0)}\",\n"
    body += f"    warning      = \"{rgba_hex(c['warning'], 1.0)}\",\n"
    body += f"    success      = \"{rgba_hex(c['success'], 1.0)}\",\n"
    body += f"    nvidia       = \"{rgba_hex(c['nvidia'], 1.0)}\",\n"
    body += "}\n"

    body += "\n-- Accent come gradiente (bordi animati Hyprland)\n"
    body += (
        "M.accent_gradient = {\n"
        f"    colors = {{ \"{rgba_hex(c['accent'], 0.933)}\", \"{rgba_hex(c['accent_hi'], 0.933)}\" }},\n"
        "    angle  = 45,\n"
        "}\n"
    )
    body += "\nreturn M\n"
    return header + body


def emit_scss(c: dict[str, str]) -> str:
    header = textwrap.dedent(
        """\
        // ============================================================
        //  NEO — colori generati da palette.toml (NON editare).
        //  Rigenera con: python3 ~/.config/theme/generate.py
        // ============================================================

        $background:        %s;
        $surface:           %s;
        $surface_dim:       %s;
        $surface_container: %s;
        $surface_bright:    %s;

        $fg:      %s;
        $muted:   %s;
        $on_accent: %s;

        $accent:     %s;
        $accent_dim: %s;
        $accent_hi:  %s;
        $cyan:       %s;

        $outline: %s;
        $danger:  %s;
        $warning: %s;
        $success: %s;
        $nvidia:  %s;
        """
        % (
            c["background"], c["surface"], c["surface_dim"],
            c["surface_container"], c["surface_bright"],
            c["on_surface"], c["on_surface_variant"], c["on_accent"],
            c["accent"], c["accent_dim"], c["accent_hi"], c["cyan"],
            c["outline"], c["danger"], c["warning"], c["success"], c["nvidia"],
        )
    )
    return header


def emit_qml(c: dict[str, str]) -> str:
    header = textwrap.dedent(
        """\
        // ============================================================
        //  NEO — colori generati da palette.toml (NON editare).
        //  Rigenera con: python3 ~/.config/theme/generate.py
        // ============================================================
        pragma Singleton

        import QtQuick
        import Quickshell

        Singleton {
        """
    )
    lines = []
    for k, v in sorted(c.items()):
        lines.append(f"    readonly property color {k}: \"{v}\"")
    body = "\n".join(lines)
    body += "\n}\n"
    return header + body


def emit_ghostty(c: dict[str, str]) -> str:
    """Ghostty: 16-color ANSI palette + sfondo/testo/cursore/selezione."""
    # Mappa la palette NEO sui 16 slot ANSI. NEO non ha un blu dedicato:
    # il cyano copre sia blue che cyan (estetica synth/neon).
    ansi = [
        c["surface_dim"],          # 0  black
        c["accent"],               # 1  red
        c["success"],              # 2  green
        c["warning"],              # 3  yellow
        c["cyan"],                 # 4  blue
        c["accent_hi"],            # 5  magenta
        c["cyan"],                 # 6  cyan
        c["on_surface"],           # 7  white
        c["on_surface_variant"],   # 8  bright black
        c["accent"],               # 9  bright red
        c["success"],              # 10 bright green
        c["warning"],              # 11 bright yellow
        c["cyan"],                 # 12 bright blue
        c["accent_hi"],            # 13 bright magenta
        c["cyan"],                 # 14 bright cyan
        c["on_surface"],           # 15 bright white
    ]

    header = (
        "# ============================================================\n"
        "#  NEO — palette \"rosso · cyano · magenta\" (ghostty)\n"
        "#  Colori: ~/.config/theme/palette.toml (NON editare).\n"
        "#  Rigenera con: python3 ~/.config/theme/generate.py\n"
        "# ============================================================\n"
    )
    body = "\n".join(f"palette = {i}={v}" for i, v in enumerate(ansi))
    body += "\n\n"
    body += (
        f"background = {c['background']}\n"
        f"foreground = {c['on_surface']}\n"
        f"cursor-color = {c['accent']}\n"
        f"cursor-text = {c['on_accent']}\n"
        f"selection-background = {c['surface_bright']}\n"
        f"selection-foreground = {c['on_surface']}\n"
    )
    return header + body


def emit_fish_theme(c: dict[str, str]) -> str:
    """Fish: variabili colore per il prompt + syntax highlighting."""

    def h(key: str) -> str:
        return c[key].lstrip("#")

    header = textwrap.dedent(
        """\
        # ============================================================
        #  NEO — tema fish: syntax highlighting + variabili prompt.
        #  Generato da palette.toml (NON editare).
        #  Rigenera con: python3 ~/.config/theme/generate.py
        # ============================================================
        """
    )

    lines: list[str] = []
    lines.append("# --- variabili colore (usate da fish_prompt.fish) ---")
    for key in sorted(c):
        lines.append(f"set -g __neo_{key} {h(key)}")

    lines.append("")
    lines.append("# --- syntax highlighting ---")
    hl = [
        ("fish_color_normal", h("on_surface")),
        ("fish_color_command", h("accent")),
        ("fish_color_param", h("on_surface")),
        ("fish_color_comment", h("on_surface_variant")),
        ("fish_color_quote", h("warning")),
        ("fish_color_redirection", f"{h('cyan')} --bold"),
        ("fish_color_operator", h("cyan")),
        ("fish_color_end", h("accent")),
        ("fish_color_error", h("accent_hi")),
        ("fish_color_escape", h("cyan")),
        ("fish_color_cwd", h("cyan")),
        ("fish_color_cwd_root", h("danger")),
        ("fish_color_user", h("success")),
        ("fish_color_host", h("on_surface")),
        ("fish_color_host_remote", h("warning")),
        ("fish_color_autosuggestion", h("on_surface_variant")),
        ("fish_color_cancel", "-r"),
        ("fish_color_valid_path", "--underline"),
        ("fish_color_selection", f"{h('on_surface')} --bold --background={h('surface_bright')}"),
        ("fish_color_search_match", f"{h('on_accent')} --background={h('cyan')}"),
        ("fish_color_history_current", "--bold"),
        ("fish_color_status", h("danger")),
        # pager
        ("fish_pager_color_completion", h("on_surface")),
        ("fish_pager_color_description", f"{h('warning')} -i"),
        ("fish_pager_color_prefix", f"{h('on_surface')} --bold --underline"),
        ("fish_pager_color_progress", f"{h('on_accent')} --background={h('cyan')}"),
        ("fish_pager_color_selected_background", "-r"),
    ]
    for var, val in hl:
        lines.append(f"set -g {var} {val}")

    return header + "\n".join(lines) + "\n"


def emit_kde_colorscheme(c: dict[str, str]) -> str:
    """KDE color scheme (.colors) — Dolphin e le app Qt/KDE.

    Formato INI di KConfig; i colori sono RGB decimali "R,G,B".
    """
    def rgb(key: str) -> str:
        h = c[key].lstrip("#")
        return f"{int(h[0:2], 16)},{int(h[2:4], 16)},{int(h[4:6], 16)}"

    def group(name: str, bg_normal: str, bg_alternate: str,
              fg_normal: str, fg_active: str, fg_inactive: str) -> str:
        return (
            f"[Colors:{name}]\n"
            f"BackgroundAlternate={bg_alternate}\n"
            f"BackgroundNormal={bg_normal}\n"
            f"DecorationFocus={rgb('accent')}\n"
            f"DecorationHover={rgb('accent')}\n"
            f"ForegroundActive={fg_active}\n"
            f"ForegroundInactive={fg_inactive}\n"
            f"ForegroundLink={rgb('cyan')}\n"
            f"ForegroundNegative={rgb('danger')}\n"
            f"ForegroundNeutral={rgb('warning')}\n"
            f"ForegroundNormal={fg_normal}\n"
            f"ForegroundPositive={rgb('success')}\n"
            f"ForegroundVisited={rgb('accent_hi')}\n"
        )

    on = rgb("on_surface")
    onv = rgb("on_surface_variant")
    onacc = rgb("on_accent")

    header = (
        "# ============================================================\n"
        "#  NEO — color scheme KDE (Dolphin e app Qt/KDE)\n"
        "#  Generato da palette.toml (NON editare).\n"
        "#  Rigenera con: python3 ~/.config/theme/generate.py\n"
        "# ============================================================\n\n"
    )

    effects = (
        "[ColorEffects:Disabled]\n"
        f"Color={onv}\n"
        "ColorAmount=0\n"
        "ColorEffect=0\n"
        "ContrastAmount=0.65\n"
        "ContrastEffect=1\n"
        "IntensityAmount=0.1\n"
        "IntensityEffect=2\n\n"
        "[ColorEffects:Inactive]\n"
        "ChangeSelectionColor=true\n"
        f"Color={onv}\n"
        "ColorAmount=0.025\n"
        "ColorEffect=2\n"
        "ContrastAmount=0.1\n"
        "ContrastEffect=2\n"
        "Enable=false\n"
        "IntensityAmount=0\n"
        "IntensityEffect=0\n\n"
    )

    groups = "\n".join([
        group("Button", rgb("surface_container"), rgb("surface_bright"), on, rgb("accent"), onv),
        group("Complementary", rgb("surface_dim"), rgb("surface"), on, rgb("accent"), onv),
        group("Header", rgb("surface_container"), rgb("surface_bright"), on, rgb("accent"), onv),
        group("Selection", rgb("accent"), rgb("accent_dim"), onacc, onacc, onacc),
        group("Tooltip", rgb("surface_bright"), rgb("surface_bright"), on, rgb("accent"), onv),
        group("View", rgb("background"), rgb("surface"), on, rgb("accent"), onv),
        group("Window", rgb("surface"), rgb("surface_container"), on, rgb("accent"), onv),
    ])

    tail = (
        "\n[General]\n"
        "ColorScheme=NEO\n"
        "Name=NEO\n"
        "shadeSortColumn=true\n\n"
        "[KDE]\n"
        "contrast=4\n"
    )

    return header + effects + groups + tail


def main() -> None:
    parser = argparse.ArgumentParser(description="Generate NEO theme files from palette.toml")
    parser.add_argument("--out", default=str(Path.home() / ".config"),
                        help="config root to write into (default: ~/.config)")
    args = parser.parse_args()
    root = Path(args.out).expanduser().resolve()

    colors = load()
    lua = emit_lua(colors)
    scss = emit_scss(colors)
    qml = emit_qml(colors)
    ghostty = emit_ghostty(colors)
    fish = emit_fish_theme(colors)
    kde = emit_kde_colorscheme(colors)

    theme_dir = root / "theme"
    theme_dir.mkdir(parents=True, exist_ok=True)
    (theme_dir / "colors.lua").write_text(lua)
    (theme_dir / "colors.scss").write_text(scss)
    print(f"✓ {theme_dir / 'colors.lua'}")
    print(f"✓ {theme_dir / 'colors.scss'}")

    hypr_dir = root / "hypr"
    hypr_dir.mkdir(parents=True, exist_ok=True)
    (hypr_dir / "colors.lua").write_text(lua)
    print(f"✓ {hypr_dir / 'colors.lua'}")

    qs_dir = root / "quickshell"
    qs_dir.mkdir(parents=True, exist_ok=True)
    (qs_dir / "Theme.qml").write_text(qml)
    print(f"✓ {qs_dir / 'Theme.qml'}")

    ghostty_dir = root / "ghostty"
    if ghostty_dir.is_dir():
        (ghostty_dir / "conf.d").mkdir(parents=True, exist_ok=True)
        (ghostty_dir / "conf.d" / "20-colors.conf").write_text(ghostty)
        print(f"✓ {ghostty_dir / 'conf.d' / '20-colors.conf'}")

    fish_dir = root / "fish"
    if fish_dir.is_dir():
        (fish_dir / "conf.d").mkdir(parents=True, exist_ok=True)
        (fish_dir / "conf.d" / "90-neo-theme.fish").write_text(fish)
        print(f"✓ {fish_dir / 'conf.d' / '90-neo-theme.fish'}")

    eww_dir = root / "eww"
    if eww_dir.is_dir():
        (eww_dir / "_colors.scss").write_text(scss)
        print(f"✓ {eww_dir / '_colors.scss'}")

    # KDE: solo quando si scrive nella config reale dell'utente
    if root == (Path.home() / ".config").resolve():
        kde_dir = Path.home() / ".local" / "share" / "color-schemes"
        kde_dir.mkdir(parents=True, exist_ok=True)
        (kde_dir / "NEO.colors").write_text(kde)
        print(f"✓ {kde_dir / 'NEO.colors'}")


if __name__ == "__main__":
    main()
