/*
 * Minimal X11 desktop background window.
 *
 * KWin's compositor clears the scene to black and does not display the root
 * window pixmap.  Deepin normally provides this window through dde-desktop /
 * dde-file-manager.  Until that is packaged, this helper copies the root
 * wallpaper into a DESKTOP-type window so the wallpaper is visible.
 */
#include <X11/Xlib.h>
#include <X11/Xatom.h>
#include <X11/Xutil.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static void set_atoms(Display *dpy, Window win, const char *prop,
                      const char **values, int count)
{
    Atom type = XInternAtom(dpy, prop, False);
    Atom atoms[8];

    if (count > (int)(sizeof(atoms) / sizeof(atoms[0])))
        count = sizeof(atoms) / sizeof(atoms[0]);
    for (int i = 0; i < count; ++i)
        atoms[i] = XInternAtom(dpy, values[i], False);

    XChangeProperty(dpy, win, type, XA_ATOM, 32, PropModeReplace,
                    (unsigned char *)atoms, count);
}

static Pixmap root_pixmap(Display *dpy, Window root)
{
    Atom actual_type;
    int actual_format;
    unsigned long nitems, bytes_after;
    unsigned char *data = NULL;
    Pixmap pm = None;
    Atom xrootpmap = XInternAtom(dpy, "_XROOTPMAP_ID", False);

    if (XGetWindowProperty(dpy, root, xrootpmap, 0, 1, False, XA_PIXMAP,
                           &actual_type, &actual_format, &nitems,
                           &bytes_after, &data) == Success && data) {
        pm = *(Pixmap *)data;
        XFree(data);
    }
    return pm;
}

int main(void)
{
    Display *dpy = XOpenDisplay(NULL);
    if (!dpy) {
        fprintf(stderr, "dde-desktop-bg: cannot open display\n");
        return 1;
    }

    int screen = DefaultScreen(dpy);
    Window root = RootWindow(dpy, screen);
    int width = DisplayWidth(dpy, screen);
    int height = DisplayHeight(dpy, screen);

    XSetWindowAttributes attrs;
    memset(&attrs, 0, sizeof(attrs));
    attrs.background_pixmap = None;
    attrs.override_redirect = False;
    attrs.event_mask = ExposureMask | StructureNotifyMask;

    Window win = XCreateWindow(dpy, root, 0, 0, width, height, 0,
                               CopyFromParent, InputOutput, CopyFromParent,
                               CWBackPixmap | CWOverrideRedirect | CWEventMask,
                               &attrs);

    XStoreName(dpy, win, "dde-desktop-bg");
    XClassHint hint = { "dde-desktop-bg", "Dde-desktop-bg" };
    XSetClassHint(dpy, win, &hint);

    set_atoms(dpy, win, "_NET_WM_WINDOW_TYPE",
              (const char *[]){ "_NET_WM_WINDOW_TYPE_DESKTOP" }, 1);
    set_atoms(dpy, win, "_NET_WM_STATE",
              (const char *[]){ "_NET_WM_STATE_SKIP_TASKBAR",
                                "_NET_WM_STATE_SKIP_PAGER",
                                "_NET_WM_STATE_BELOW" }, 3);

    /* Watch the root window so a wallpaper change is picked up at runtime. */
    XSelectInput(dpy, root, PropertyChangeMask);

    XMapWindow(dpy, win);
    XLowerWindow(dpy, win);
    XFlush(dpy);

    GC gc = XCreateGC(dpy, win, 0, NULL);
    Atom xrootpmap = XInternAtom(dpy, "_XROOTPMAP_ID", False);

    for (;;) {
        XEvent ev;
        XNextEvent(dpy, &ev);

        if (ev.type == Expose) {
            Pixmap pm = root_pixmap(dpy, root);
            if (pm != None) {
                XSetWindowBackgroundPixmap(dpy, win, pm);
                XClearWindow(dpy, win);
            } else {
                XCopyArea(dpy, root, win, gc, 0, 0, width, height, 0, 0);
            }
        } else if (ev.type == ConfigureNotify) {
            width = ev.xconfigure.width;
            height = ev.xconfigure.height;
            XClearWindow(dpy, win);
        } else if (ev.type == PropertyNotify &&
                   ev.xproperty.atom == xrootpmap) {
            Pixmap pm = root_pixmap(dpy, root);
            if (pm != None) {
                XSetWindowBackgroundPixmap(dpy, win, pm);
                XClearWindow(dpy, win);
            }
        }
    }

    return 0;
}
