// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.ImageUtils {
    private static string[]? mime_types = null;
    private static HashTable<string, string>? extensions = null;

    internal Gdk.Texture? load_from_file (File file) throws Error {
        var loader = new Gly.Loader (file);
        var image = loader.load ();
        var frame = image.next_frame ();
        if (unlikely (frame == null))
            return null;

        return GlyGtk4.frame_get_texture (frame);
    }

    internal void init_glycin () {
        if (mime_types == null)
            mime_types = Gly.Loader.get_mime_types ();
    }

    internal string[] get_mime_types () {
        return mime_types;
    }

    internal bool is_opaque (Gdk.MemoryFormat format) {
        switch (format) {
            case R8G8B8:
            case B8G8R8:
            case R16G16B16:
            case R16G16B16_FLOAT:
            case R32G32B32_FLOAT:
            case G8:
            case G16:
            case B8G8R8X8:
            case X8R8G8B8:
            case R8G8B8X8:
            case X8B8G8R8:
                return true;
            default:
                return false;
        }
    }

    internal Gly.MemoryFormat to_glycin_format (Gdk.MemoryFormat format) {
        switch (format) {
            case Gdk.MemoryFormat.B8G8R8A8_PREMULTIPLIED:
                return Gly.MemoryFormat.B8G8R8A8_PREMULTIPLIED;
            case Gdk.MemoryFormat.A8R8G8B8_PREMULTIPLIED:
                return Gly.MemoryFormat.A8R8G8B8_PREMULTIPLIED;
            case Gdk.MemoryFormat.R8G8B8A8_PREMULTIPLIED:
                return Gly.MemoryFormat.R8G8B8A8_PREMULTIPLIED;
            case Gdk.MemoryFormat.B8G8R8A8:
                return Gly.MemoryFormat.B8G8R8A8;
            case Gdk.MemoryFormat.A8R8G8B8:
                return Gly.MemoryFormat.A8R8G8B8;
            case Gdk.MemoryFormat.R8G8B8A8:
                return Gly.MemoryFormat.R8G8B8A8;
            case Gdk.MemoryFormat.A8B8G8R8:
                return Gly.MemoryFormat.A8B8G8R8;
            case Gdk.MemoryFormat.R8G8B8:
                return Gly.MemoryFormat.R8G8B8;
            case Gdk.MemoryFormat.B8G8R8:
                return Gly.MemoryFormat.B8G8R8;
            case Gdk.MemoryFormat.R16G16B16:
                return Gly.MemoryFormat.R16G16B16;
            case Gdk.MemoryFormat.R16G16B16A16_PREMULTIPLIED:
                return Gly.MemoryFormat.R16G16B16A16_PREMULTIPLIED;
            case Gdk.MemoryFormat.R16G16B16A16:
                return Gly.MemoryFormat.R16G16B16A16;
            case Gdk.MemoryFormat.R16G16B16_FLOAT:
                return Gly.MemoryFormat.R16G16B16_FLOAT;
            case Gdk.MemoryFormat.R16G16B16A16_FLOAT:
                return Gly.MemoryFormat.R16G16B16A16_FLOAT;
            case Gdk.MemoryFormat.R32G32B32_FLOAT:
                return Gly.MemoryFormat.R32G32B32_FLOAT;
            case Gdk.MemoryFormat.R32G32B32A32_FLOAT_PREMULTIPLIED:
                return Gly.MemoryFormat.R32G32B32A32_FLOAT_PREMULTIPLIED;
            case Gdk.MemoryFormat.R32G32B32A32_FLOAT:
                return Gly.MemoryFormat.R32G32B32A32_FLOAT;
            case Gdk.MemoryFormat.G8A8_PREMULTIPLIED:
                return Gly.MemoryFormat.G8A8_PREMULTIPLIED;
            case Gdk.MemoryFormat.G8A8:
                return Gly.MemoryFormat.G8A8;
            case Gdk.MemoryFormat.G8:
                return Gly.MemoryFormat.G8;
            case Gdk.MemoryFormat.G16A16_PREMULTIPLIED:
                return Gly.MemoryFormat.G16A16_PREMULTIPLIED;
            case Gdk.MemoryFormat.G16A16:
                return Gly.MemoryFormat.G16A16;
            case Gdk.MemoryFormat.G16:
                return Gly.MemoryFormat.G16;
            default:
                assert_not_reached ();
        }
    }

    internal string? get_extension_for_mime_type (string mime_type) {
        if (unlikely (extensions == null)) {
            extensions = new HashTable<string, string> (str_hash, str_equal);

            extensions["image/apng"] = "apng";
            extensions["image/avif"] = "avif";
            extensions["image/bmp"] = "bmp";
            extensions["image/gif"] = "gif";
            extensions["image/heif"] = "heic";
            extensions["image/jpeg"] = "jpg";
            extensions["image/jxl"] = "jxl";
            extensions["image/png"] = "png";
            extensions["image/qoi"] = "qoi";
            extensions["image/svg+xml"] = "svg";
            extensions["image/svg+xml-compressed"] = "svgz";
            extensions["image/svg+xml-compressed"] = "svgz";
            extensions["image/svg+xml-compressed"] = "svgz";
            extensions["image/tiff"] = "tif";
            extensions["image/vnd.microsoft.icon"] = "ico";
            extensions["image/webp"] = "webp";
            extensions["image/x-dds"] = "dds";
            extensions["image/x-exr"] = "exr";
            extensions["image/x-portable-anymap"] = "pnm";
            extensions["image/x-portable-bitmap"] = "pbm";
            extensions["image/x-portable-graymap"] = "pgm";
            extensions["image/x-portable-pixmap"] = "ppm";
            extensions["image/x-portable-pixmap"] = "ppm";
            extensions["image/x-qoi"] = "qoi";
            extensions["image/x-tga"] = "tga";
        }

        if (likely (mime_type in extensions))
            return extensions[mime_type];

        return null;
    }
}
