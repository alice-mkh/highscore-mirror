// This file is part of Highscore. License: GPL-3.0+.

private class Highscore.GameThumbnail : Gtk.Widget {
	private const double EMBLEM_SCALE = 0.125;
	private const double ICON_SCALE = 0.75;
	private const double EMBLEM_MIN_SIZE = 16;

	private ulong cover_changed_id;
	private Icon icon;
	private Cover cover;

	private Game _game;
	public Game game {
		get { return _game; }
		set {
			if (_game == value)
				return;

			if (cover != null)
				cover.disconnect (cover_changed_id);

			_game = value;
			icon = game.get_icon ();
			cover = game.get_cover ();

			try_load_cover = true;

			if (cover != null)
				cover_changed_id = cover.changed.connect (() => {
					try_load_cover = true;
					queue_draw ();
				});

			queue_draw ();
		}
	}

	private Gdk.Paintable? cover_paintable;
	private Gdk.Paintable? icon_paintable;
	private bool try_load_cover;
	private int last_scale_factor;
	private int last_cover_size;

	public struct DrawingContext {
		Gtk.Snapshot snapshot;
		int width;
		int height;
	}

	construct {
		overflow = HIDDEN;

		try_load_cover = true;
	}

	static construct {
		set_css_name ("gamesgamethumbnail");
	}

	protected override void snapshot (Gtk.Snapshot snapshot) {
		if (icon == null)
			return;

		if (cover == null)
			return;

		DrawingContext context = {
			snapshot, get_width (), get_height ()
		};

		draw_image (context);
	}

	private void update_style_classes () {
		if (cover_paintable != null)
			add_css_class ("cover");
		else
			remove_css_class ("cover");

		if (icon_paintable != null && cover_paintable == null)
			add_css_class ("icon");
		else
			remove_css_class ("icon");
	}

	public void draw_image (DrawingContext context) {
		Gdk.Paintable cover, icon;
		get_icon_and_cover (context, out cover, out icon);

		if (cover != null) {
			draw_paintable (context, cover);

			return;
		}

		if (icon != null) {
			draw_paintable (context, icon);

			return;
		}

		var emblem = get_emblem (context);

		if (emblem != null)
			draw_paintable (context, emblem);
	}

	private Gdk.Paintable? get_emblem (DrawingContext context) {
		string icon_name = @"$(Config.APPLICATION_ID)-symbolic";

		var display = Gdk.Display.get_default ();
		var theme = Gtk.IconTheme.get_for_display (display);
		var size = int.min (context.width, context.height) * EMBLEM_SCALE * scale_factor;
		size = double.max (size, EMBLEM_MIN_SIZE * scale_factor);

		return theme.lookup_icon (icon_name, null, (int) size, (int) size, get_direction (), 0);
	}

	private void get_icon_and_cover (DrawingContext context, out Gdk.Paintable cover, out Gdk.Paintable icon) {
		var cover_size = int.min (context.width, context.height) * scale_factor;
		var icon_size = (int) (cover_size * ICON_SCALE);

		if (cover_size != last_cover_size || scale_factor != last_scale_factor) {
			cover_paintable = null;
			icon_paintable = null;
			update_style_classes ();
			try_load_cover = true;
		}

		if (!try_load_cover) {
			cover = cover_paintable;
			icon = icon_paintable;
			return;
		}

		var loader = Application.get_default ().get_cover_loader ();

		last_cover_size = cover_size;
		last_scale_factor = scale_factor;

		try_load_cover = false;
		loader.fetch_cover (game, scale_factor, cover_size, icon_size, (scale_factor, cover_size, cover_paintable, icon_size, icon_paintable) => {
			if (scale_factor != last_scale_factor || cover_size != last_cover_size) {
				this.cover_paintable = null;
				this.icon_paintable = null;

				try_load_cover = true;
			}
			else {
				if (cover_paintable != null)
					this.cover_paintable = cover_paintable;

				if (icon_paintable != null)
					this.icon_paintable = icon_paintable;
			}

			update_style_classes ();

			queue_draw ();
		});

		cover = cover_paintable;
		icon = icon_paintable;
	}

	private void draw_paintable (DrawingContext context, Gdk.Paintable paintable) {
		context.snapshot.save ();

		float w = paintable.get_intrinsic_width ();
		float h = paintable.get_intrinsic_height ();

		context.snapshot.scale (1.0f / scale_factor, 1.0f / scale_factor);
		context.snapshot.translate ({
			(context.width * scale_factor - w) / 2.0f,
			(context.height * scale_factor - h) / 2.0f,
		});

		paintable.snapshot (context.snapshot, w, h);
		context.snapshot.restore ();
	}
}
