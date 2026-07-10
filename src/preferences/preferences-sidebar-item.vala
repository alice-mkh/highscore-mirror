// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PreferencesSidebarItem : Adw.SidebarItem {
    public string id { get; construct; }
    public Type page_type { get; construct; }
    public Type subpage_type { get; construct; }

    public Adw.NavigationPage create_page () {
        return Object.new (page_type, null) as Adw.NavigationPage;
    }

    public Adw.NavigationPage? create_subpage (Gtk.Widget content) {
        if (subpage_type == Type.NONE)
            return null;

        return Object.new (subpage_type, "content", content, null) as Adw.NavigationPage;
    }

    construct {
        if (subpage_type != Type.NONE) {
            var arrow = new Gtk.Image.from_icon_name ("go-next-symbolic") {
                accessible_role = PRESENTATION,
            };

            var expr = new Gtk.PropertyExpression (typeof (Adw.SidebarItem), null, "section");
            var expr2 = new Gtk.PropertyExpression (typeof (Adw.SidebarSection), expr, "sidebar");
            var expr3 = new Gtk.PropertyExpression (typeof (Adw.Sidebar), expr2, "mode");
            var expr4 = new Gtk.CClosureExpression (
                typeof (bool), null, { expr3 }, (Callback) get_arrow_visible, null, null
            );

            expr4.bind (arrow, "visible", this);

            suffix = arrow;
        }
    }

    private bool get_arrow_visible (Adw.SidebarMode mode) {
        return mode == SIDEBAR;
    }
}
