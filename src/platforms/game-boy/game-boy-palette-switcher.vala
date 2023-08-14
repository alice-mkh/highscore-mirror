// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.PaletteCard : Gtk.FlowBoxChild {
    public string id { get; private set; }
    private int[] colors;

    public PaletteCard (string id, string name, int[] colors) {
        assert (colors.length == 4 || colors.length == 12);

        this.id = id;
        this.colors = colors;

        tooltip_text = name;

        width_request = 70;
        height_request = 64;
        overflow = HIDDEN;
    }

    private Gdk.RGBA color_to_rgba (int index) {
        int rgb = colors[index];

        float r = ((rgb >> 16) & 0xFF) / 255.0f;
        float g = ((rgb >> 8) & 0xFF) / 255.0f;
        float b = (rgb & 0xFF) / 255.0f;

        return { r, g, b, 1.0f };
    }

    public override void snapshot (Gtk.Snapshot snapshot) {
        int w = get_width ();
        int h = get_height ();

        snapshot.append_color (color_to_rgba (0), {{ 0,     0 },     { w / 2, h / 2 }});
        snapshot.append_color (color_to_rgba (1), {{ 0,     h / 2 }, { w / 2, h / 2 }});
        snapshot.append_color (color_to_rgba (2), {{ w / 2, h / 2 }, { w / 2, h / 2 }});
        snapshot.append_color (color_to_rgba (3), {{ w / 2, 0 },     { w / 2, h / 2 }});

        float r = 8;

        if (colors.length == 4)
            return;

        snapshot.translate ({ w / 4, h / 4 });

        Gsk.RoundedRect rect = {};
        rect.init_from_rect ({{ -r, -r }, { r * 2, r * 2 }}, r);
        snapshot.push_rounded_clip (rect);
        snapshot.append_color (color_to_rgba (4), {{ -r, -r }, { r, r }});
        snapshot.append_color (color_to_rgba (5), {{ -r,  0 }, { r, r }});
        snapshot.append_color (color_to_rgba (6), {{  0,  0 }, { r, r }});
        snapshot.append_color (color_to_rgba (7), {{  0, -r }, { r, r }});
        snapshot.pop ();
        snapshot.append_outset_shadow (rect, color_to_rgba (7), 0, 0, 1, 0);

        snapshot.translate ({ w / 2, h / 2 });
        rect.init_from_rect ({{ -r, -r }, { r * 2, r * 2 }}, r);
        snapshot.push_rounded_clip (rect);
        snapshot.append_color (color_to_rgba (8),  {{ -r, -r }, { r, r }});
        snapshot.append_color (color_to_rgba (9),  {{ -r,  0 }, { r, r }});
        snapshot.append_color (color_to_rgba (10), {{  0,  0 }, { r, r }});
        snapshot.append_color (color_to_rgba (11), {{  0, -r }, { r, r }});
        snapshot.pop ();
        snapshot.append_outset_shadow (rect, color_to_rgba (11), 0, 0, 1, 0);
    }

    public int[] get_colors () {
        return colors;
    }
}

[GtkTemplate (ui = "/org/gnome/World/Highscore2/platforms/game-boy/game-boy-palette-switcher.ui")]
public class Highscore.GameBoyPaletteSwitcher : Adw.Bin {
    public GameBoyGame game { get; construct; }

    private static Regex gbc_regex;
    private static Regex sgb_regex;

    private string _palette;
    public string palette {
        get { return _palette; }
        set {
            if (value == "grayscale") {
                select_palette (grayscale);
                return;
            }

            if (value == "dmg") {
                select_palette (dmg);
                return;
            }

            if (value == "pocket") {
                select_palette (pocket);
                return;
            }

            if (value == "light") {
                select_palette (light);
                return;
            }

            if (value == "gbc-special") {
                if (gbc_special != null) {
                    select_palette (gbc_special);
                    return;
                }

                select_palette (gbc["gbc(right-a)"]);
                return;
            }

            if (value == "gbc-default") {
                select_palette (gbc["gbc(right-a)"]);
                return;
            }

            if (value == "sgb-default") {
                select_palette (sgb["sgb(1-A)"]);
                return;
            }

            if (value == "sgb-special") {
                if (sgb_special != null) {
                    select_palette (sgb_special);
                    return;
                }

                select_palette (sgb["sgb(1-A)"]);
                return;
            }

            if (gbc_regex == null || sgb_regex == null) {
                try {
                    gbc_regex = new Regex ("gbc\\((up|left|down|right)(-[ab])?\\)");
                    sgb_regex = new Regex ("sgb\\([1-8]-[A-H]\\)");
                } catch (Error e) {
                    error ("Invalid regex: %s", e.message);
                }
            }
            if (gbc_regex.match (value, 0, null)) {
                select_palette (gbc[value]);
                return;
            }

            if (sgb_regex.match (value, 0, null)) {
                select_palette (sgb[value]);
                return;
            }

            _palette = value;
            critical ("Unknown palette ID: %s", value);
        }
    }

    [GtkChild]
    private unowned Gtk.FlowBox main_flowbox;
    [GtkChild]
    private unowned Gtk.FlowBox special_flowbox;
    [GtkChild]
    private unowned Gtk.FlowBox gbc_flowbox;
    [GtkChild]
    private unowned Gtk.FlowBox sgb_flowbox;

    private PaletteCard grayscale;
    private PaletteCard dmg;
    private PaletteCard pocket;
    private PaletteCard light;
    private PaletteCard gbc_special;
    private PaletteCard sgb_special;
    private HashTable<string, PaletteCard> gbc;
    private HashTable<string, PaletteCard> sgb;

    private PaletteCard current_card;

    public GameBoyPaletteSwitcher (GameBoyGame game) {
        Object (game: game);
    }

    construct {
        gbc = new HashTable<string, PaletteCard> (str_hash, str_equal);
        sgb = new HashTable<string, PaletteCard> (str_hash, str_equal);

        var gbc_palette = game.get_special_gbc_palette ();
        var sgb_palette = game.get_special_sgb_palette ();

        main_flowbox.append (grayscale = new PaletteCard (
            "grayscale", _("Grayscale"), GameBoyPalette.GRAYSCALE
        ));
        main_flowbox.append (dmg = new PaletteCard (
            "dmg", _("Game Boy"), GameBoyPalette.GAME_BOY
        ));
        main_flowbox.append (pocket = new PaletteCard (
            "pocket", _("Game Boy Pocket"), GameBoyPalette.GAME_BOY_POCKET
        ));
        main_flowbox.append (light = new PaletteCard (
            "light", _("Game Boy Light"), GameBoyPalette.GAME_BOY_LIGHT
        ));

        if (gbc_palette != null) {
            special_flowbox.append (gbc_special = new PaletteCard (
                "gbc-special",
                _("Game Boy Color"),
                gbc_palette.get_colors ()
            ));
        }

        if (sgb_palette != null) {
            char column = 'A' + (char) sgb_palette % 8;
            int row = sgb_palette / 8 + 1;

            special_flowbox.append (sgb_special = new PaletteCard (
                "sgb-special",
                _("Super Game Boy (%d-%c)").printf (row, column),
                sgb_palette.get_colors ()
            ));
        }

        special_flowbox.visible = gbc_palette != null || sgb_palette != null;

        foreach (var palette in GameBoyPalette.ManualGbcPalette.all ()) {
            string[] directions_name = { _("Down"), _("Left"), _("Up"), _("Right") };
            string[] buttons_name = { "", "+A", "+B" };

            string[] directions_id = { "down", "left", "up", "right" };
            string[] buttons_id = { "", "-a", "-b" };

            var name = "%s%s".printf (directions_name[palette % 4], buttons_name[palette / 4]);
            var id = "gbc(%s%s)".printf (directions_id[palette % 4], buttons_id[palette / 4]);

            if (gbc_palette == null && palette == GameBoyPalette.DEFAULT_GBC_PALETTE)
                name = _("%s (Default)").printf (name);

            gbc[id] = new PaletteCard (id, name, palette.get_colors ());

            gbc_flowbox.append (gbc[id]);
        }

        foreach (var palette in GameBoyPalette.SgbPalette.all ()) {
            char column = 'A' + (char) palette % 8;
            int row = palette / 8 + 1;

            string name = @"$row-$column";
            string id = @"sgb($name)";

            if (sgb_palette == null && palette == GameBoyPalette.DEFAULT_SGB_PALETTE)
                name = _("%s (Default)").printf (name);

            sgb[id] = new PaletteCard (id, name, palette.get_colors ());

            sgb_flowbox.append (sgb[id]);
        }

        _palette = "grayscale";
    }

    [GtkCallback]
    private void child_activated_cb (Gtk.FlowBoxChild child) {
        select_palette (child as PaletteCard);
    }

    private void select_palette (PaletteCard card) {
        current_card = card;
        _palette = card.id;

        sync_selection ();

        notify_property ("palette");
    }

    private void sync_selection () {
        Gtk.FlowBox[] flowboxes = {
            main_flowbox, special_flowbox, gbc_flowbox, sgb_flowbox
        };

        foreach (var flowbox in flowboxes) {
            if (current_card.parent == flowbox)
                flowbox.select_child (current_card);
            else
                flowbox.unselect_all ();
        }
    }

    public int[] get_colors () {
        return current_card.get_colors ();
    }
}
