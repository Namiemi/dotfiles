#!/usr/bin/env python3
"""
Popup the Blueman applet context menu at the pointer.

Right-clicking the bar module runs this. Polybar spawns a fresh process per
click, which is what makes this fiddly, so three things keep it reliable:

* One instance wins. Startup costs ~150ms, and a second click inside that
  window used to kill the instance that was still starting -- so clicking
  repeatedly (the natural reaction when nothing appears) guaranteed nothing
  ever appeared. A second click is now ignored instead.
* The popup is delayed a frame. The menu needs the pointer grab, and
  polybar still holds it while the button is down; grabbing too early makes
  the menu close again immediately.
* A settle guard and a watchdog. Deactivations in the first moments are
  ignored (they come from the button release, not the user), and if the
  menu never maps the process exits instead of lingering with a stale grab.
"""
import os
import signal
import sys
import time

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
from gi.repository import Gdk, GLib, Gtk

try:
    from blueman.main.indicators.GtkStatusIcon import build_menu
    from blueman.main.DBusProxies import AppletService
except ImportError:
    sys.exit(1)

LOCK = f"/tmp/polybar-blueman-menu-{os.getuid()}.pid"
# Let the click's button-release land before grabbing the pointer.
POPUP_DELAY_MS = 120
# Deactivations this soon after popup are the button release, not the user.
SETTLE_S = 0.25
# If the menu has not mapped by now the popup failed; do not linger.
WATCHDOG_MS = 2000


def instance_running():
    """True if another instance is already up; it keeps its menu."""
    try:
        with open(LOCK) as f:
            pid = int(f.read().strip())
    except (OSError, ValueError):
        return False
    if pid == os.getpid():
        return False
    try:
        os.kill(pid, 0)
    except OSError:
        return False  # stale pidfile, we take over
    return True


def cleanup():
    try:
        with open(LOCK) as f:
            if int(f.read().strip()) == os.getpid():
                os.unlink(LOCK)
    except (OSError, ValueError):
        pass


def main():
    if instance_running():
        return 0

    try:
        with open(LOCK, "w") as f:
            f.write(str(os.getpid()))
    except OSError:
        pass

    try:
        applet = AppletService()
        menu_items = applet.GetMenu()
    except Exception:
        cleanup()
        return 1

    def activate_menu_item(*indexes):
        try:
            applet.ActivateMenuItem("(ai)", indexes)
        finally:
            Gtk.main_quit()

    menu = build_menu(((item["id"], item) for item in menu_items), activate_menu_item)
    menu.show_all()

    shown_at = [0.0]

    def on_deactivate(_menu):
        # Ignore the deactivate that the originating click's release causes.
        if time.monotonic() - shown_at[0] < SETTLE_S:
            return
        Gtk.main_quit()

    menu.connect("deactivate", on_deactivate)

    def do_popup():
        # Anchor to a 1x1 rect at the pointer on the root window.
        # popup_at_pointer cannot be used here: there is no current GTK event
        # in a freshly spawned process for it to take a trigger from, and it
        # then asserts on a NULL rect window. The root window gives it a real
        # GdkWindow to anchor against.
        display = Gdk.Display.get_default()
        seat = display.get_default_seat()
        _, px, py = seat.get_pointer().get_position()

        rect = Gdk.Rectangle()
        rect.x, rect.y, rect.width, rect.height = px, py, 1, 1
        shown_at[0] = time.monotonic()
        menu.popup_at_rect(
            Gdk.get_default_root_window(),
            rect,
            Gdk.Gravity.SOUTH_WEST,
            Gdk.Gravity.NORTH_WEST,
            None,
        )
        return False

    GLib.timeout_add(POPUP_DELAY_MS, do_popup)

    def watchdog():
        if not menu.get_mapped():
            Gtk.main_quit()
        return False

    GLib.timeout_add(POPUP_DELAY_MS + WATCHDOG_MS, watchdog)
    signal.signal(signal.SIGTERM, lambda *_a: Gtk.main_quit())

    try:
        Gtk.main()
    finally:
        cleanup()
    return 0


if __name__ == "__main__":
    sys.exit(main())
