// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.WidgetUtils {
    public async void change_stack_child (Gtk.Stack stack, Gtk.Widget child) {
        if (stack.visible_child == child)
            return;

        Idle.add_once (() => {
            stack.visible_child = child;
        });

        var signal1 = stack.notify["transition-running"].connect (() => {
            if (stack.visible_child != child || stack.transition_running)
                return;

            change_stack_child.callback ();
        });
        var signal2 = stack.notify["visible-child"].connect (() => {
            if (Adw.get_enable_animations (stack) || stack.visible_child != child)
                return;

            change_stack_child.callback ();
        });

        yield;

        stack.disconnect (signal1);
        stack.disconnect (signal2);
    }

    public async void change_stack_child_by_name (Gtk.Stack stack, string name) {
        var child = stack.get_child_by_name (name);

        yield change_stack_child (stack, child);
    }

    public Adw.Dialog? get_visible_dialog (Gtk.Window window) {
        if (window is Adw.ApplicationWindow) {
            var w = window as Adw.ApplicationWindow;

            return w.visible_dialog;
        }

        if (window is Adw.Window) {
            var w = window as Adw.Window;

            return w.visible_dialog;
        }

        return null;
    }

    public Gtk.ListItemFactory create_separator_header_factory () {
        var factory = new Gtk.SignalListItemFactory ();

        factory.setup.connect (object => {
            var header = object as Gtk.ListHeader;

            header.set_child (new Gtk.Separator (HORIZONTAL));
        });

        factory.bind.connect (object => {
            var header = object as Gtk.ListHeader;
            var separator = header.child;

            separator.visible = header.start > 0;
        });

        return factory;
    }

    public inline bool get_reduce_motion (Gtk.Widget widget) {
        return widget.get_settings ().gtk_interface_reduced_motion == REDUCE;
    }

    public void show_toast (Gtk.Widget widget, Adw.Toast toast) {
        var overlay = widget.get_ancestor (typeof (Adw.ToastOverlay)) as Adw.ToastOverlay;

        assert (overlay != null);

        overlay.add_toast (toast);
    }

    private Adw.NavigationView? find_navigation_view (Gtk.Widget widget) {
        while (true) {
            widget = widget.get_ancestor (typeof (Adw.NavigationView));

            // Ignore internal navigation views within split views
            if (widget.parent != null && widget.parent is Adw.NavigationSplitView)
                continue;

            if (widget == null)
                return null;

            return widget as Adw.NavigationView;
        }
    }

    public void push_page (Gtk.Widget widget, Adw.NavigationPage page) {
        var view = find_navigation_view (widget);

        assert (view != null);

        view.push (page);
    }

    public inline void toggle_css_class (Gtk.Widget widget, string css_class, bool enabled) {
        if (enabled)
            widget.add_css_class (css_class);
        else
            widget.remove_css_class (css_class);
    }

    // Same thing as what AdwActionRow and AdwButtonRow do
    // GtkListBoxRow doesn't know about its own activations, it's emitted on the
    // list it's in. So, listen to that and transfer it back.
    public void setup_row_activate_signal (Gtk.ListBoxRow row, string signal_name) {
        row.notify["parent"].connect (() => {
            var prev_parent = row.get_data<Gtk.ListBox?> ("parent-listbox");

            if (prev_parent != null) {
                ulong id = row.get_data<ulong> ("parent-listbox-activated-id");
                prev_parent.disconnect (id);
            }

            if (row.parent != null && row.parent is Gtk.ListBox) {
                var list = row.parent as Gtk.ListBox;
                ulong id = list.row_activated.connect (row2 => {
                    if (row != row2)
                        return;

                    Signal.emit_by_name (row, signal_name);
                });
                row.set_data<Gtk.ListBox?> ("parent-listbox", list);
                row.set_data<ulong> ("parent-listbox-activated-id", id);
            } else {
                row.set_data<Gtk.ListBox?> ("parent-listbox", null);
                row.set_data<ulong> ("parent-listbox-activated-id", 0);
            }
        });

        row.destroy.connect (() => {
            var prev_parent = row.get_data<Gtk.ListBox?> ("parent-listbox");

            if (prev_parent != null) {
                ulong id = row.get_data<ulong> ("parent-listbox-activated-id");
                prev_parent.disconnect (id);

                row.set_data<Gtk.ListBox?> ("parent-listbox", null);
                row.set_data<ulong> ("parent-listbox-activated-id", 0);
            }
        });
    }

    // HACK: Don't try this at home. We could have this cleanly in AdwSidebar directly
    public void set_sidebar_compact (Adw.Sidebar sidebar, bool compact) {
        if (sidebar.mode != SIDEBAR)
            return;

        var list = sidebar.get_first_child ().get_first_child ().get_first_child ();

        // Accommodate prefix box in libadwaita 1.10.x
        if (list is Gtk.Box)
            list = list.get_first_child ().get_next_sibling ();

        if (unlikely (!(list is Gtk.ListBox)))
            return;

        var listbox = list as Gtk.ListBox;

        for (int i = 0; true; i++) {
            var row = listbox.get_row_at_index (i);
            if (row == null)
                break;

            var box = row.get_first_child ();
            var image = box.get_first_child ();
            var labels = image.get_next_sibling ();

            if (compact) {
                image.hexpand = true;
                image.halign = CENTER;
                labels.visible = false;
            } else {
                image.hexpand = false;
                image.halign = FILL;
                labels.visible = true;
            }
        }

        uint n = sidebar.items.get_n_items ();

        for (uint i = 0; i < n; i++) {
            var item = sidebar.get_item (i);

            if (compact)
                item.tooltip = Markup.escape_text (item.title);
            else
                item.tooltip = null;
        }

        if (compact)
            sidebar.add_css_class ("compact");
        else
            sidebar.remove_css_class ("compact");
    }

    public bool is_window_round (Gtk.Root root) {
        if (unlikely (!(root is Gtk.Window) || !root.get_realized ()))
            return false;

        var surface = root.get_surface () as Gdk.Toplevel;
        var state = surface.get_state ();

        if (FULLSCREEN in state || MAXIMIZED    in state || TILED in state ||
            TOP_TILED  in state || BOTTOM_TILED in state ||
            LEFT_TILED in state || RIGHT_TILED  in state) {
            return false;
        }

        if (!root.has_css_class ("csd") || root.has_css_class ("solid-csd"))
            return false;

        if (root is Adw.Window) {
            var window = root as Adw.Window;

            if (window.adaptive_preview)
                return false;
        }

        if (root is Adw.ApplicationWindow) {
            var window = root as Adw.ApplicationWindow;

            if (window.adaptive_preview)
                return false;
        }

        return true;
    }

    // Replicate AdwDialog sizing so we can calculate the maximum available size for animations
    public void get_max_dialog_size (Adw.Dialog dialog, out int out_width, out int out_height) {
        if (dialog.parent != null && dialog.parent is Gtk.Window) {
            out_width = out_height = int.MAX;
            return;
        }

        var bottom_sheet = dialog.child.get_ancestor (typeof (Adw.BottomSheet));
        int width = dialog.get_width ();
        int height = dialog.get_height ();

        if (bottom_sheet != null && bottom_sheet.is_ancestor (dialog)) {
            // See constants at the top of adw-bottom-sheet.c
            double top_padding = Adw.lerp (
                30, 120, double.max (0, height - 720) / (1440 - 720)
            );

            out_height = height - (int) top_padding;

            if (width > 450) // Breakpoint in AdwDialog
                out_width = width - 60; // 30px margins in CSS
            else
                out_width = width;
        } else {
            // See constants at the top of adw-floating-sheet.c
            double horz_padding = Adw.lerp (
                30, 120, double.max (0, width - 720) / (1440 - 720)
            );
            double vert_padding = Adw.lerp (
                20, 120, double.max (0, height - 720) / (1440 - 720)
            );

            out_width = width - (int) horz_padding * 2;
            out_height = height - (int) vert_padding * 2;
        }
    }
}
