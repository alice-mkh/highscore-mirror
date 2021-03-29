// This file is part of GNOME Games. License: GPL-3.0+.

private class Games.RetroSimpleGameUriAdapter : GameUriAdapter, Object {
	private Platform platform;

	public RetroSimpleGameUriAdapter (Platform platform) {
		this.platform = platform;
	}

	public Game game_for_uri (Uri uri) throws Error {
		var uid = new Uid (Fingerprint.get_uid (uri, platform.get_uid_prefix ()));
		var title = new FilenameTitle (uri);
		var media = new GriloMedia (title, platform.get_presentation_mime_type ());
		var cover = new CompositeCover ({
			new LocalCover (uri),
			new GriloCover (media, uid)});

		var game = new Game (uid, uri, title, platform);
		game.set_cover (cover);

		return game;
	}
}
