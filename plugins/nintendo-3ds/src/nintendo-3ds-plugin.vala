// This file is part of GNOME Games. License: GPL-3.0+.

private class Games.Nintendo3DsPlugin : Object, Plugin {
	private const string 3DS_MIME_TYPE = "application/x-nintendo-3ds-rom";
	private const string 3DSX_MIME_TYPE = "application/x-nintendo-3ds-executable";
	private const string PLATFORM_ID = "Nintendo3DS";
	private const string PLATFORM_NAME = _("Nintendo 3DS");
	private const string PLATFORM_UID_PREFIX = "nintendo-3ds";
	private const string[] MIME_TYPES = { 3DS_MIME_TYPE, 3DSX_MIME_TYPE };

	private static Platform platform;

	static construct {
		platform = new Platform.with_mime_types (PLATFORM_ID, PLATFORM_NAME, MIME_TYPES, 3DS_MIME_TYPE, PLATFORM_UID_PREFIX);
		platform.runner_type = typeof (Nintendo3DsRunner);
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
	return typeof (Games.Nintendo3DsPlugin);
}
