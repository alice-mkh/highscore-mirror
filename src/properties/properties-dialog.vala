// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/properties/properties-dialog.ui")]
public class Highscore.PropertiesDialog : Adw.Dialog {
    // Same as what AdwNavigationView is using
    private const double DEFAULT_STIFFNESS = 1000;
    private const double LOOSE_STIFFNESS = 400;

    public Game game { get; construct; }

    [GtkChild]
    private unowned Adw.NavigationView nav_view;

    private Adw.SpringAnimation width_animation;
    private Adw.SpringAnimation height_animation;
    private int target_width;
    private int target_height;

    private Adw.NavigationPage? page1;
    private Adw.NavigationPage? page2;

    public PropertiesDialog (Game game) {
        Object (game: game);
    }

    construct {
        var params = new Adw.SpringParams (1, 1, DEFAULT_STIFFNESS);

        width_animation = new Adw.SpringAnimation (
            this, 0, 1, params,
            new Adw.PropertyAnimationTarget (this, "content-width")
        );

        height_animation = new Adw.SpringAnimation (
            this, 0, 1, params,
            new Adw.PropertyAnimationTarget (this, "content-height")
        );

        width_animation.epsilon /= 10;
        height_animation.epsilon /= 10;

        width_animation.done.connect (width_transition_done_cb);
        height_animation.done.connect (height_transition_done_cb);

        var main = new PropertiesMainPage (game);
        var prefs = new PropertiesPreferencesPage (game);
        var controls = new PreferencesControlsPage (game);

        prefs.bind_property ("modified", main, "preferences-modified", SYNC_CREATE);
        controls.bind_property ("modified", main, "controls-modified", SYNC_CREATE);

        controls.layout_manager = new OverflowBinLayout () {
            xalign = 0.0f,
            yalign = 0.0f,
        };

        nav_view.add (main);
        nav_view.add (prefs);
        nav_view.add (controls);

        nav_view.pushed.connect (pushed_cb);
        nav_view.popped.connect (popped_cb);
    }

    private void get_page_dimensions (Adw.NavigationPage page, out int width, out int height) {
        if (page is PreferencesControlsPage) {
            width = 900;
            height = 700;
            return;
        }

        width = 400;

        page.measure (
            VERTICAL, nav_view.get_width (), null, out height, null, null
        );
    }

    private void setup_page_size (Adw.NavigationPage page) {
        if (page.layout_manager is OverflowBinLayout) {
            int width, height;
            get_page_dimensions (page, out width, out height);

            int max_width, max_height;
            WidgetUtils.get_max_dialog_size (this, out max_width, out max_height);

            var layout = page.layout_manager as OverflowBinLayout;

            layout.target_width = int.min (width, max_width);
            layout.target_height = int.min (height, max_height);

            layout.xalign = WidgetUtils.get_reduce_motion (this) ? 0.5f : 0.0f;
        }
    }

    private void popped_cb (Adw.NavigationPage page) {
        page1 = page;
        setup_page_size (page1);

        page2 = nav_view.visible_page;
        setup_page_size (page2);

        resize ();
    }

    private void pushed_cb () {
        page1 = nav_view.visible_page;
        setup_page_size (page1);

        resize ();
    }

    public void resize () {
        var page = nav_view.visible_page;

        get_page_dimensions (page, out target_width, out target_height);

        int max_width, max_height;
        WidgetUtils.get_max_dialog_size (this, out max_width, out max_height);

        if (target_width != content_width) {
            width_animation.spring_params = new Adw.SpringParams (
                1, 1, target_width > 400 ? LOOSE_STIFFNESS : DEFAULT_STIFFNESS
            );

            width_animation.pause ();
            width_animation.value_from = int.min (content_width, max_width);
            width_animation.value_to = int.min (target_width, max_width);
            width_animation.play ();
        }

        if (target_height != content_height) {
            height_animation.pause ();
            height_animation.value_from = int.min (content_height, max_height);
            height_animation.value_to = int.min (target_height, max_height);
            height_animation.play ();
        }
    }

    private void reset_pages () {
        if (page1 != null) {
            var layout = page1.layout_manager as OverflowBinLayout;
            layout.target_width = -1;
        }

        if (page2 != null) {
            var layout = page2.layout_manager as OverflowBinLayout;
            layout.target_width = -1;
        }

        page1 = null;
        page2 = null;
    }

    private void width_transition_done_cb () {
        content_width = target_width;

        reset_pages ();
    }

    private void height_transition_done_cb () {
        content_height = target_height;

        reset_pages ();
    }
}
