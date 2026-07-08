// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/properties/properties-dialog.ui")]
public class Highscore.PropertiesDialog : Adw.Dialog {
    public Game game { get; construct; }

    private Adw.SpringAnimation width_animation;
    private Adw.SpringAnimation height_animation;

    [GtkChild]
    private unowned Adw.NavigationView nav_view;

    public PropertiesDialog (Game game) {
        Object (game: game);
    }

    construct {
        nav_view.push (new PropertiesMainPage (game));

        // Same as what AdwNavigationView is using
        var params = new Adw.SpringParams (1, 1, 1000);

        width_animation = new Adw.SpringAnimation (
            this, 0, 1, params,
            new Adw.PropertyAnimationTarget (this, "content-width")
        );
        height_animation = new Adw.SpringAnimation (
            this, 0, 1, params,
            new Adw.PropertyAnimationTarget (this, "content-height")
        );

        nav_view.notify["visible-page"].connect (animate_reset_size);
    }

    public void animate_to_size (int width, int height) {
        width_animation.pause ();
        height_animation.pause ();

        width_animation.value_from = content_width;
        height_animation.value_from = content_height;

        width_animation.value_to = width;
        height_animation.value_to = height;

        width_animation.play ();
        height_animation.play ();
    }

    public void animate_reset_size () {
        if (nav_view.visible_page == null)
            return;

        int nat;
        nav_view.visible_page.measure (
            VERTICAL, nav_view.get_width (), null, out nat, null, null
        );

        animate_to_size (content_width, nat);
    }
}
