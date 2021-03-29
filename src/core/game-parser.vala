// This file is part of GNOME Games. License: GPL-3.0+.

public class Games.GameParser : Object {
	public Platform platform { get; construct; }
	public Uri uri { get; construct; }

	public GameParser (Platform platform, Uri uri) {
		Object (platform: platform, uri: uri);
	}

	public virtual void parse () throws Error {
	}

	public virtual string get_uid () throws Error {
		return Fingerprint.get_uid (uri, platform.get_uid_prefix ());
	}

	public virtual Title get_title () {
		return new FilenameTitle (uri);
	}

	public virtual Icon? get_icon () {
		return null;
	}
}
