// This file is part of GNOME Games. License: GPL-3.0+.

public class Games.Nintendo3DsPlatform : Platform {
	public Nintendo3DsPlatform (string id, string name, string[] mime_types, string grilo_mime_type, string prefix) {
		base.with_mime_types (id, name, mime_types, grilo_mime_type, prefix);
	}

	public override Type get_runner_type () {
		return typeof (Nintendo3DsRunner);
	}
}
