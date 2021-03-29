// This file is part of GNOME Games. License: GPL-3.0+.

public class Games.GenericUriGameFactory : Object, UriGameFactory {
	private Platform platform;
	private HashTable<Uri, Game> game_for_uri;
	private unowned GameCallback game_added_callback;

	public GenericUriGameFactory (Platform platform) {
		this.platform = platform;
		game_for_uri = new HashTable<Uri, Game> (Uri.hash, Uri.equal);
	}

	public string[] get_mime_types () {
		return platform.get_mime_types ();
	}

	public void add_uri (Uri uri) {
		if (game_for_uri.contains (uri))
			return;

		try {
			var game = get_game_for_uri (uri);
			game_for_uri[uri] = game;

			if (game_added_callback != null)
				game_added_callback (game);
		}
		catch (Error e) {
			debug (e.message);
		}
	}

	public Game? query_game_for_uri (Uri uri) {
		if (game_for_uri.contains (uri))
			return game_for_uri[uri];

		return null;
	}

	public void foreach_game (GameCallback game_callback) {
		var games = game_for_uri.get_values ();
		foreach (var game in games)
			game_callback (game);
	}

	public void set_game_added_callback (GameCallback game_callback) {
		game_added_callback = game_callback;
	}

	private Game get_game_for_uri (Uri uri) throws Error {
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
