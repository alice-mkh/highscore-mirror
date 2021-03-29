// This file is part of GNOME Games. License: GPL-3.0+.

public class Games.RetroRunnerFactory : Object, RunnerFactory {
	private Platform platform;
	private Type<Runner> type;

	public RetroRunnerFactory (Platform platform, Type<Runner> type = typeof (Runner)) {
		this.platform = platform;
		this.type = type;
	}

	public override Platform[] get_platforms () {
		return { platform };
	}

	public Runner? create_runner (Game game) throws Error {
		var core_source = new RetroCoreSource (platform);

		return Object.new (type, game: game, core_source: core_source) as Runner;
	}
}
