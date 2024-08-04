// This file is part of Highscore. License: GPL-3.0+.

private class Highscore.GameBoy.PalettePreview : Gtk.Widget {
    private int[] colors;

    public PalettePreview (owned int[] colors) {
        assert (colors.length == 4 || colors.length == 12);

        this.colors = colors;

        overflow = HIDDEN;
        width_request = 100;

        if (colors.length == 12)
            add_css_class ("complex");
    }

    static construct {
        set_css_name ("palette-preview");
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        int w = get_width ();
        int h = get_height ();

        snapshot.scale (w, h);

        for (int i = 0; i < colors.length; i++) {
            var rgba = color_to_rgba (i);

            Graphene.Rect rect = {};

            if (colors.length == 4) {
                rect = {{
                    i / 4.0f,
                    0,
                }, {
                    1.0f / 4.0f,
                    1
                }};
            } else {
                int col = i % 4;
                int row = i / 4;

                rect = {{
                    col / 4.0f,
                    row / 3.0f,
                }, {
                    1.0f / 4.0f,
                    1.0f / 3.0f
                }};
            }

            snapshot.append_color (rgba, rect);
        }
    }

    private Gdk.RGBA color_to_rgba (int index) {
        int rgb = colors[index % colors.length];

        float r = ((rgb >> 16) & 0xFF) / 255.0f;
        float g = ((rgb >> 8) & 0xFF) / 255.0f;
        float b = (rgb & 0xFF) / 255.0f;

        return { r, g, b, 1.0f };
    }
}

private class Highscore.GameBoy.PaletteRow : Gtk.ListBoxRow {
    public signal void activated ();

    public string id { get; private set; }
    public bool selected { get; set; }

    public PaletteRow (string id, string title, owned int[]? colors) {
        if (colors == null)
            Palette.parse (id, out colors);

        assert (colors != null);
        assert (colors.length == 4 || colors.length == 12);

        this.id = id;

        var box = new Gtk.Box (HORIZONTAL, 0);

        var title_label = new Gtk.Label (title) {
            ellipsize = END,
            xalign = 0,
        };

        var checkmark = new Gtk.Image.from_icon_name ("object-select-symbolic") {
            halign = START,
            hexpand = true,
            opacity = 0,
        };

        box.append (title_label);
        box.append (checkmark);
        box.append (new PalettePreview (colors));

        notify["selected"].connect (() => {
            checkmark.opacity = selected ? 1 : 0;
        });

        child = box;

        add_css_class ("palette");
    }

    protected override void map () {
        base.map ();

        var parent = get_parent ();

        assert (parent is Gtk.ListBox);

        var list = parent as Gtk.ListBox;
        list.row_activated.connect (row_activated);
    }

    protected override void unmap () {
        var parent = get_parent ();

        assert (parent is Gtk.ListBox);

        var list = parent as Gtk.ListBox;
        list.row_activated.disconnect (row_activated);

        base.unmap ();
    }

    private void row_activated (Gtk.ListBoxRow row) {
        if (row == this)
            activated ();
    }
}

[GtkTemplate (ui = "/app/drey/Highscore/platforms/game-boy/game-boy-palette-page.ui")]
public class Highscore.GameBoy.PalettePage : Adw.NavigationPage {
    public Game game { get; construct; }

    private string? _palette;
    public string? palette {
        get { return _palette; }
        set {
            if (value == null) {
                _palette = value;
                update_selected ();
                return;
            }

            if (!(value in rows)) {
                _palette = value;
                critical ("Unknown palette ID: %s", value);
                return;
            }

            select_palette (value);
        }
    }

    [GtkChild]
    private unowned Adw.Bin thumbnail_bar;
    [GtkChild]
    private unowned PaletteThumbnail thumbnail;
    [GtkChild]
    private unowned Gtk.ListBox simple_list;
    [GtkChild]
    private unowned Gtk.ListBox special_list;
    [GtkChild]
    private unowned Gtk.ListBox gbc_list;
    [GtkChild]
    private unowned Gtk.ListBox sgb_list;
    [GtkChild]
    private unowned Adw.PreferencesGroup special_group;

    private HashTable<string, PaletteRow> rows;

    private Settings settings;

    public PalettePage (Game game) {
        Object (game: game);
    }

    private PaletteRow create_row (string id, string title, owned int[]? colors = null) {
        var row = new PaletteRow (id, title, colors);
        row.activated.connect (() => {
            palette = row.id;
        });

        rows[id] = row;

        return row;
    }

    construct {
        rows = new HashTable<string, PaletteRow> (str_hash, str_equal);

        var metadata = game.metadata as Metadata;
        var gbc_palette = metadata.get_special_gbc_palette ();
        var sgb_palette = metadata.get_special_sgb_palette ();

        foreach (var palette in Palette.SimplePalette.all ())
            simple_list.append (create_row (palette.get_id (), palette.get_name ()));

        foreach (var palette in Palette.ManualGbcPalette.all ()) {
            var name = palette.get_name ();

            if (gbc_palette == null && palette == Palette.DEFAULT_GBC_PALETTE)
                name = _("%s (Default)").printf (name);

            gbc_list.append (create_row (
                palette.get_id (), name, palette.get_colors ()
            ));
        }

        foreach (var palette in Palette.SgbPalette.all ()) {
            string name = palette.get_name ();

            if (sgb_palette == null && palette == Palette.DEFAULT_SGB_PALETTE)
                name = _("%s (Default)").printf (name);

            sgb_list.append (create_row (
                palette.get_id (), name, palette.get_colors ()
            ));
        }

        if (gbc_palette != null) {
            special_list.append (create_row (
                "gbc-special",
                _("Game Boy Color"),
                gbc_palette.get_colors ()
            ));

            special_group.visible = true;
        } else {
            rows["gbc-special"] = rows[Palette.DEFAULT_GBC_PALETTE.get_id ()];
        }

        if (sgb_palette != null) {
            char column = 'A' + (char) sgb_palette % 8;
            int row = sgb_palette / 8 + 1;

            special_list.append (create_row (
                "sgb-special",
                _("Super Game Boy (%d-%c)").printf (row, column),
                sgb_palette.get_colors ()
            ));

            special_group.visible = true;
        } else {
            rows["sgb-special"] = rows[Palette.DEFAULT_SGB_PALETTE.get_id ()];
        }

        settings = new GameSettings (game).get_platform ();

        settings.bind ("palette", this, "palette", DEFAULT);

        load_thumbnail.begin ();
    }

    private Gdk.Texture? get_thumbnail_from_runner () {
        var app = GLib.Application.get_default () as Application;
        var window = app.get_window_for_game (game);
        if (window == null)
            return null;

        var runner = window.runner;
        var delegate = runner.delegate as RunnerDelegate;

        var model = delegate.model;
        if (model != GAME_BOY && model != GAME_BOY_POCKET)
            return null;

        return runner.texture;
    }

    private async Gdk.Texture? get_thumbnail_from_snapshots () {
        var manager = new SnapshotManager (game, true);

        yield manager.scan ();

        var snapshots = manager.get_snapshots ();

        uint n = snapshots.get_n_items ();
        for (uint i = 0; i < n; i++) {
            var snapshot = snapshots.get_item (i) as Snapshot;
            var metadata = snapshot.platform_metadata;

            var model_str = metadata.@get ("Game Boy", "Model") ?? "game-boy";
            var model = Model.from_string (model_str);

            if (model != GAME_BOY && model != GAME_BOY_POCKET)
                continue;

            try {
                return snapshot.get_screenshot ();
            } catch (Error e) {
                critical ("Failed to get screenshot: %s", e.message);
            }
        }

        return null;
    }

    private async void load_thumbnail () {
        var texture = get_thumbnail_from_runner ();
        if (texture != null) {
            thumbnail.frame = texture;
            return;
        }

        texture = yield get_thumbnail_from_snapshots ();
        if (texture != null) {
            thumbnail.frame = texture;
            return;
        }

        thumbnail_bar.visible = false;
    }

    private void select_palette (string id) {
        _palette = id;

        update_selected ();

        thumbnail.set_colors (get_colors ());

        notify_property ("palette");
    }

    private int[] get_colors () {
        var metadata = game.metadata as Metadata;

        if (palette == "gbc-special") {
            var p = metadata.get_special_gbc_palette ();

            if (p == null)
                p = Palette.DEFAULT_GBC_PALETTE.get_palette ();

            return p.get_colors ();
        }

        if (palette == "sgb-special") {
            var p = metadata.get_special_sgb_palette ();

            if (p == null)
                p = Palette.DEFAULT_SGB_PALETTE;

            return p.get_colors ();
        }

        int[] colors = {};
        Palette.parse (palette, out colors);

        return colors;
    }

    private void update_selected () {
        foreach (var id in rows.get_keys ()) {
            var row = rows[id];

            row.selected = id == palette;
        }
    }

    protected override void map () {
        base.map ();

        Idle.add_once (() => {
            if (!(palette in rows))
                return;

            var row = rows[palette];

            row.grab_focus ();
        });
    }
}
