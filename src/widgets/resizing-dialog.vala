// This file is part of Highscore. License: GPL-3.0-or-later

public abstract class Highscore.ResizingDialog : Adw.Dialog {
    private Adw.NavigationView nav_view;
    private Adw.SpringAnimation width_animation;
    private Adw.SpringAnimation height_animation;

    construct {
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
    }

    public override void constructed () {
        base.constructed ();

        nav_view = get_nav_view ();
        nav_view.notify["visible-page"].connect (resize);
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

    public abstract Adw.NavigationView get_nav_view ();

    public void resize () {
        int nat;
        nav_view.visible_page.measure (
            VERTICAL, nav_view.get_width (), null, out nat, null, null
        );

        animate_to_size (content_width, nat);
    }
}
