// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.PreferencesSidebarItem : Adw.SidebarItem {
    public string id { get; construct; }
    public Type page_type { get; construct; }
    public bool wide { get; construct; }

    public Adw.NavigationPage create_page () {
        return Object.new (page_type, null) as Adw.NavigationPage;
    }
}
