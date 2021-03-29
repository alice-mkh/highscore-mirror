// This file is part of GNOME Games. License: GPL-3.0+.

private class Games.MsDosRunner : Runner {
	public MsDosRunner (Game game, RetroCoreSource source) {
		base (game, source);
	}

	construct {
		input_capabilities = new GenericInputCapabilities (true, false);
	}
}
