#!/usr/bin/env python3
"""
Dynamic running-apps dock module for Polybar.
- Displays only apps on the current workspace.
- Fixed-width bar, centered on screen; icons center via modules-center.
  (No geometry rewrites and no bar restarts: restarting the whole bar on
  every workspace switch was causing the visible switch delay.)
- Sits on bottom center, floating above apps with 1px border & rounded radius matching topbar.
- Uses authentic application brand and utility icons.
- Left-click focuses/raises window (or minimizes if already focused).
- Middle-click closes window.
"""

import sys
import os
import re
import time
import signal
import subprocess
import select
import ctypes
import configparser
from ctypes import c_int, c_long, c_ulong, c_void_p

# ==================== CONFIGURATION ====================

# Read live from colors.ini so the dock follows whatever palette is active
# (hand-tuned or pywal-generated), instead of a color baked in here.
_COLORS_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "colors.ini")
_DEFAULTS = {"primary": "#f0a35e", "disabled": "#888888", "background": "#121113"}


def _load_colors():
    parser = configparser.ConfigParser()
    try:
        parser.read(_COLORS_FILE)
        colors = dict(parser["colors"])
    except Exception:
        colors = {}
    return {key: colors.get(key, default) for key, default in _DEFAULTS.items()}


_colors = _load_colors()

COLOR_FG_ACTIVE = _colors["primary"]       # Primary accent
COLOR_FG_INACTIVE = _colors["disabled"]    # Muted inactive foreground
COLOR_LINE_ACTIVE = _colors["primary"]     # Underline color
COLOR_BG = _colors["background"]           # Island background (colors.ini background)

# Island end caps, drawn in the background colour at %{T2}. Same technique
# as modules/caps.ini on the topbar.
CAP_LEFT = f"%{{F{COLOR_BG}}}%{{T2}}\ue0b6%{{T-}}%{{F-}}"
CAP_RIGHT = f"%{{F{COLOR_BG}}}%{{T2}}\ue0b4%{{T-}}%{{F-}}"

# Set by scripts/fullscreen-watch while a fullscreen window is focused.
# The dock is hidden then, so it must not map itself back over the video.
FULLSCREEN_FLAG = f"/tmp/polybar-fullscreen-{os.getuid()}"

# Comprehensive true application icons (ordered by specificity)
APP_ICONS = [
    # Web Browsers
    ("brave", ""),
    ("google-chrome", ""),
    ("chromium", ""),
    ("firefox", ""),
    ("waterfox", ""),
    ("floorp", ""),
    ("librewolf", ""),
    ("epiphany", ""),
    # Terminals
    ("terminal", ""),
    ("kitty", ""),
    ("alacritty", ""),
    ("xterm", ""),
    ("urxvt", ""),
    ("foot", ""),
    ("ghostty", ""),
    ("terminator", ""),
    ("tilix", ""),
    # Code & Development
    ("code", ""),
    ("vscode", ""),
    ("vscodium", ""),
    ("cursor", ""),
    ("nvim", ""),
    ("gvim", ""),
    ("vim", ""),
    ("godot", ""),
    ("beekeeper", ""),
    ("mysql", ""),
    ("dbeaver", ""),
    # Text Editors
    ("mousepad", ""),
    ("xed", ""),
    ("gedit", ""),
    ("kate", ""),
    ("leafpad", ""),
    ("obsidian", ""),
    ("notes", ""),
    # File Management
    ("thunar", ""),
    ("nautilus", ""),
    ("caja", ""),
    ("nemo", ""),
    ("pcmanfm", ""),
    ("file-roller", ""),
    ("archive", ""),
    ("catfish", ""),
    ("appfinder", ""),
    # Messaging & Social
    ("whatsapp", ""),
    ("web.whatsapp.com", ""),
    ("telegram", ""),
    ("discord", ""),
    ("vesktop", ""),
    ("webcord", ""),
    ("slack", ""),
    ("zoom", ""),
    ("skype", ""),
    ("evolution", ""),
    ("thunderbird", ""),
    # Media & Graphics
    ("spotify", ""),
    ("celluloid", ""),
    ("mpv", ""),
    ("vlc", ""),
    ("rhythmbox", ""),
    ("gimp", ""),
    ("inkscape", ""),
    ("blender", ""),
    ("ristretto", ""),
    ("pix", ""),
    ("xviewer", ""),
    # Office & Documents
    ("libreoffice", ""),
    ("xreader", ""),
    ("evince", ""),
    # Tools, Settings & System
    ("steam", ""),
    ("itch", ""),
    ("qbittorrent", ""),
    ("transmission", ""),
    ("pavucontrol", "󰕾"),
    ("btop", ""),
    ("htop", ""),
    ("sticky", ""),
    ("simple-scan", ""),
    ("mugshot", ""),
    ("mintbackup", ""),
    ("backup", ""),
    ("appearance", ""),
    ("connection-editor", "󰖙"),
    ("network", "󰖙"),
    ("settings", ""),
]
FALLBACK_ICON = ""

# ========================================================

def load_x11():
    try:
        return ctypes.cdll.LoadLibrary("libX11.so.6")
    except Exception:
        return None


class XWindowAttributes(ctypes.Structure):
    """Enough of XWindowAttributes to read map_state."""

    _fields_ = [
        ("x", c_int), ("y", c_int),
        ("width", c_int), ("height", c_int),
        ("border_width", c_int),
        ("depth", c_int),
        ("visual", c_void_p),
        ("root", c_ulong),
        ("class_", c_int),
        ("bit_gravity", c_int),
        ("win_gravity", c_int),
        ("backing_store", c_int),
        ("backing_planes", c_ulong),
        ("backing_pixel", c_ulong),
        ("save_under", c_int),
        ("colormap", c_ulong),
        ("map_installed", c_int),
        ("map_state", c_int),
        ("all_event_masks", c_long),
        ("your_event_mask", c_long),
        ("do_not_propagate_mask", c_long),
        ("override_redirect", c_int),
        ("screen", c_void_p),
    ]


IS_VIEWABLE = 2


def is_viewable(x11, display, wid):
    """False for minimised windows, which stay in the window list with
    their old geometry and would otherwise count as sitting behind the
    dock."""
    if not (x11 and display):
        return True
    attrs = XWindowAttributes()
    try:
        if not x11.XGetWindowAttributes(display, c_ulong(wid), ctypes.byref(attrs)):
            return True
    except Exception:
        return True
    return attrs.map_state == IS_VIEWABLE


class WindowEventWatcher:
    """Wakes the dock when an app window is resized, moved, maximised,
    fullscreened or minimised.

    The xprop spy in main() only sees root-window changes (focus, window
    list, workspace). Maximising the focused window changes none of those,
    so without this the island kept its old transparent/solid state until
    some unrelated event came along.

    Uses its own Xlib handle and display connection, with proper argtypes,
    so nothing here touches the untyped calls made through load_x11().
    """

    STRUCTURE_NOTIFY_MASK = 1 << 17
    _ERROR_HANDLER = ctypes.CFUNCTYPE(c_int, c_void_p, c_void_p)

    def __init__(self):
        lib = ctypes.CDLL("libX11.so.6")
        lib.XOpenDisplay.restype = c_void_p
        lib.XOpenDisplay.argtypes = [ctypes.c_char_p]
        lib.XConnectionNumber.restype = c_int
        lib.XConnectionNumber.argtypes = [c_void_p]
        lib.XSelectInput.argtypes = [c_void_p, c_ulong, c_long]
        lib.XPending.restype = c_int
        lib.XPending.argtypes = [c_void_p]
        lib.XNextEvent.argtypes = [c_void_p, c_void_p]
        lib.XFlush.argtypes = [c_void_p]
        lib.XCloseDisplay.argtypes = [c_void_p]
        lib.XSetErrorHandler.argtypes = [self._ERROR_HANDLER]
        self.lib = lib
        self.display = lib.XOpenDisplay(None)
        if not self.display:
            raise RuntimeError("cannot open X display")
        # Selecting input on a window that has just closed raises BadWindow,
        # and Xlib's default handler would exit the whole dock over it.
        self._on_error = self._ERROR_HANDLER(lambda _d, _e: 0)
        lib.XSetErrorHandler(self._on_error)
        self.fd = lib.XConnectionNumber(self.display)
        self.watched = set()
        self._event = ctypes.create_string_buffer(256)  # >= sizeof(XEvent)

    def watch(self, window_ids):
        new = set(window_ids) - self.watched
        for wid in new:
            self.lib.XSelectInput(self.display, wid, self.STRUCTURE_NOTIFY_MASK)
        if new:
            self.lib.XFlush(self.display)
        # Closed windows and other workspaces drop out; selecting again
        # later when they come back is harmless.
        self.watched = set(window_ids)

    def drain(self):
        """Consume queued events; True if there were any."""
        got = False
        while self.lib.XPending(self.display):
            self.lib.XNextEvent(self.display, self._event)
            got = True
        return got

    def close(self):
        self.lib.XCloseDisplay(self.display)


# After a window event, wait this long for the burst to settle (a drag or a
# maximise animation sends many) before redrawing once.
EVENT_SETTLE = 0.06


def get_window_geometry(wid):
    """Absolute geometry of a window id, via xwininfo."""
    try:
        out = subprocess.check_output(
            ["xwininfo", "-id", hex(wid)], stderr=subprocess.DEVNULL
        ).decode()
    except Exception:
        return None
    vals = {}
    for key, name in (
        ("Absolute upper-left X:", "x"),
        ("Absolute upper-left Y:", "y"),
        ("Width:", "w"),
        ("Height:", "h"),
    ):
        m = re.search(re.escape(key) + r"\s*(-?\d+)", out)
        if not m:
            return None
        vals[name] = int(m.group(1))
    return (vals["x"], vals["y"], vals["w"], vals["h"])


def rects_overlap(a, b):
    ax, ay, aw, ah = a
    bx, by, bw, bh = b
    return ax < bx + bw and bx < ax + aw and ay < by + bh and by < ay + ah

def get_active_window():
    try:
        out = subprocess.check_output(["xprop", "-root", "_NET_ACTIVE_WINDOW"], stderr=subprocess.DEVNULL).decode()
        m = re.search(r"0x[0-9a-fA-F]+", out)
        if m:
            return int(m.group(0), 16)
    except Exception:
        pass
    return None

def get_current_workspace():
    try:
        out = subprocess.check_output(["xprop", "-root", "_NET_CURRENT_DESKTOP"], stderr=subprocess.DEVNULL).decode()
        m = re.search(r"\d+", out)
        if m:
            return int(m.group(0))
    except Exception:
        pass
    return 0

def get_icon(wclass, title):
    combined = f"{wclass} {title}".lower()
    for pattern, icon in APP_ICONS:
        if pattern in combined:
            return icon
    return FALLBACK_ICON

def get_workspace_windows(target_ws):
    """Apps on the current workspace, with geometry for the overlap test.

    -lGx rather than -lx: the geometry comes along in the same call, so
    deciding whether a window sits behind the dock costs nothing extra.
    """
    try:
        out = subprocess.check_output(["wmctrl", "-lGx"], stderr=subprocess.DEVNULL).decode()
    except Exception:
        return []

    windows = []
    for line in out.splitlines():
        parts = line.split(None, 8)
        if len(parts) >= 9:
            wid_str, ws_str, x, y, w, h, wclass, host, title = parts
            try:
                wid = int(wid_str, 16)
                ws = int(ws_str)
                geom = (int(x), int(y), int(w), int(h))
            except ValueError:
                continue

            wclass_lower = wclass.lower()
            if any(skip in wclass_lower for skip in ["polybar", "xfdesktop", "desktop", "wrapper-2.0"]):
                continue
            if ws == -1:
                continue

            # Strict filter: only apps on the current workspace
            if ws != target_ws:
                continue

            windows.append({
                "id": wid,
                "ws": ws,
                "class": wclass,
                "title": title,
                "geom": geom,
            })

    # Sort windows predictably by window ID
    windows.sort(key=lambda w: w["id"])
    return windows

def toggle_window(wid_int):
    active = get_active_window()
    if active == wid_int:
        x11 = load_x11()
        if x11:
            d = x11.XOpenDisplay(None)
            if d:
                screen = x11.XDefaultScreen(d)
                x11.XIconifyWindow(d, wid_int, screen)
                x11.XFlush(d)
                x11.XCloseDisplay(d)
                return
    subprocess.run(["wmctrl", "-ia", hex(wid_int)], check=False)

def close_window(wid_int):
    subprocess.run(["wmctrl", "-ic", hex(wid_int)], check=False)

def find_dock_window():
    try:
        out = subprocess.check_output(["xwininfo", "-root", "-tree"], stderr=subprocess.DEVNULL).decode()
        for line in out.splitlines():
            if "polybar-dock" in line:
                m = re.search(r"0x[0-9a-fA-F]+", line)
                if m:
                    return int(m.group(0), 16)
    except Exception:
        pass
    return None

def main():
    if len(sys.argv) >= 3:
        action = sys.argv[1]
        try:
            wid = int(sys.argv[2], 16)
        except ValueError:
            sys.exit(1)
        if action == "--toggle":
            toggle_window(wid)
        elif action == "--close":
            close_window(wid)
        sys.exit(0)

    signal.signal(signal.SIGPIPE, signal.SIG_DFL)

    x11 = load_x11()
    d = x11.XOpenDisplay(None) if x11 else None

    script_path = os.path.abspath(__file__)
    last_count = -1
    # Looked up once: with no bar restarts the window never goes away,
    # so no need to re-scan the window tree on every update.
    dock_wid = find_dock_window()
    # Fixed geometry, so the dock's own rectangle is read once.
    dock_rect = get_window_geometry(dock_wid) if dock_wid else None

    # Watch X11 root window events
    spy_proc = subprocess.Popen(
        ["xprop", "-root", "-spy", "_NET_CLIENT_LIST", "_NET_ACTIVE_WINDOW", "_NET_CURRENT_DESKTOP"],
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        text=True
    )

    def render():
        nonlocal last_count, dock_wid, dock_rect
        if not dock_wid:
            dock_wid = find_dock_window()
        if dock_wid and not dock_rect:
            dock_rect = get_window_geometry(dock_wid)

        cur_ws = get_current_workspace()
        active = get_active_window()
        windows = get_workspace_windows(cur_ws)
        num_apps = len(windows)

        # Handle window mapping: hide the bar when the workspace is empty.
        if num_apps == 0:
            if d and x11 and dock_wid:
                x11.XUnmapWindow(d, dock_wid)
                x11.XFlush(d)
            sys.stdout.write("\n")
            sys.stdout.flush()
            last_count = 0
            return windows

        # Ensure bar window is mapped if previously unmapped, unless a
        # fullscreen window is up -- the bar is deliberately hidden then.
        if last_count == 0 and d and x11 and dock_wid:
            if not os.path.exists(FULLSCREEN_FLAG):
                x11.XMapWindow(d, dock_wid)
                x11.XFlush(d)

        last_count = num_apps

        # Format items with centered padding and true icons
        items = []
        for w in windows:
            icon = get_icon(w["class"], w["title"])
            is_active = (w["id"] == active)
            wid_hex = hex(w["id"])

            act_open = f"%{{A1:{script_path} --toggle {wid_hex}:}}%{{A2:{script_path} --close {wid_hex}:}}"
            act_close = "%{A}%{A}"

            if is_active:
                # Active: warm orange highlight + perfectly centered underline
                item = (
                    f"{act_open}"
                    f"%{{F{COLOR_FG_ACTIVE}}}"
                    f"%{{O8}}%{{u{COLOR_LINE_ACTIVE}}}%{{+u}}{icon}%{{-u}}%{{O8}}"
                    f"%{{F-}}"
                    f"{act_close}"
                )
            else:
                # Inactive: clean muted color
                item = (
                    f"{act_open}"
                    f"%{{F{COLOR_FG_INACTIVE}}}"
                    f"%{{O8}}{icon}%{{O8}}"
                    f"{act_close}"
                )
            items.append(item)

        # Transparent while a window sits behind the dock, solid when only
        # the desktop is there. Painting the island here rather than giving
        # the bar a background is what makes this switchable without a
        # restart -- and it hugs the icons instead of filling the bar.
        behind = False
        if dock_rect:
            behind = any(
                rects_overlap(dock_rect, w["geom"]) and is_viewable(x11, d, w["id"])
                for w in windows
            )

        body = "".join(items)
        if behind:
            output = body
        else:
            output = f"{CAP_LEFT}%{{B{COLOR_BG}}}{body}%{{B-}}{CAP_RIGHT}"
        sys.stdout.write(output + "\n")
        sys.stdout.flush()
        return windows

    try:
        watcher = WindowEventWatcher()
    except Exception:
        watcher = None  # fall back to root-window events only

    settle_at = None  # pending redraw after a burst of window events

    def render_and_watch():
        """Redraw, follow the current windows, and if window events came in
        meanwhile (e.g. a maximise finishing) schedule one more redraw."""
        nonlocal settle_at
        windows = render()
        if watcher:
            watcher.watch([w["id"] for w in windows])
            if watcher.drain():
                settle_at = time.monotonic() + EVENT_SETTLE

    # Initial render
    render_and_watch()

    try:
        while True:
            streams = [spy_proc.stdout]
            if watcher:
                streams.append(watcher.fd)
            timeout = None if settle_at is None else max(0.0, settle_at - time.monotonic())
            ready, _, _ = select.select(streams, [], [], timeout)

            if spy_proc.stdout in ready:
                line = spy_proc.stdout.readline()
                if not line:
                    break
                time.sleep(0.01)
                while select.select([spy_proc.stdout], [], [], 0)[0]:
                    spy_proc.stdout.readline()
                settle_at = None
                render_and_watch()
                continue

            if watcher and watcher.fd in ready:
                if watcher.drain():
                    settle_at = time.monotonic() + EVENT_SETTLE
                continue

            if settle_at is not None and time.monotonic() >= settle_at:
                settle_at = None
                render_and_watch()
    except KeyboardInterrupt:
        pass
    finally:
        if spy_proc:
            spy_proc.terminate()
        if watcher:
            watcher.close()
        if d and x11:
            x11.XCloseDisplay(d)

if __name__ == "__main__":
    main()
