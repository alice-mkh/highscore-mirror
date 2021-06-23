// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.MimeTypeTrackerUriQuery : Object, TrackerUriQuery {
	private string mime_type;

	public MimeTypeTrackerUriQuery (string mime_type) {
		this.mime_type = mime_type;
	}

	public string get_query () {
		return @"SELECT DISTINCT nie:url(?urn) WHERE { ?urn nie:mimeType \"$mime_type\" . }";
	}
}
