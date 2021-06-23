// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.TrackerUriSource : Object, UriSource {
	private Tracker.Sparql.Connection connection { get; private set; }
	private TrackerUriQuery[] queries;

	public TrackerUriSource (Tracker.Sparql.Connection connection) {
		this.connection = connection;
	}

	construct {
		queries = {};
	}

	public void add_query (TrackerUriQuery query) {
		queries += query;
	}

	public UriIterator iterator () {
		return new TrackerUriIterator (connection, queries);
	}
}
