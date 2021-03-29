// This file is part of GNOME Games. License: GPL-3.0+.

private class Games.Nintendo64Plugin : Object, Plugin {
	private const string MIME_TYPE = "application/x-n64-rom";
	private const string PLATFORM_ID = "Nintendo64";
	private const string PLATFORM_NAME = _("Nintendo 64");
	private const string PLATFORM_UID_PREFIX = "nintendo-64";

	private static Platform platform;

	static construct {
		platform = new Platform (PLATFORM_ID, PLATFORM_NAME, MIME_TYPE, PLATFORM_UID_PREFIX);
		platform.snapshot_type = typeof (Nintendo64Snapshot);
		platform.runner_type = typeof (Nintendo64Runner);
	}

	public Platform[] get_platforms () {
		return { platform };
	}

	public UriGameFactory[] get_uri_game_factories () {
		var game_uri_adapter = new RetroSimpleGameUriAdapter (platform);
		var factory = new GenericUriGameFactory (game_uri_adapter);
		factory.add_mime_type (MIME_TYPE);

		return { factory };
	}
}

[ModuleInit]
public Type register_games_plugin (TypeModule module) {
	return typeof (Games.Nintendo64Plugin);
}
