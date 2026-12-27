// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Frame : Object {
    public Gdk.Texture? texture { get; construct; }
    public int dmabuf { get; construct; }
    public int frame_number { get; construct; }
    public Hs.Region region { get; construct; }
    public double aspect_ratio { get; construct; }
    public bool flipped { get; construct; }
    public Hs.InterlacingMode interlacing { get; construct; }
    public Hs.Border overscan { get; construct; }
    public Colorburst colorburst { get; construct; }
    public double audio_level { get; construct; }

    public Frame (
        Gdk.Texture? texture,
        int dmabuf,
        int frame_number,
        Hs.Region region,
        double aspect_ratio,
        bool flipped,
        Hs.InterlacingMode interlacing,
        Hs.Border overscan,
        Colorburst colorburst,
        double audio_level
    ) {
        Object (
            texture: texture,
            dmabuf: dmabuf,
            frame_number: frame_number,
            region: region,
            aspect_ratio: aspect_ratio,
            flipped: flipped,
            interlacing: interlacing,
            overscan: overscan,
            colorburst: colorburst,
            audio_level: audio_level
        );
    }

    public Frame replace_texture (Gdk.Texture? texture, bool reset_number) {
        return new Frame (
            texture,
            -1,
            reset_number ? -1 : this.frame_number,
            this.region,
            this.aspect_ratio,
            this.flipped,
            this.interlacing,
            this.overscan,
            this.colorburst,
            this.audio_level
        );
    }
}
