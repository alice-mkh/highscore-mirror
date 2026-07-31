// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/properties/properties-dialog.ui")]
public class Highscore.PropertiesDialog : Adw.Dialog {
    public Game game { get; construct; }

    [GtkChild]
    private unowned Adw.NavigationView nav_view;

    private Adw.SpringAnimation height_animation;
    private int target_height;

    public PropertiesDialog (Game game) {
        Object (game: game);
    }

    construct {
        height_animation = new Adw.SpringAnimation (
            this, 0, 1,
            // Same as what AdwNavigationView is using
            new Adw.SpringParams (1, 1, 1000),
            new Adw.PropertyAnimationTarget (this, "content-height")
        );

        height_animation.done.connect (transition_done_cb);

        nav_view.push (new PropertiesMainPage (game));

        nav_view.notify["visible-page"].connect (resize);
    }

    public void resize () {
        int nat;
        nav_view.visible_page.measure (
            VERTICAL, nav_view.get_width (), null, out nat, null, null
        );

        target_height = nat;

        int max_height;
        WidgetUtils.get_max_dialog_size (this, null, out max_height);

        height_animation.pause ();
        height_animation.value_from = int.min (content_height, max_height);
        height_animation.value_to = int.min (target_height, max_height);
        height_animation.play ();
    }

    private void transition_done_cb () {
        content_height = target_height;
    }
}
