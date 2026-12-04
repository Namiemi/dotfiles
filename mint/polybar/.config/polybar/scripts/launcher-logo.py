#!/usr/bin/env python3
"""
Draw the full-colour Linux Mint logo over the launcher pill (top-left).

Polybar text can't show an image, so the launcher's glyph is covered by this
small transparent window, which shows the PNG in its own colours. Clicking
it opens the same Rofi launcher as the pill did.

The position is the pill's centre on the bar (see modules/launcher.ini).
If the bar layout changes, change ICON_X / ICON_Y below.
"""
import os
import signal
import subprocess

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("GdkPixbuf", "2.0")
from gi.repository import GdkPixbuf, Gtk  # noqa: E402

HERE = os.path.dirname(os.path.realpath(__file__))
ICON = os.path.join(HERE, "..", "icons", "linux-mint.png")
SIZE = 22
ICON_X = 24  # pill centre x 35, minus SIZE / 2
ICON_Y = 13  # bar centre y 24, minus SIZE / 2
LAUNCHER = os.path.expanduser("~/.config/rofi/scripts/rofi-toggle")


def main():
    pixbuf = GdkPixbuf.Pixbuf.new_from_file_at_size(ICON, SIZE, SIZE)

    win = Gtk.Window(type=Gtk.WindowType.POPUP)
    win.set_default_size(SIZE, SIZE)
    win.set_app_paintable(True)
    visual = win.get_screen().get_rgba_visual()
    if visual is not None:
        win.set_visual(visual)
    win.set_skip_taskbar_hint(True)
    win.set_keep_above(True)
    win.add_events(0)

    def draw(_widget, cr):
        cr.set_source_rgba(0, 0, 0, 0)
        cr.set_operator(0)  # CAIRO_OPERATOR_SOURCE: clear to transparent
        cr.paint()
        cr.set_operator(2)  # CAIRO_OPERATOR_OVER
        from gi.repository import Gdk
        Gdk.cairo_set_source_pixbuf(cr, pixbuf, 0, 0)
        cr.paint()
        return False

    def click(_widget, event):
        if event.button == 1:
            subprocess.Popen([LAUNCHER])
        return True

    win.connect("draw", draw)
    win.add_events(1 << 8)  # GDK_BUTTON_PRESS_MASK
    win.connect("button-press-event", click)
    win.connect("destroy", Gtk.main_quit)
    win.move(ICON_X, ICON_Y)
    win.show_all()
    win.move(ICON_X, ICON_Y)

    signal.signal(signal.SIGTERM, lambda *_: Gtk.main_quit())
    Gtk.main()


if __name__ == "__main__":
    main()
