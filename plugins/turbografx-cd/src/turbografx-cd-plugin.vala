// This file is part of GNOME Games. License: GPL-3.0+.

private class Games.TurboGrafxCDPlugin : Object, Plugin {
	private const string PHONY_MIME_TYPE = "application/x-pc-engine-cd-rom";
	private const string CUE_MIME_TYPE = "application/x-cue";
	private const string PLATFORM_ID = "TurboGrafxCD";
	/* translators: known as "CD-ROM²" in eastern Asia and France */
	private const string PLATFORM_NAME = _("TurboGrafx-CD");
	private const string PLATFORM_UID_PREFIX = "pc-engine";

	private static Platform platform;

	static construct {
		string[] mime_types = { CUE_MIME_TYPE };
		platform = new Platform.with_mime_types (PLATFORM_ID, PLATFORM_NAME, mime_types, PHONY_MIME_TYPE, PLATFORM_UID_PREFIX);
		platform.parser_type = typeof (TurboGrafxCDParser);
	}

	public Platform[] get_platforms () {
		return { platform };
	}

	public UriGameFactory[] get_uri_game_factories () {
		var game_uri_adapter = new RetroSimpleGameUriAdapter (platform);
		var factory = new GenericUriGameFactory (game_uri_adapter);
		factory.add_mime_type (CUE_MIME_TYPE);

		return { factory };
	}
}

[ModuleInit]
public Type register_games_plugin (TypeModule module) {
	return typeof (Games.TurboGrafxCDPlugin);
}
