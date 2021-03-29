// This file is part of GNOME Games. License: GPL-3.0+.

private class Games.DreamcastPlugin : Object, Plugin {
	private const string GDI_MIME_TYPE = "application/x-gd-rom-cue";
	private const string CDI_MIME_TYPE = "application/x-discjuggler-cd-image";
	private const string DREAMCAST_MIME_TYPE = "application/x-dreamcast-rom";
	private const string PLATFORM_ID = "Dreamcast";
	private const string PLATFORM_NAME = _("Dreamcast");
	private const string PLATFORM_UID_PREFIX = "dreamcast";
	private const string[] MIME_TYPES = { GDI_MIME_TYPE, CDI_MIME_TYPE };

	private static Platform platform;

	static construct {
		platform = new Platform.with_mime_types (PLATFORM_ID, PLATFORM_NAME, MIME_TYPES, DREAMCAST_MIME_TYPE, PLATFORM_UID_PREFIX);
		platform.parser_type = typeof (DreamcastParser);
	}

	public Platform[] get_platforms () {
		return { platform };
	}

	public UriGameFactory[] get_uri_game_factories () {
		var factory = new GenericUriGameFactory (platform);

		return { factory };
	}
}

[ModuleInit]
public Type register_games_plugin (TypeModule module) {
	return typeof (Games.DreamcastPlugin);
}
