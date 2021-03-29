// This file is part of GNOME Games. License: GPL-3.0+.

public class Games.NintendoDsPlatform : Platform {
	public NintendoDsPlatform (string id, string name, string[] mime_types, string prefix) {
		base (id, name, mime_types, prefix);
	}

	public override Type get_snapshot_type () {
		return typeof (NintendoDsSnapshot);
	}

	public override Type get_runner_type () {
		return typeof (NintendoDsRunner);
	}
}
