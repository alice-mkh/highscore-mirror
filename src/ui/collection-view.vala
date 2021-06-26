// This file is part of Highscore. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/World/Highscore/ui/collection-view.ui")]
private class Highscore.CollectionView : Gtk.Box, UiView {
	private const string CONTRIBUTE_URI = "https://wiki.gnome.org/Apps/Games/Contribute";

	public signal void game_activated (Game game);

	[GtkChild]
	private unowned Gtk.Stack collections_stack;
	[GtkChild]
	private unowned Gtk.Stack header_bar_stack;
	[GtkChild]
	private unowned Adw.HeaderBar header_bar;
	[GtkChild]
	private unowned Gtk.HeaderBar selection_mode_header_bar;
	[GtkChild]
	private unowned Adw.ViewSwitcherTitle view_switcher_title;
	[GtkChild]
	private unowned ErrorInfoBar error_info_bar;
	[GtkChild]
	private unowned SearchBar search_bar;
	[GtkChild]
	private unowned Adw.StatusPage empty_collection;
	[GtkChild]
	private unowned Adw.StatusPage empty_search;
	[GtkChild]
	private unowned Gtk.StackPage games_stack_page;
	[GtkChild]
	private unowned GamesPage games_page;
	[GtkChild]
	private unowned PlatformsPage platforms_page;
	[GtkChild]
	private unowned CollectionsPage collections_page;
	[GtkChild]
	private unowned Gtk.HeaderBar collection_subpage_header_bar;
	[GtkChild]
	private unowned SelectionActionBar selection_action_bar;
	[GtkChild]
	private unowned Gtk.Stack empty_stack;
	[GtkChild]
	private unowned Gtk.Stack viewstack;
	[GtkChild]
	private unowned Adw.ViewSwitcherBar view_switcher_bar;
	[GtkChild]
	private unowned UndoNotification undo_notification;
	[GtkChild]
	private unowned Gtk.Entry collection_rename_entry;
	[GtkChild]
	private unowned Gtk.Popover rename_popover;
	[GtkChild]
	private unowned Gtk.Label collection_rename_error_label;
	[GtkChild]
	private unowned Gtk.MenuButton selection_mode_menu_button;

	private bool _is_view_active;
	public bool is_view_active {
		get { return _is_view_active; }
		set {
			if (is_view_active == value)
				return;

			_is_view_active = value;

			if (!is_view_active)
				search_mode = false;

			konami_code.reset ();
		}
	}

	private bool _is_empty_collection;
	public bool is_empty_collection {
		get { return _is_empty_collection; }
		set {
			_is_empty_collection = value;

			if (_is_empty_collection)
				empty_stack.visible_child = empty_collection;
			else
				empty_stack.visible_child = viewstack;
		}
	}

	public string[] filtering_terms;
	public string filtering_text {
		 set {
			if (value == null)
				filtering_terms = null;
			else
				filtering_terms = value.split (" ");

			update_search_filters ();
		}
	}

	public Gtk.Window window { get; construct; }

	private GameModel _game_model;
	public GameModel game_model {
		get { return _game_model; }
		set {
			_game_model = value;

			games_page.game_model = game_model;
			platforms_page.game_model = game_model;

			is_empty_collection = game_model.get_n_items () == 0;
			game_model.items_changed.connect (() => {
				is_empty_collection = game_model.get_n_items () == 0;
			});
		}
	}

	public CollectionModel collection_model {
		get { return collections_page.collection_model; }
		set {
			collections_page.collection_model = value;
		}
	}

	public bool loading_notification { get; set; }
	public bool search_mode { get; set; }

	public bool is_folded { get; set; }
	public bool is_showing_bottom_bar { get; set; }
	public bool is_selection_mode { get; set; }
	public bool is_collection_rename_valid { get; set; }
	public bool show_game_actions { get; set; }
	public bool show_remove_action_button { get; set; }
	public bool is_add_available { get; set; }
	public bool is_sidebar_available { get; set; }

	private CollectionManager collection_manager;
	private KonamiCode konami_code;

	private Binding title_binding;

	construct {
		collection_manager = Application.get_default ().get_collection_manager ();
		collection_manager.collection_empty_changed.connect (() => {
			collections_page.invalidate_filter ();
		});

		undo_notification.undo.connect (collections_page.undo_remove_collection);
		undo_notification.closed.connect (collections_page.finalize_collection_removal);

		var icon_name = Config.APPLICATION_ID + "-symbolic";
		games_stack_page.icon_name = icon_name;
		empty_collection.icon_name = icon_name;

		konami_code = new KonamiCode (window);
		konami_code.code_performed.connect (on_konami_code_performed);

		update_add_game_availablity ();
		update_available_selection_actions ();
	}

	static construct {
		typeof (PopoverBin).ensure ();

		install_property_action ("view.search", "search-mode");

		install_action ("view.select-all", null, widget => {
			var self = widget as CollectionView;

			self.select_all ();
		});

		install_action ("view.select-none", null, widget => {
			var self = widget as CollectionView;

			self.select_none ();
		});

		install_action ("view.toggle-select", null, widget => {
			var self = widget as CollectionView;

			self.toggle_select ();
		});

		install_action ("view.favorite", null, widget => {
			var self = widget as CollectionView;

			self.do_favorite ();
		});

		install_action ("view.add-to-collection", null, widget => {
			var self = widget as CollectionView;

			self.add_to_collection ();
		});

		install_action ("view.remove-from-collection", null, widget => {
			var self = widget as CollectionView;

			self.remove_from_collection ();
		});

		install_action ("view.remove-collection", null, widget => {
			var self = widget as CollectionView;

			self.remove_collection ();
		});

		install_action ("view.rename-collection", null, widget => {
			var self = widget as CollectionView;

			self.rename_collection ();
		});

		add_binding_action (Gdk.Key.question, Gdk.ModifierType.CONTROL_MASK,
		                    "win.show-help-overlay", null);
		add_binding_action (Gdk.Key.f, Gdk.ModifierType.CONTROL_MASK,
		                    "view.search", null);
		add_binding_action (Gdk.Key.Menu, 0,
		                    "view.toggle-select", null);
		add_binding_action (Gdk.Key.F10, Gdk.ModifierType.SHIFT_MASK,
		                    "view.toggle-select", null);

		add_binding (Gdk.Key.Left, Gdk.ModifierType.ALT_MASK, widget => {
			var self = widget as CollectionView;

			if (self.get_direction () == Gtk.TextDirection.RTL || self.is_selection_mode)
				return Gdk.EVENT_PROPAGATE;

			return self.collections_page.exit_subpage ();
		}, null);

		add_binding (Gdk.Key.Right, Gdk.ModifierType.ALT_MASK, widget => {
			var self = widget as CollectionView;

			if (self.get_direction () == Gtk.TextDirection.LTR || self.is_selection_mode)
				return Gdk.EVENT_PROPAGATE;

			return self.collections_page.exit_subpage ();
		}, null);

		add_binding (Gdk.Key.Escape, 0, widget => {
			var self = widget as CollectionView;

			if (self.is_selection_mode) {
				self.toggle_select ();

				return Gdk.EVENT_STOP;
			}

			return Gdk.EVENT_PROPAGATE;
		}, null);
	}

	protected override void dispose () {
		collections_page.finalize_collection_removal ();

		base.dispose ();
	}

	public void show_error (string error_message) {
		error_info_bar.show_error (error_message);
	}

	public bool on_button_pressed (uint button) {
		return false;
	}

	public bool on_key_pressed (uint keyval, uint keycode, Gdk.ModifierType state) {
		return false;
	}

	public bool gamepad_button_press_event (Manette.Event event) {
		if (!window.is_active)
			return false;

		if (!get_mapped ())
			return false;

		uint16 button;
		if (!event.get_button (out button))
			return false;

		if (is_empty_collection)
			return false;

		switch (button) {
		case EventCode.BTN_TL:
			if (is_selection_mode || collections_page.is_subpage_open)
				return true;

			var prev_sibling = viewstack.visible_child.get_prev_sibling ();

			if (prev_sibling != null)
				viewstack.visible_child = prev_sibling;

			return true;
		case EventCode.BTN_TR:
			if (is_selection_mode || collections_page.is_subpage_open)
				return true;

			var next_sibling = viewstack.visible_child.get_next_sibling ();

			if (next_sibling != null)
				viewstack.visible_child = next_sibling;

			return true;
		default:
			if (viewstack.visible_child == platforms_page)
				return platforms_page.gamepad_button_press_event (event);
			else if (viewstack.visible_child == games_page)
				return games_page.gamepad_button_press_event (event);
			else
				return collections_page.gamepad_button_press_event (event);
		}
	}

	public bool gamepad_button_release_event (Manette.Event event) {
		if (!window.is_active)
			return false;

		if (!get_mapped ())
			return false;

		if (viewstack.visible_child == platforms_page)
			return platforms_page.gamepad_button_release_event (event);
		else if (viewstack.visible_child == games_page)
			return games_page.gamepad_button_release_event (event);
		else
			return collections_page.gamepad_button_release_event (event);
	}

	public bool gamepad_absolute_axis_event (Manette.Event event) {
		if (!window.is_active)
			return false;

		if (!get_mapped ())
			return false;

		if (viewstack.visible_child == platforms_page)
			return platforms_page.gamepad_absolute_axis_event (event);
		else if (viewstack.visible_child == games_page)
			return games_page.gamepad_absolute_axis_event (event);
		else
			return collections_page.gamepad_absolute_axis_event (event);
	}

	private void on_konami_code_performed () {
		if (!is_view_active)
			return;

		Gtk.show_uri (window, CONTRIBUTE_URI, Gdk.CURRENT_TIME);
	}

	public void run_search (string query) {
		search_mode = true;
		search_bar.run_search (query);
	}

	private void select_none () {
		platforms_page.select_none ();
		games_page.select_none ();
		collections_page.select_none ();

		on_selected_items_changed ();
	}

	private void select_all () {
		if (viewstack.visible_child == platforms_page)
			platforms_page.select_all ();
		else if (viewstack.visible_child == games_page)
			games_page.select_all ();
		else
			collections_page.select_all ();

		on_selected_items_changed ();
	}

	private void toggle_select () {
		is_selection_mode = !is_selection_mode;
	}

	private Game[] get_currently_selected_games () {
		Game[] games;

		if (viewstack.visible_child == games_page)
			games = games_page.get_selected_games ();
		else if (viewstack.visible_child == platforms_page)
			games = platforms_page.get_selected_games ();
		else
			games = collections_page.get_selected_games ();

		return games;
	}

	private void add_to_collection () {
		// Finalize any pending removal of collection and dismiss undo notification if shown.
		collections_page.finalize_collection_removal ();

		var current_collection = !collections_page.is_subpage_open ? null :
		                         collections_page.current_collection;
		var dialog = new CollectionActionWindow (false, current_collection);
		dialog.collection_model = collection_model;
		dialog.transient_for = get_root () as ApplicationWindow;
		dialog.modal = true;
		dialog.visible = true;

		dialog.confirmed.connect ((collections) => {
			var games = get_currently_selected_games ();
			foreach (var collection in collections)
				collection.add_games (games);

			select_none ();
		});
	}

	private void do_favorite () {
		collection_manager.toggle_favorite (get_currently_selected_games ());

		if (viewstack.visible_child == collections_page &&
		    collections_page.is_subpage_open &&
		    collections_page.current_collection.get_id () == "Favorites") {
			collections_page.update_is_collection_empty ();
			select_none ();
			toggle_select ();
			return;
		}

		on_selected_items_changed ();
	}

	public void remove_collection () {
		if (viewstack.visible_child != collections_page)
			return;

		if (collections_page.is_subpage_open && collections_page.is_showing_user_collection)
			collections_page.remove_current_user_collection ();
		else
			collections_page.remove_currently_selected_user_collections ();

		undo_notification.show_notification ();
		is_selection_mode = false;
	}

	public void rename_collection () {
		assert (collections_page.current_collection is UserCollection);
		collection_rename_entry.text = collections_page.collection_title;
		rename_popover.popup ();
		collection_rename_entry.grab_focus ();
	}

	private void remove_from_collection () {
		if (!collections_page.is_subpage_open || collections_page.current_collection == null)
			return;

		var games = get_currently_selected_games ();
		collections_page.current_collection.remove_games (games);
		collections_page.update_is_collection_empty ();
		select_none ();
	}

	private void update_available_selection_actions () {
		show_game_actions = viewstack.visible_child != collections_page ||
		                    collections_page.is_subpage_open;

		show_remove_action_button = viewstack.visible_child == collections_page &&
		                            !collections_page.is_subpage_open;
	}

	private void update_add_game_availablity () {
		is_add_available = viewstack.visible_child != collections_page;
	}

	private void update_search_filters () {
		if (viewstack.visible_child == games_page)
			games_page.set_filter (filtering_terms);
		else if (viewstack.visible_child == platforms_page)
			platforms_page.set_filter (filtering_terms);
		else
			collections_page.set_filter (filtering_terms);
	}

	[GtkCallback]
	private void on_collection_subpage_opened () {
		update_bottom_bar ();
		update_available_selection_actions ();
		update_search ();
		search_mode = false;

		if (collections_page.is_subpage_open)
			collections_stack.visible_child = collection_subpage_header_bar;
		else
			collections_stack.visible_child = header_bar;
	}

	[GtkCallback]
	private void update_collection_name_validity () {
		var name = collection_rename_entry.text.strip ();

		if (name == collections_page.collection_title) {
			is_collection_rename_valid = true;
			collection_rename_error_label.label = "";
		}
		else if (name == "") {
			is_collection_rename_valid = false;
			collection_rename_error_label.label = _("Collection name cannot be empty");
		}
		else if (collection_manager.does_collection_title_exist (name)) {
			is_collection_rename_valid = false;
			collection_rename_error_label.label = _("A collection with this name already exists");
		}
		else {
			is_collection_rename_valid = true;
			collection_rename_error_label.label = "";
		}

		if (is_collection_rename_valid)
			collection_rename_entry.remove_css_class ("error");
		else
			collection_rename_entry.add_css_class ("error");
	}

	[GtkCallback]
	private void on_collection_rename_activated () {
		assert (collections_page.current_collection is UserCollection);

		if (!is_collection_rename_valid)
			return;

		var name = collection_rename_entry.text.strip ();
		var collection = collections_page.current_collection as UserCollection;
		if (collection == null)
			return;

		collection.set_title (name);
		collections_page.collection_title = name;
		rename_popover.popdown ();
		collections_page.invalidate_sort ();
	}

	[GtkCallback]
	private void on_selected_items_changed () {
		int length = 0;

		if (viewstack.visible_child == collections_page && !collections_page.is_subpage_open) {
			var collections = collections_page.get_selected_collections ();
			length = collections.length;
			selection_action_bar.sensitive = length != 0;
		}
		else {
			var games = get_currently_selected_games ();
			length = games.length;
			selection_action_bar.update (games);
		}

		string label;
		if (length != 0)
			label = ngettext ("Selected %d item", "Selected %d items", length).printf (length);
		else
			label = _("Click on items to select them");

		selection_mode_menu_button.label = label;
	}

	[GtkCallback]
	private void on_collection_subpage_back_clicked () {
		collections_page.exit_subpage ();
	}

	[GtkCallback]
	private void on_selection_mode_changed () {
		if (is_selection_mode) {
			header_bar_stack.visible_child = selection_mode_header_bar;

			selection_action_bar.favorite_state = SelectionActionBar.FavoriteState.NONE_FAVORITE;
		} else {
			select_none ();
			header_bar_stack.visible_child = collections_stack;
			if (collections_page.is_subpage_open)
				collections_stack.visible_child = collection_subpage_header_bar;
			else
				collections_stack.visible_child = header_bar;
		}

		update_bottom_bar ();
	}

	[GtkCallback]
	private void on_loading_notification_closed () {
		loading_notification = false;
	}

	[GtkCallback]
	private void on_game_activated (Game game) {
		game_activated (game);
	}

	[GtkCallback]
	private void on_visible_child_changed () {
		if (viewstack.visible_child == platforms_page)
			title_binding = platforms_page.bind_property ("subview-title", view_switcher_title, "title", SYNC_CREATE);
		else if (title_binding != null) {
			title_binding.unbind ();
			title_binding = null;
		}

		if (viewstack.visible_child == games_page) {
			games_page.reset_scroll_position ();
			view_switcher_title.title = _("Games");
		} else if (viewstack.visible_child == platforms_page) {
			platforms_page.reset ();
		} else {
			collections_page.reset_scroll_position ();
			view_switcher_title.title = _("Collections");
		}

		filtering_text = null;

		if (search_mode)
			on_search_text_notify ();

		update_add_game_availablity ();
		update_available_selection_actions ();
		update_sidebar_availability ();
	}

	[GtkCallback]
	private void on_search_text_notify () {
		filtering_text = search_bar.text;

		bool is_search_empty;

		if (viewstack.visible_child != collections_page)
			is_search_empty = games_page.is_search_empty || platforms_page.is_search_empty;
		else
			is_search_empty = collections_page.is_search_empty;

		if (is_search_empty)
			empty_stack.visible_child = empty_search;
		else
			empty_stack.visible_child = viewstack;

		if (viewstack.visible_child == collections_page &&
		    !collections_page.is_subpage_open)
			empty_search.title = _("No collections found");
		else
			empty_search.title = _("No games found");

		// Changing the filtering_text for the PlatformsPage might
		// cause the currently selected sidebar row to become empty and therefore
		// hidden. In this case the first visible row will become selected and
		// this causes the search bar to lose focus so we have to regrab it here
		search_bar.focus_entry ();
	}

	[GtkCallback]
	private void on_search_mode_changed () {
		if (!search_mode)
			empty_stack.visible_child = viewstack;
	}

	[GtkCallback]
	private void on_folded_changed () {
		update_bottom_bar ();
		update_sidebar_availability ();
	}

	[GtkCallback]
	private void update_bottom_bar () {
		view_switcher_bar.reveal = !is_selection_mode && is_showing_bottom_bar
		                           && !collections_page.is_subpage_open;
	}

	[GtkCallback]
	private void update_adaptive_state () {
		bool showing_title = view_switcher_title.title_visible;
		is_showing_bottom_bar = showing_title && !is_empty_collection;
	}

	private void update_sidebar_availability () {
		is_sidebar_available = viewstack.visible_child == platforms_page && is_folded;
	}

	[GtkCallback]
	private void update_search () {
		bool enable_search = !is_empty_collection;

		if (collections_page.is_subpage_open)
			enable_search &= !collections_page.is_collection_empty;

		action_set_enabled ("view.search", enable_search);
		action_set_enabled ("view.toggle-select", enable_search);
	}
}
