// This file is part of GNOME Games. License: GPL-3.0+.

private class Games.WiiPlugin : Object, Plugin {
	private const string MIME_TYPE = "application/x-wii-rom";
	private const string PLATFORM_ID = "Wii";
	private const string PLATFORM_NAME = _("Wii");
	private const string PLATFORM_UID_PREFIX = "wii";

	private static Platform platform;

	static construct {
		platform = new Platform (PLATFORM_ID, PLATFORM_NAME, MIME_TYPE, PLATFORM_UID_PREFIX);
		platform.parser_type = typeof (WiiParser);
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
	return typeof (Games.WiiPlugin);
}
