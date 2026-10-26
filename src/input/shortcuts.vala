// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Shortcuts {
    public void add_shortcuts (Controller controller) {
        var shortcut = new ButtonControl ("restart", _("Restart"));
        shortcut.activate.connect (restart_cb);
        controller.add_control ("shortcuts", shortcut);

        shortcut = new ButtonControl ("save", _("Quick Save"));
        shortcut.activate.connect (save_cb);
        controller.add_control ("shortcuts", shortcut);

        shortcut = new ButtonControl ("load", _("Quick Load"));
        shortcut.activate.connect (load_cb);
        controller.add_control ("shortcuts", shortcut);

        shortcut = new ButtonControl ("undo", _("Undo Load / Restart"));
        shortcut.activate.connect (undo_cb);
        controller.add_control ("shortcuts", shortcut);

        shortcut = new ButtonControl ("fast-forward", _("Fast Forward"));
        shortcut.activate.connect (fast_forward_cb);
        controller.add_control ("shortcuts", shortcut);

        shortcut = new ButtonControl ("slow-motion", _("Slow Motion"));
        shortcut.activate.connect (slow_motion_cb);
        controller.add_control ("shortcuts", shortcut);

        shortcut = new ButtonControl ("screenshot", _("Screenshot"));
        shortcut.activate.connect (screenshot_cb);
        controller.add_control ("shortcuts", shortcut);

        var section = controller.get_section ("shortcuts");

        section.title = _("Shortcuts");
    }

    private void restart_cb (Control control, bool pressed) {
        var runner = control.section.controller.runner;

        if (pressed && runner != null && runner.running && !runner.paused)
            runner.restart ();
    }

    private void save_cb (Control control, bool pressed) {
        var runner = control.section.controller.runner;

        if (pressed && runner != null && runner.running && !runner.paused)
            runner.quick_save ();
    }

    private void load_cb (Control control, bool pressed) {
        var runner = control.section.controller.runner;

        if (pressed && runner != null && runner.running && !runner.paused)
            runner.quick_load ();
    }

    private void undo_cb (Control control, bool pressed) {
        var runner = control.section.controller.runner;

        if (pressed && runner != null && runner.running && !runner.paused)
            runner.undo ();
    }

    private void fast_forward_cb (Control control, bool pressed) {
        var runner = control.section.controller.runner;

        if (runner != null && runner.running && !runner.paused)
            runner.fast_forward = pressed;
    }

    private void slow_motion_cb (Control control, bool pressed) {
        var runner = control.section.controller.runner;

        if (runner != null && runner.running && !runner.paused)
            runner.slow_motion = pressed;
    }

    private void screenshot_cb (Control control, bool pressed) {
        var runner = control.section.controller.runner;

        if (pressed && runner != null && runner.running && !runner.paused)
            runner.screenshot ();
    }
}
