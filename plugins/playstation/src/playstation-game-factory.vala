// This file is part of GNOME Games. License: GPL-3.0+.

public class Games.PlayStationGameFactory : Object, UriGameFactory {
	private HashTable<string, Media> media_for_disc_id;
	private HashTable<Uri, Game> game_for_uri;
	private HashTable<string, Game> game_for_disc_set_id;
	private GenericSet<Game> games;
	private Platform platform;
	private unowned GameCallback game_added_callback;

	public PlayStationGameFactory (Platform platform) {
		media_for_disc_id = new HashTable<string, Media> (str_hash, str_equal);
		game_for_uri = new HashTable<Uri, Game> (Uri.hash, Uri.equal);
		game_for_disc_set_id = new HashTable<string, Game> (GLib.str_hash, GLib.str_equal);
		games = new GenericSet<Game> (direct_hash, direct_equal);
		this.platform = platform;
	}

	public string[] get_mime_types () {
		return platform.get_mime_types ();
	}

	public Game? query_game_for_uri (Uri uri) {
		if (game_for_uri.contains (uri))
			return game_for_uri[uri];

		return null;
	}

	public void add_uri (Uri uri) {
		try {
			add_uri_with_error (uri);
		}
		catch (Error e) {
			debug (e.message);
		}
	}

	// TODO support unknown games (not in DB)
	private void add_uri_with_error (Uri uri) throws Error {
		if (game_for_uri.contains (uri))
			return;

		var parser = Object.new (platform.parser_type, platform: platform, uri: uri) as GameParser;
		parser.parse ();

		var disc_id = parser.get_media_id ();
		var disc_set_id = parser.get_media_set_id ();

		return_if_fail (media_for_disc_id.contains (disc_id) == game_for_disc_set_id.contains (disc_set_id));

		// Check whether we already have a media and by extension a media set
		// and a game for this disc ID. If such a case, simply add the new URI.
		if (media_for_disc_id.contains (disc_id)) {
			var media = media_for_disc_id.lookup (disc_id);
			media.add_uri (uri);
			game_for_uri[uri] = game_for_disc_set_id[disc_set_id];

			try_add_game (game_for_uri[uri]);

			return;
		}

		// A game correspond to this URI but we don't have it yet: create it.

		var media_set = parser.create_media_set ();
		var game = create_game (media_set, uri);

		// Creating the Medias, MediaSet and Game worked, we can save them.

		media_set.foreach_media (media => {
			media_for_disc_id[media.id] = media;
		});

		game_for_uri[uri] = game;
		game_for_disc_set_id[disc_set_id] = game;
		games.add (game);

		try_add_game (game);
	}

	private void try_add_game (Game game) {
		if (game_added_callback == null)
			return;

		var is_complete = true;
		game.media_set.foreach_media (media => {
			is_complete &= (media.get_uris ().length != 0);
		});

		if (!is_complete)
			return;

		game_added_callback (game);
	}

	public void foreach_game (GameCallback game_callback) {
		games.foreach ((game) => game_callback (game));
	}

	private Game create_game (MediaSet media_set, Uri uri) throws Error {
		var prefix = platform.get_uid_prefix ();
		var media_set_id = media_set.id;
		var uid_string = @"$prefix-$media_set_id".down ();

		var uid = new Uid (uid_string);
		var title = new CompositeTitle ({
			media_set.title,
			new FilenameTitle (uri)
		});
		var media = new GriloMedia (title, platform.get_presentation_mime_type ());
		var cover = new CompositeCover ({
			new LocalCover (uri),
			new GriloCover (media, uid)});

		var game = new Game (uid, uri, title, platform);
		game.set_cover (cover);
		game.media_set = media_set;

		return game;
	}

	public void set_game_added_callback (GameCallback game_callback) {
		game_added_callback = game_callback;
	}
}
