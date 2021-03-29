// This file is part of GNOME Games. License: GPL-3.0+.

public class Games.GameCubePlatform : Platform {
	public GameCubePlatform (string id, string name, string mime_type, string prefix) {
		base (id, name, mime_type, prefix);
	}

	public override Type get_runner_type () {
		return typeof (GameCubeRunner);
	}
}
