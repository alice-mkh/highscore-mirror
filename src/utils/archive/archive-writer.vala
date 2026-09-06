// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.ArchiveWriter : Object {
    public File destination { get; construct; }
    public Cancellable? cancellable { get; construct; }

    public double progress { get; private set; }

    private struct FileData {
        File file;
        File parent;
    }

    private AsyncQueue<FileData?> file_queue;
    private Thread<void> thread;

    private double local_progress;
    private Mutex progress_lock;

    private int n_total;
    private int n_done;

    private Archive.Write archive;

    public ArchiveWriter (File destination, Cancellable? cancellable) {
        Object (destination: destination, cancellable: cancellable);
    }

    construct {
        file_queue = new AsyncQueue<FileData?> ();
    }

    ~ArchiveWriter () {
        if (thread != null) {
            thread.join ();
            thread = null;
        }
    }

    private void write_file (File file, File parent) throws Error {
        if (file == parent)
            return;

        var export_info = file.query_info (
            FileAttribute.STANDARD_SIZE + "," +
            FileAttribute.TIME_MODIFIED + "," +
            FileAttribute.STANDARD_TYPE + "," +
            FileAttribute.UNIX_MODE,
            NONE
        );

        var entry = new Archive.Entry ();
        var datetime = export_info.get_modification_date_time ();

        entry.set_pathname (parent.get_relative_path (file));
        entry.set_size ((Archive.int64_t) export_info.get_size ());
        entry.set_mtime ((time_t) datetime.to_unix (), 0);
        entry.set_perm (export_info.get_attribute_uint32 (FileAttribute.UNIX_MODE));

        if (export_info.get_file_type () == DIRECTORY)
            entry.set_filetype (IFDIR);
        else
            entry.set_filetype (IFREG);

        if (unlikely (archive.write_header (entry) != OK)) {
            throw new ArchiveError.WRITE_HEADER_FAILED (
                "Failed to write “%s”: %s (%d)",
                file.get_path (),
                archive.error_string (),
                archive.errno ()
            );
        }

        if (entry.size () <= 0)
            return;

        var data_input_stream = new DataInputStream (file.read ());

        size_t bytes_read;
        var buffer = new uint8[4096];

        while (data_input_stream.read_all (buffer, out bytes_read)) {
            if (bytes_read <= 0)
                break;

            archive.write_data (buffer);
        }
    }

    private int count_children (File file) throws Error {
        int ret = 1;

        var dtype = file.query_file_type (NOFOLLOW_SYMLINKS);

        if (dtype == DIRECTORY) {
            var enumerator = file.enumerate_children (
                FileAttribute.STANDARD_NAME, NONE
            );

            FileInfo dir_info;
            while ((dir_info = enumerator.next_file ()) != null) {
                var child = file.get_child (dir_info.get_name ());

                ret += count_children (child);
            }
        }

        return ret;
    }

    private int count_files () throws Error {
        var new_queue = new AsyncQueue<FileData?> ();
        int total = 0;

        while (true) {
            var data = file_queue.try_pop ();
            if (data == null)
                break;

            total += count_children (data.file);

            new_queue.push_unlocked (data);
        }

        file_queue = new_queue;

        return total;
    }

    private void write_file_recursively (File file, File parent) throws Error {
        write_file (file, parent);

        n_done++;
        report_progress ((double) n_done / (double) n_total);

        var dtype = file.query_file_type (NOFOLLOW_SYMLINKS);

        if (dtype == DIRECTORY) {
            var enumerator = file.enumerate_children (
                FileAttribute.STANDARD_NAME, NONE
            );

            FileInfo dir_info;
            while ((dir_info = enumerator.next_file ()) != null) {
                var child = file.get_child (dir_info.get_name ());

                write_file_recursively (child, parent);
            }
        }
    }

    private void run_thread () throws Error {
        archive = new Archive.Write ();
        archive.add_filter_gzip ();
        archive.set_format_pax_restricted ();

        n_total = count_files ();
        n_done = 0;

        report_progress (0);

        if (cancellable != null && cancellable.is_cancelled ())
            return;

        if (unlikely (archive.open_filename (destination.get_path ()) == FAILED)) {
            throw new ArchiveError.OPEN_ARCHIVE_FAILED (
                "Failed to open file for writing"
            );
        }

        while (true) {
            var data = file_queue.try_pop ();
            if (data == null)
                break;

            if (cancellable != null && cancellable.is_cancelled ()) {
                archive.close (); // Result doesn't matter.
                destination.delete ();
                return;
            }

            write_file_recursively (data.file, data.parent);
        }

        if (unlikely (archive.close () != OK)) {
            destination.delete ();

            throw new ArchiveError.CLOSE_ARCHIVE_FAILED (
                "%s (%d)", archive.error_string (), archive.errno ()
            );
        }
    }

    private void report_progress (double p) {
        progress_lock.lock ();
        local_progress = p;
        progress_lock.unlock ();

        Idle.add_once (() => {
            progress_lock.lock ();
            double local_p = local_progress;
            progress_lock.unlock ();

            progress = local_p;
        });
    }

    public void add_file (File file, File? parent = null) requires (thread == null) {
        if (parent == null)
            file_queue.push ({ file, file });
        else
            file_queue.push ({ file, parent });

        n_total++;
    }

    public async void write () throws Error requires (thread == null) {
        Error? error = null;

        thread = new Thread<void> (null, () => {
            try {
                run_thread ();
            } catch (Error e) {
                error = e.copy ();
            }

            write.callback ();
        });

        yield;

        thread = null;

        if (unlikely (error != null))
            throw error;
    }
}
