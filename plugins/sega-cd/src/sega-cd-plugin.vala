// This file is part of GNOME Games. License: GPL-3.0+.

private class Games.SegaCDPlugin : Object, Plugin {
	private const string 32X_MIME_TYPE = "application/x-genesis-32x-rom";

	private const string SEGA_CD_UID_PREFIX = "mega-cd";
	private const string SEGA_CD_32X_UID_PREFIX = "mega-cd";
	private const string CUE_MIME_TYPE = "application/x-cue";
	private const string SEGA_CD_MIME_TYPE = "application/x-sega-cd-rom";
	private const string SEGA_CD_PLATFORM_ID = "SegaCD";
	private const string SEGA_CD_32X_PLATFORM_ID = "SegaCD32X";
	/* translators: known as "Mega-CD" in most of the world */
	private const string SEGA_CD_PLATFORM_NAME = _("Sega CD");
	/* translators: known as "Mega-CD 32X" in most of the world */
	private const string SEGA_CD_32X_PLATFORM_NAME = _("Sega CD 32X");

	private static Platform platform_sega_cd;
	private static Platform platform_sega_cd_32x;

	static construct {
		string[] mime_types = { CUE_MIME_TYPE, SEGA_CD_MIME_TYPE };
		platform_sega_cd = new Platform.with_mime_types (SEGA_CD_PLATFORM_ID, SEGA_CD_PLATFORM_NAME, mime_types, SEGA_CD_MIME_TYPE, SEGA_CD_UID_PREFIX);
		platform_sega_cd.parser_type = typeof (SegaCDParser);

		string[] mime_types_32x = { CUE_MIME_TYPE, SEGA_CD_MIME_TYPE, 32X_MIME_TYPE };
		platform_sega_cd_32x = new Platform.with_mime_types (SEGA_CD_32X_PLATFORM_ID, SEGA_CD_32X_PLATFORM_NAME, mime_types_32x, SEGA_CD_MIME_TYPE, SEGA_CD_32X_UID_PREFIX);
		platform_sega_cd_32x.parser_type = typeof (SegaCDParser);
	}

	public Platform[] get_platforms () {
		return { platform_sega_cd, platform_sega_cd_32x };
	}

	public UriGameFactory[] get_uri_game_factories () {
		var sega_cd_adapter = new RetroSimpleGameUriAdapter (platform_sega_cd);
		var sega_cd_factory = new GenericUriGameFactory (sega_cd_adapter);
		sega_cd_factory.add_mime_type (CUE_MIME_TYPE);
		sega_cd_factory.add_mime_type (SEGA_CD_MIME_TYPE);

		var sega_cd_32x_adapter = new RetroSimpleGameUriAdapter (platform_sega_cd_32x);
		var sega_cd_32x_factory = new GenericUriGameFactory (sega_cd_32x_adapter);
		sega_cd_32x_factory.add_mime_type (CUE_MIME_TYPE);
		sega_cd_32x_factory.add_mime_type (SEGA_CD_MIME_TYPE);
		sega_cd_32x_factory.add_mime_type (32X_MIME_TYPE);

		return { sega_cd_factory, sega_cd_32x_factory };
	}
}

[ModuleInit]
public Type register_games_plugin (TypeModule module) {
	return typeof (Games.SegaCDPlugin);
}
