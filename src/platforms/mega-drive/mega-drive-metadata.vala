// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaDrive.Metadata : Object, GameMetadata {
    public string serial { get; set; }
    public string devices { get; set; }
    public bool requires_32x { get; set; }

    public Metadata (string serial, string devices, bool requires_32x) {
        Object (serial: serial, devices: devices, requires_32x: requires_32x);
    }

    public Metadata.empty () {}

    protected VariantType serialize_type () {
        return new VariantType.tuple ({
            VariantType.BYTESTRING,
            VariantType.BYTESTRING,
            VariantType.BOOLEAN,
        });
    }

    protected Variant serialize () {
        return new Variant.tuple ({
            new Variant.bytestring (serial),
            new Variant.bytestring (devices),
            requires_32x,
        });
    }

    protected void deserialize (Variant variant) {
        serial = variant.get_child_value (0).get_bytestring ();
        devices = variant.get_child_value (1).get_bytestring ();
        requires_32x = variant.get_child_value (2).get_boolean ();
    }

    public override int get_version () {
        return 2;
    }

    public bool supports_6_button_pad () {
        return devices == "" || devices.contains ("6");
    }

    public static Highscore.Platform get_effective_cd_platform (Game game) {
        var metadata = game.metadata as Metadata;

        if (game.platform.platform != MEGA_CD)
            return game.platform;

        if (metadata.requires_32x)
            return PlatformRegister.get_register ().get_platform ("mega-cd-32x");

        return game.platform;
    }
}
