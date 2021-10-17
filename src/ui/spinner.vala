// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Spinner : Adw.Bin {
	public bool spinning { get; set; }

	private Gtk.Spinner spinner;

	construct {
		spinner = new Gtk.Spinner ();
		child = spinner;

		notify["spinning"].connect (() => {
			if (get_mapped ())
				spinner.spinning = spinning;
		});
	}

	protected override void map () {
		base.map ();

		spinner.spinning = spinning;
	}

	protected override void unmap () {
		spinner.spinning = false;

		base.unmap ();
	}
}
