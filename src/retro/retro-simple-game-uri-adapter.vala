// This file is part of GNOME Games. License: GPL-3.0+.

public class Games.RetroSimpleGameUriAdapter : GameUriAdapter, Object {
	private Platform platform;

	public RetroSimpleGameUriAdapter (Platform platform) {
		this.platform = platform;
	}

	public Game game_for_uri (Uri uri) throws Error {
		var parser = Object.new (platform.parser_type, platform: platform, uri: uri) as GameParser;

		parser.parse ();

		var uid = new Uid (parser.get_uid ());
		var title = parser.get_title ();
		var media = new GriloMedia (title, platform.get_presentation_mime_type ());
		var cover = new CompositeCover ({
			new LocalCover (uri),
			new GriloCover (media, uid)});
		var icon = parser.get_icon ();

		var game = new Game (uid, uri, title, platform);
		game.set_cover (cover);
		if (icon != null)
			game.set_icon (icon);

		return game;
	}
}
