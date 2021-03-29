// This file is part of GNOME Games. License: GPL-3.0+.

private class Games.GameCubePlugin : Object, Plugin {
	private const string MIME_TYPE = "application/x-gamecube-rom";
	private const string PLATFORM_ID = "GameCube";
	private const string PLATFORM_NAME = _("Nintendo GameCube");
	private const string PLATFORM_UID_PREFIX = "game-cube";

	private static Platform platform;

	static construct {
		platform = new Platform (PLATFORM_ID, PLATFORM_NAME, MIME_TYPE, PLATFORM_UID_PREFIX);
		platform.runner_type = typeof (GameCubeRunner);
		platform.parser_type = typeof (GameCubeParser);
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
	return typeof (Games.GameCubePlugin);
}
