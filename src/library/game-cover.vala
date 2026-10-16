// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/library/game-cover.ui")]
private class Highscore.GameCover : Gtk.Widget {
    private const int MAX_COVER_SIZE = 256;

    private Game _game;
    public Game game {
        get { return _game; }
        set {
            if (game == value)
                return;

            if (game != null) {
                game.cover_changed.disconnect (reload_cover_cb);
                game.presentation_platform_changed.disconnect (reload_icon);
            }

            _game = value;

            if (game != null) {
                reload_icon ();
                current_page = empty_bin;
                cover1.texture = null;
                cover2.texture = null;

                update_stack_page ();
                reload_cover_cb ();

                game.cover_changed.connect (reload_cover_cb);
                game.presentation_platform_changed.connect (reload_icon);
            } else {
                cancellable.cancel ();
            }
        }
    }

    public bool width_for_height { get; set; }
    public bool show_starred { get; set; default = true; }

    [GtkChild]
    private unowned Gtk.Overlay overlay;
    [GtkChild]
    private unowned Adw.ViewStack stack;
    [GtkChild]
    private unowned Adw.Bin empty_bin;
    [GtkChild]
    private unowned Gtk.Image empty;
    [GtkChild]
    private unowned ScalableImage cover1;
    [GtkChild]
    private unowned ScalableImage cover2;
    [GtkChild]
    private unowned Adw.Bin drop_indicator;
    [GtkChild]
    private unowned Gtk.DropTarget target;

    private uint map_idle_id;
    private Cancellable cancellable;
    private bool has_cover;

    private unowned Gtk.Widget current_page;
    private bool has_drop;
    private bool changing_cover;

    construct {
        current_page = empty_bin;

        notify["width-for-height"].connect (queue_resize);

        cancellable = new Cancellable ();
    }

    private void update_stack_page () {
        if (has_drop || changing_cover)
            stack.visible_child = drop_indicator;
        else
            stack.visible_child = current_page;

        bool is_empty = stack.visible_child == empty_bin;
        bool is_drop = stack.visible_child == drop_indicator;

        WidgetUtils.toggle_css_class (this, "empty", is_empty);
        WidgetUtils.toggle_css_class (this, "drop",  is_drop);
        WidgetUtils.toggle_css_class (this, "cover", !is_empty && !is_drop);
    }

    static construct {
        set_css_name ("game-cover");
        typeof (StarredIndicator).ensure ();
    }

    private void reload_icon () {
        if (game == null)
            return;

        var platform = game.get_presentation_platform ();
        empty.icon_name = platform.icon_name;
    }

    private void reload_cover_cb () {
        has_cover = false;

        if (get_mapped ()) {
            start_loading_cover.begin ();
        } else if (changing_cover) {
            changing_cover = false;
            update_stack_page ();
        }
    }

    private async void start_loading_cover () {
        cancellable.cancel ();
        cancellable.reset ();

        assert (get_native () != null);

        double scale = get_native ().get_surface ().scale;
        int size = (int) Math.ceil (MAX_COVER_SIZE * scale);

        var texture = yield CoverLoader.get_instance ().request_cover (
            game, size, cancellable
        );

        if (texture == null) {
            current_page = empty_bin;
        } else {
            var new_cover = (current_page == cover1) ? cover2 : cover1;

            new_cover.texture = texture;
            current_page = new_cover;
        }

        changing_cover = false;

        update_stack_page ();

        has_cover = true;
    }

    protected override void map () {
        base.map ();

        if (has_cover)
            return;

        map_idle_id = Idle.add (() => {
            map_idle_id = 0;

            if (game != null)
                start_loading_cover.begin ();

            return Source.REMOVE;
        });
    }

    protected override void unmap () {
        if (map_idle_id > 0) {
            Source.remove (map_idle_id);
            map_idle_id = 0;
        }

        cancellable.cancel ();
        cancellable.reset ();

        base.unmap ();
    }

    protected override void realize () {
        base.realize ();

        get_native ().get_surface ().notify["scale"].connect (reload_cover_cb);
    }

    protected override void unrealize () {
        get_native ().get_surface ().notify["scale"].disconnect (reload_cover_cb);

        base.unrealize ();
    }

    protected override void dispose () {
        if (overlay != null)
            overlay.unparent ();

        base.dispose ();
    }

    protected override Gtk.SizeRequestMode get_request_mode () {
        if (width_for_height)
            return WIDTH_FOR_HEIGHT;
        else
            return HEIGHT_FOR_WIDTH;
    }

    protected override void measure (
        Gtk.Orientation orientation,
        int for_size,
        out int minimum,
        out int natural,
        out int minimum_baseline,
        out int natural_baseline
    ) {
        overlay.measure (orientation, for_size, out minimum, null, null, null);

        minimum = int.max (minimum, 64);

        if ((orientation == HORIZONTAL) == width_for_height)
            natural = for_size >= 0 ? for_size : 64;
        else
            natural = 64;

        natural = int.max (minimum, natural);

        minimum_baseline = natural_baseline = -1;
    }

    protected override void size_allocate (int width, int height, int baseline) {
        overlay.allocate (width, height, baseline, null);
   }

    [GtkCallback]
    private void drop_notify_value_cb () {
        if (unlikely (game == null))
            return;

        var value = target.get_value ();
        if (unlikely (value == null))
            return;

        if (value.holds (typeof (Gdk.Texture))) {
            if (!has_drop) {
                has_drop = true;
                update_stack_page ();
            }
        } else if (value.holds (typeof (File))) {
            var file = value.get_object () as File;

            string mime_type;

            try {
                var info = file.query_info (
                    FileAttribute.STANDARD_CONTENT_TYPE, NONE
                );
                var content_type = info.get_content_type ();
                mime_type = ContentType.get_mime_type (content_type);
            } catch (Error e) {
                critical ("Failed to get MIME type: %s", e.message);
                return;
            }

            if (mime_type in ImageUtils.get_mime_types ()) {
                if (!has_drop) {
                    has_drop = true;
                    update_stack_page ();
                }
            } else {
                target.reject ();
            }
        }
    }

    [GtkCallback]
    private void drag_leave_cb () {
        if (has_drop) {
            has_drop = false;
            update_stack_page ();
        }
    }

    [GtkCallback]
    private bool drop_cb (Value value, double x, double y) {
        if (unlikely (game == null))
            return false;

        if (value.holds (typeof (Gdk.Texture))) {
            var texture = value.get_object () as Gdk.Texture;

            changing_cover = true;

            handle_drop_texture.begin (texture);
            return true;
        }

        var file = value.get_object () as File;

        if (!file.get_uri ().has_prefix ("file://"))
            return false;

        changing_cover = true;

        handle_drop_file.begin (file);
        return true;
   }

   private async void handle_drop_file (File file) {
        try {
            yield Library.get_instance ().override_cover (game, file);
        } catch (Error e) {
            WidgetUtils.show_toast (this, new Adw.Toast (e.message));
            critical ("Failed to change cover: %s", e.message);
            changing_cover = false;
        }

        has_drop = false;
        update_stack_page ();
   }

   private async void handle_drop_texture (Gdk.Texture texture) {
        try {
            yield Library.get_instance ().override_cover_with_texture (game, texture);
        } catch (Error e) {
            WidgetUtils.show_toast (this, new Adw.Toast (e.message));
            critical ("Failed to change cover: %s", e.message);
            changing_cover = false;
        }

        has_drop = false;
        update_stack_page ();
   }
}
