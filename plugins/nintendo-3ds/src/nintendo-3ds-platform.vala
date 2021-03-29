// This file is part of GNOME Games. License: GPL-3.0+.

public class Games.Nintendo3DsPlatform : Platform {
	public Nintendo3DsPlatform (string id, string name, string[] mime_types, string prefix) {
		base (id, name, mime_types, prefix);
	}

	public override Type get_runner_type () {
		return typeof (Nintendo3DsRunner);
	}
}
