// This file is part of Highscore. License: GPL-3.0-or-later

namespace Gtk {
    [CCode (cheader_filename = "gtk/gtk.h", type_id = "gtk_enum_list_get_type ()")]
    [Version (since = "4.24")]
    public sealed class EnumList : GLib.Object, GLib.ListModel {
        [CCode (has_construct_function = false)]
        public EnumList (GLib.Type enum_type);
        public uint find (int value);
        public GLib.Type get_enum_type ();
        public GLib.Type enum_type { get; construct; }
        [NoAccessorMethod]
        public GLib.Type item_type { get; }
        [NoAccessorMethod]
        public uint n_items { get; }
    }
    [CCode (cheader_filename = "gtk/gtk.h", type_id = "gtk_enum_list_item_get_type ()")]
    [Version (since = "4.24")]
    public sealed class EnumListItem : GLib.Object {
        [CCode (has_construct_function = false)]
        protected EnumListItem ();
        public unowned string get_name ();
        public unowned string get_nick ();
        public int get_value ();
        public string name { get; }
        public string nick { get; }
        public int value { get; }
    }
}
