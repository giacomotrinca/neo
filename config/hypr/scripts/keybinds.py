#!/usr/bin/env python3
"""Hyprland Keybindings Viewer — parse hyprland.lua and show binds in sections."""

import re
import os
import sys
import termios
import tty
import select
from pathlib import Path

CONFIG_DIR = Path.home() / ".config" / "hypr"
FILES = ["hyprland.lua", "openrgb.lua"]


def load_lines():
    result = []
    for f in FILES:
        p = CONFIG_DIR / f
        if p.exists():
            result.append((f, p.read_text().splitlines()))
    return result


def extract_vars(lines):
    vars_ = {}
    for _, file_lines in lines:
        for line in file_lines:
            m = re.match(
                r"^\s*local\s+(\w+)\s*=\s*(\"[^\"]*\"|'[^']*')\s*(?:--\s*.*)?$",
                line,
            )
            if not m:
                m = re.match(
                    r"^\s*local\s+(\w+)\s*=\s*(\"[^\"]*\"|'[^']*')", line
                )
            if m:
                vars_[m.group(1)] = m.group(2)[1:-1]
    return vars_


def resolve_expr(expr, vars_):
    expr = expr.strip()
    if not expr:
        return ""
    if (expr.startswith('"') and expr.endswith('"')) or \
       (expr.startswith("'") and expr.endswith("'")):
        return expr[1:-1]
    if expr in vars_:
        return vars_[expr]
    if ".." in expr:
        parts = re.split(r"\s*\.\.\s*", expr)
        result = ""
        for p in parts:
            p = p.strip()
            if not p:
                continue
            if (p.startswith('"') and p.endswith('"')) or \
               (p.startswith("'") and p.endswith("'")):
                result += p[1:-1]
            elif p in vars_:
                result += vars_[p]
            else:
                result += p
        return result
    return expr


def extract_hl_bind(line):
    line = re.sub(r"^\s*\w+\s*=\s*", "", line).strip()
    if not line.startswith("hl.bind("):
        return None, None

    depth = 0
    start_paren = None
    for i, ch in enumerate(line):
        if ch == "(":
            if depth == 0:
                start_paren = i
            depth += 1
        elif ch == ")":
            depth -= 1
            if depth == 0 and start_paren is not None:
                inner = line[start_paren + 1 : i]
                break
    else:
        return None, None

    args = []
    depth = 0
    in_str = False
    str_char = None
    current = ""
    for ch in inner:
        if in_str:
            current += ch
            if ch == str_char:
                count = 0
                for j in range(len(current) - 2, -1, -1):
                    if current[j] == "\\":
                        count += 1
                    else:
                        break
                if count % 2 == 0:
                    in_str = False
        elif ch in '"\'':
            in_str = True
            str_char = ch
            current += ch
        elif ch == "(":
            depth += 1
            current += ch
        elif ch == ")":
            depth -= 1
            current += ch
        elif ch == "," and depth == 0:
            args.append(current.strip())
            current = ""
        else:
            current += ch
    if current.strip():
        args.append(current.strip())

    if len(args) < 2:
        return None, None
    return args[0], args[1]


def parse_dispatcher(disp_expr, vars_=None):
    d = disp_expr.strip()

    if d.startswith("hl.dsp.exec_cmd("):
        inner = d[len("hl.dsp.exec_cmd(") :]
        depth = 1
        cmd = ""
        for ch in inner:
            if ch == "(":
                depth += 1
                cmd += ch
            elif ch == ")":
                depth -= 1
                if depth == 0:
                    break
                cmd += ch
            else:
                cmd += ch
        cmd = cmd.strip()
        if (cmd.startswith('"') and cmd.endswith('"')) or \
           (cmd.startswith("'") and cmd.endswith("'")):
            cmd = cmd[1:-1]
        elif vars_ and cmd in vars_:
            cmd = vars_[cmd]
        return ("exec", shorten_cmd(cmd))

    if d.startswith("hl.dsp.window."):
        rest = d[len("hl.dsp.window.") :]
        m = re.match(r"(\w+)\s*\(", rest)
        if m:
            func = m.group(1)
            actions = {
                "close": ("window", "Close window"),
                "float": ("window", "Toggle floating"),
                "move": ("window", "Move to workspace"),
                "pseudo": ("window", "Toggle pseudo-tiling"),
                "drag": ("window", "Drag with mouse"),
                "resize": ("window", "Resize with mouse"),
            }
            return actions.get(func, ("window", f"Window: {func}"))
        return ("window", "Window action")

    if d.startswith("hl.dsp.focus("):
        inner = d[len("hl.dsp.focus(") :]
        if "direction" in inner:
            m = re.search(r'direction\s*=\s*"(\w+)"', inner)
            if m:
                labels = {
                    "left": "Left",
                    "right": "Right",
                    "up": "Up",
                    "down": "Down",
                }
                return ("focus", f"Focus {labels.get(m.group(1), m.group(1))}")
        if "workspace" in inner:
            m = re.search(r'workspace\s*=\s*"?([^"}\s]+)"?', inner)
            if m:
                ws = m.group(1)
                if ws == "e+1":
                    return ("focus", "Next workspace")
                elif ws == "e-1":
                    return ("focus", "Previous workspace")
                else:
                    return ("focus", f"Go to workspace {ws}")
        return ("focus", "Navigate")

    if d.startswith("hl.dsp.workspace."):
        return ("workspace", "Toggle special workspace")

    if d.startswith("hl.dsp.layout("):
        return ("layout", "Toggle layout split")

    if d.startswith("hl.dsp.exit("):
        return ("exit", "Exit Hyprland")

    return ("other", d[:40])


def shorten_cmd(cmd):
    if "wpctl set-volume" in cmd:
        if "5%+" in cmd:
            return "Volume +5%"
        if "5%-" in cmd:
            return "Volume -5%"
    if "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle" in cmd:
        return "Mute audio"
    if "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle" in cmd:
        return "Mute microphone"
    if "brightnessctl" in cmd:
        if "5%+" in cmd:
            return "Brightness +5%"
        if "5%-" in cmd:
            return "Brightness -5%"
    if "playerctl next" in cmd:
        return "Next track"
    if "playerctl previous" in cmd:
        return "Previous track"
    if "playerctl play-pause" in cmd:
        return "Play/Pause"
    if "screenshot.sh --output" in cmd:
        return "Screenshot: full"
    if "screenshot.sh --area" in cmd:
        return "Screenshot: area"
    if "screenshot.sh --window" in cmd:
        return "Screenshot: window"
    if "wf-recorder" in cmd and "pkill" not in cmd:
        return "Screen record"
    if "pkill -SIGINT wf-recorder" in cmd:
        return "Stop recording"
    if "openrgb --profile" in cmd:
        profile = cmd.split("--profile ")[1].strip()
        return f"RGB: {profile}"
    if "hyprshutdown" in cmd or "loginctl terminate" in cmd:
        return "Shutdown Hyprland"
    if "omarchy-launch-screensaver" in cmd:
        return "Screensaver"
    if "ising-wallpaper.py" in cmd:
        return "Regenerate Ising wallpaper"
    if "wofi --show drun" in cmd:
        return "Launch apps"

    parts = cmd.split()
    if parts:
        base = os.path.basename(parts[0])
        return base if len(parts) <= 1 else f"{base} {parts[1]}"
    return cmd


def expand_for_loop(lines):
    expanded = []
    i = 0
    while i < len(lines):
        ml = re.match(r"^\s*for\s+(\w+)\s*=\s*(\d+)\s*,\s*(\d+)\s*do\s*$", lines[i])
        if ml:
            var = ml.group(1)
            start, end = int(ml.group(2)), int(ml.group(3))
            body = []
            i += 1
            while i < len(lines) and not re.match(r"^\s*end\s*$", lines[i]):
                body.append(lines[i])
                i += 1
            for val in range(start, end + 1):
                iter_vars = {var: str(val)}
                for bl in body:
                    new_line = bl
                    lm = re.match(r"^\s*local\s+(\w+)\s*=\s*(.+)$", new_line)
                    if lm:
                        lvar, lexpr = lm.group(1), lm.group(2)
                        for vn, vv in iter_vars.items():
                            lexpr = re.sub(r"\b" + re.escape(vn) + r"\b", vv, lexpr)
                        lexpr = lexpr.split("--")[0].strip()
                        try:
                            result = eval(lexpr, {"__builtins__": {}}, {})
                            iter_vars[lvar] = str(int(result))
                        except Exception:
                            iter_vars[lvar] = lexpr
                        continue
                    for vn, vv in iter_vars.items():
                        new_line = re.sub(r"\b" + re.escape(vn) + r"\b", vv, new_line)
                    new_line = new_line.split("--")[0].rstrip()
                    if new_line.strip():
                        expanded.append(new_line)
        else:
            expanded.append(lines[i])
        i += 1
    return expanded


def format_binds(binds):
    cat_order = [
        ("exec", "Applications", "green"),
        ("window", "Windows", "cyan"),
        ("focus", "Navigation", "yellow"),
        ("workspace", "Workspaces", "magenta"),
        ("layout", "Layout", "blue"),
        ("exit", "Session", "red"),
        ("other", "Other", "white"),
    ]
    cats = {}
    for k, t, d in binds:
        cats.setdefault(t, []).append((k, d))

    lines = []
    for key, label, color in cat_order:
        items = cats.get(key, [])
        if not items:
            continue
        lines.append("")
        lines.append(f"\033[1;{color_code(color)}m{'─'*4} {label} {'─'*4}\033[0m")
        for k, d in sorted(items, key=lambda x: x[0]):
            lines.append(f"  \033[36m{k}\033[0m    \033[37m{d}\033[0m")
    return "\n".join(lines)


def color_code(name):
    return {"green": "32", "cyan": "36", "yellow": "33",
            "magenta": "35", "blue": "34", "red": "31",
            "white": "37"}.get(name, "37")


def main():
    source_files = load_lines()
    all_vars = extract_vars(source_files)

    all_lines = []
    for _, file_lines in source_files:
        all_lines.extend(expand_for_loop(file_lines))

    binds = []
    for line in all_lines:
        key_expr, disp_expr = extract_hl_bind(line)
        if key_expr and disp_expr:
            key = resolve_expr(key_expr, all_vars)
            if key:
                key = " ".join(key.split())
                kind, desc = parse_dispatcher(disp_expr, all_vars)
                binds.append((key, kind, desc))

    from rich.console import Console
    from rich.table import Table
    from rich.panel import Panel
    from rich.style import Style
    from rich import box

    console = Console()

    cats = {}
    for k, t, d in binds:
        cats.setdefault(t, []).append((k, d))

    sections = [
        ("exec", "Applications", "green"),
        ("window", "Windows", "cyan"),
        ("focus", "Navigation", "yellow"),
        ("workspace", "Workspaces", "magenta"),
        ("layout", "Layout", "blue"),
        ("exit", "Session", "red"),
        ("other", "Other", "white"),
    ]

    pages = [(s, cats.get(s[0], []), s[1], s[2])
             for s in sections if cats.get(s[0])]
    if not pages:
        console.print("[red]No keybindings found[/]")
        return

    current = 0

    def render_page(page_idx):
        _, items, slabel, scolor = pages[page_idx]
        table = Table(
            title=None,
            box=box.HEAVY_EDGE,
            border_style="bright_black",
            padding=(0, 1),
            show_header=False,
        )
        table.add_column("Key", style="bold cyan", no_wrap=True, width=40)
        table.add_column("Action", style="white", no_wrap=False, width=40)
        table.add_row(
            f"[bold {scolor}]── {slabel} ──[/]", "",
            style=Style(bold=True, color=scolor),
        )
        for key, desc in sorted(items, key=lambda x: x[0]):
            table.add_row(f"  {key}", desc)

        page_str = f"[{page_idx + 1}/{len(pages)}]"
        return Panel(
            table,
            title=f"[bold]Hyprland Keybindings — {page_str} {slabel}[/]",
            border_style="bright_blue",
            padding=(1, 2),
        )

    try:
        fd = sys.stdin.fileno()
        old = termios.tcgetattr(fd)
        tty.setraw(fd)
        try:
            while True:
                console.clear()
                console.print()
                console.print(render_page(current))
                console.print("[dim]\u2190 \u2192 navigate  \u00b7  q/ESC quit[/]")

                if select.select([sys.stdin], [], [], None)[0]:
                    ch = sys.stdin.read(1)
                    if ch == "q":
                        break
                    elif ch == "\x1b":
                        if select.select([sys.stdin], [], [], 0.05)[0]:
                            seq = sys.stdin.read(2)
                            if seq == "[C":
                                current = (current + 1) % len(pages)
                            elif seq == "[D":
                                current = (current - 1) % len(pages)
                        else:
                            break
        finally:
            termios.tcsetattr(fd, termios.TCSADRAIN, old)
    except (termios.error, OSError):
        console.print()
        console.print(render_page(current))
        console.print("[dim]Press q to quit[/]")
        try:
            while True:
                ch = sys.stdin.read(1)
                if ch == "q":
                    break
        except (OSError, EOFError):
            pass


if __name__ == "__main__":
    main()
