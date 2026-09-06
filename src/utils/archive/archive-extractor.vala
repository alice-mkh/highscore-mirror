// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.ArchiveExtractor : Object {
    public File file { get; construct; }
    public File destination { get; construct; }
    public Cancellable cancellable { get; construct; }

    public double progress { get; private set; }

    private Thread<void> thread;

    private double local_progress;
    private Mutex progress_lock;

    public ArchiveExtractor (File file, File destination, Cancellable? cancellable) {
        Object (file: file, destination: destination, cancellable: cancellable);
    }

    ~ArchiveExtractor () {
        if (thread != null) {
            thread.join ();
            thread = null;
        }
    }

    private void run_thread () throws Error {
        var archive = new Archive.Read ();
        archive.support_filter_all ();
        archive.support_format_all ();

        if (unlikely (archive.open_filename (file.get_path (), 4096) != OK)) {
            throw new ArchiveError.OPEN_ARCHIVE_FAILED (
                "Failed to open “%s”: %s (%d)",
                file.get_basename (),
                archive.error_string (),
                archive.errno ()
            );
        }

        if (!destination.query_exists ())
            destination.make_directory_with_parents ();

        var info = file.query_info (FileAttribute.STANDARD_SIZE, NONE);
        int64 size = info.get_size ();

        report_progress (0);

        var extractor = new Archive.WriteDisk ();
        extractor.set_options (TIME | PERM | ACL | FFLAGS);
        extractor.set_standard_lookup ();

        unowned Archive.Entry entry;
        Archive.Result last_result;
        while ((last_result = archive.next_header (out entry)) == OK) {
            if (cancellable != null && cancellable.is_cancelled ()) {
                archive.close ();
                extractor.close ();
                FileUtils.delete_recursively_sync (destination);
                return;
            }

            var path = Path.build_filename (destination.get_path (), entry.pathname ());

            var file = File.new_for_path (path);
            var parent = file.get_parent ();

            if (!parent.query_exists ())
                parent.make_directory_with_parents ();

            entry.set_pathname (path);
            if (unlikely (extractor.write_header (entry) != OK)) {
                cancellable.cancel ();
                archive.close ();
                extractor.close ();
                FileUtils.delete_recursively_sync (destination);
                throw new ArchiveError.READ_HEADER_FAILED ("Failed to create file");
            }

            uint8[] buffer;
            Posix.off_t offset;
            while (archive.read_data_block (out buffer, out offset) == OK) {
                if (extractor.write_data_block (buffer, offset) < 0) {
                    cancellable.cancel ();
                    archive.close ();
                    extractor.close ();
                    FileUtils.delete_recursively_sync (destination);
                    throw new ArchiveError.WRITE_BLOCK_FAILED (
                        "Failed to write to file %s", path
                    );
                }
            }

            report_progress ((double) archive.position_compressed () / (double) size);
        }

        if (unlikely (last_result != EOF)) {
            throw new ArchiveError.DIDNT_REACH_EOF (
                "%s (%d)", archive.error_string (), archive.errno ()
            );
        }

        if (unlikely (archive.close () != OK)) {
            throw new ArchiveError.CLOSE_ARCHIVE_FAILED (
                "%s (%d)", archive.error_string (), archive.errno ()
            );
        }

        if (unlikely (extractor.close () != OK)) {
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

    public async void extract () throws Error requires (thread == null) {
        Error? error = null;

        thread = new Thread<void> (null, () => {
            try {
                run_thread ();
            } catch (Error e) {
                error = e.copy ();
            }

            extract.callback ();
        });

        yield;

        thread = null;

        if (unlikely (error != null))
            throw error;
    }
}
