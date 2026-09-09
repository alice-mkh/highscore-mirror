// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ControllerLayout {
    public class Element {}

    public class Section : Element {
        private string id;
        private string[]? controls;

        public Section (string id, string[]? controls = null) {
            this.id = id;
            this.controls = controls;
        }

        public string get_id () {
            return id;
        }

        public string[]? get_controls () {
            return controls;
        }
    }

    public class Spacing : Element {
        private uint size;

        public Spacing (uint size = 1) {
            this.size = size;
        }

        public uint get_size () {
            return size;
        }
    }

    public class Line {
        private Element[] elements;

        public Line (Element[] elements) {
            this.elements = elements;
        }

        public Element[] get_elements () {
            return elements;
        }
    }

    private Line[] lines;

    public ControllerLayout (Line[] lines) {
        this.lines = lines;
    }

    public Line[] get_lines () {
        return lines;
    }
}
