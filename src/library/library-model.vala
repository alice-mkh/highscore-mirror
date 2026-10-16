// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.LibraryModel : Object, ListModel {
    private ListStore games;

    construct {
        games = new ListStore (typeof (Game));
    }

    public Type get_item_type () {
        return typeof (Game);
    }

    public uint get_n_items () {
        return games.get_n_items ();
    }

    public Object? get_item (uint index) {
        return games.get_item (index);
    }

    public void set_games (ListStore games) {
        uint old_items = get_n_items ();
        uint new_items = games.get_n_items ();

        this.games = games;

        items_changed (0, old_items, new_items);
    }

    public bool find (Game game, out uint position) {
        return games.find (game, out position);
    }

    public bool find_with_equal_func (Object? item, EqualFunc<Object> equal_func, out uint position) {
        return games.find_with_equal_func (item, equal_func, out position);
    }

    public void remove (uint position) {
        games.remove (position);
    }

    public uint insert_sorted (Object item, CompareDataFunc<Object> compare_func) {
        uint ret = games.insert_sorted (item, compare_func);

        items_changed (ret, 0, 1);

        return ret;
    }
}
