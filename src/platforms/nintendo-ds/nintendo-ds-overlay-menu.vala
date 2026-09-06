// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.NintendoDs.OverlayMenu : OverlayMenuAddin {
    public LayoutMode layout_mode { get; set; }
    public bool screen_gap { get; set; }
    public bool flipped { get; set; }
    public bool bottom_screen_left { get; set; }
    public bool show_bottom_screen { get; set; }
    public bool lid_closed { get; set; }

    private SimpleAction screen_gap_action;
    private SimpleAction flip_action;
    private SimpleAction swap_screens_action;
    private SimpleAction change_screen_action;
    private SimpleAction close_lid_action;

    public override string get_action_prefix () {
        return "ds";
    }

    construct {
        menu_model = ResourceUtils.load_menu (
            "/app/drey/Highscore/platforms/nintendo-ds/nintendo-ds-overlay-menu.ui"
        );

        add_action (new PropertyAction ("layout-mode", this, "layout-mode"));

        screen_gap_action = new SimpleAction.stateful ("screen-gap", null, screen_gap);
        screen_gap_action.change_state.connect (state => {
            screen_gap = state.get_boolean ();
        });
        notify["screen-gap"].connect (() => {
            screen_gap_action.set_state (screen_gap);
        });
        add_action (screen_gap_action);

        flip_action = new SimpleAction ("flip", null);
        flip_action.activate.connect (() => flipped = !flipped);
        add_action (flip_action);

        swap_screens_action = new SimpleAction ("swap-screens", null);
        swap_screens_action.activate.connect (() => {
            if (layout_mode == SIDE_BY_SIDE)
                bottom_screen_left = !bottom_screen_left;
            else
                show_bottom_screen = !show_bottom_screen;
        });
        add_action (swap_screens_action);

        change_screen_action = new SimpleAction ("change-screen", null);
        change_screen_action.activate.connect (() => {
            show_bottom_screen = !show_bottom_screen;
        });
        add_action (change_screen_action);

        close_lid_action = new SimpleAction ("close-lid", null);
        close_lid_action.activate.connect (() => {
            lid_closed = true;
            resume ();
        });
        add_action (close_lid_action);

        notify["layout-mode"].connect (update_actions);
        notify["lid-closed"].connect (update_actions);

        update_actions ();
    }

    private void update_actions () {
        screen_gap_action.set_enabled (layout_mode == VERTICAL || layout_mode == BOOK);
        flip_action.set_enabled (layout_mode == BOOK);
        swap_screens_action.set_enabled (
            layout_mode == SIDE_BY_SIDE || layout_mode == SEPARATE_WINDOWS
        );
        change_screen_action.set_enabled (layout_mode == SINGLE_SCREEN);
        close_lid_action.set_enabled (!lid_closed);
    }
}
