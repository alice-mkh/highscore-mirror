// This file is part of Highscore. License: GPL-3.0+.
// vala-lint=skip-file

public class Highscore.MegaCd.FirmwareList : Highscore.FirmwareList {
    construct {
        platform = MEGA_CD;

        var us_firmware = new Firmware ("us", _("Sega CD BIOS (US)"));

        us_firmware.filename = "bios_CD_U.bin";

        // Sega CD (v1.00)
        us_firmware.add_version (
            "v1.00",
            "96ea588d647f2ab1f291279fc691663c",
            "dc8f1b7f27e110cb980c071f08f33eb5b420544c9dbeabc3f962846b4b276ce06d5dda1e0244bfc88435462be4b543635985ae396b2b1805b03a572dbb439444"
        );

        // Sega CD (v1.10)
        us_firmware.add_version (
            "v1.10",
            "2efd74e3232ff260e371b99f84024f7f",
            "abc4347551b6b8a9b4b913b333c8bc35f47cc85e35be1155c7a7287dad05373d0e497f2b73fde56f7ed43fae6d1287faaed3cbf338700a21396262e4180b9158"
        );

        // Sega CD Model 2 (v2.00)
        us_firmware.add_version (
            "v2.00",
            "310a9081d2edf2d316ab38813136725e",
            "2118823f5bfa1020dcf2a6642a8447a1d1025029d41b5b55f772b8fcc5748e49dbd1ef14c6a4de68e00ab17a7e420d44da2e95039e0bf0c16eef674bb9a28b12"
        );

        // Sega CD Model 2 (v2.00W)
        us_firmware.add_version (
            "v2.00W",
            "854b9150240a198070150e4566ae1290",
            "f7b7cdb3f22084ec66181d800c32bf7a0dfd71c72e0bdf7e8ff8b3d6204de7b81de29e931a541b37a3c95e7f5f7fd71c6627df93cceba6c23d66c698bc4cfc61"
        );

        // Sega CD Model 2 (v2.00W) (alternative)
        us_firmware.add_version (
            "v2.00W-alt",
            "784997d9f01673de66e2643eb3ea434e",
            "b42069e8ee5e96afaa59aa3227aae88c8244720fd615099fc40d3bdcbbf81c561ce5017a4899f2263858b497c9a8926ef7874d7bf26754eb87d987968390e6f0"
        );

        // Sega CD Model 2 (v2.11)
        us_firmware.add_version (
            "v2.11",
            "ecc837c31d77b774c6e27e38f828aa9a",
            "9a637784e917f52c00984a14acdab94249509b9436f63da2aa565217516d1035a1398926fd871a180448de1d71a9279e955b40368e117f09fd5f473a7da9bcce"
        );

        // Sega CD Model 2 (v2.11) (bad dump)
        us_firmware.add_version (
            "v2.11-bad",
            "3a4b4f8b136d095a5f85853e0b8447fa",
            "1779d40e50b00345c3f42a7ea386e2a44ef679820b6f0ac19795a6ef663830e9fe31109044cfeb86f96edd15c0c1fb69dbf51a1ddce76f06b657a3641a606eed"
        );

        // Sega CDX (v2.21X)
        us_firmware.add_version (
            "v2.21X",
            "baca1df271d7c11fe50087c0358f4eb5",
            "c354dc9c94a5a5271e30c9a82ec1271850b96e4f0ebd7a7edd76a8096488f5f3a2ac4ac3a0a4c1520826675560075692b8e5354a127978c366a02f6acde6b2f3"
        );

        // Sega CDX (v2.21X) (bad dump)
        us_firmware.add_version (
            "v2.21X-bad",
            "851ec2eddb88d21861f56e51eca07467",
            "acd011a68ecc044c946999c76a18643af05c49556084235183b68fc16d3972fb2fce4665a7155351b528f9438dcdb95ba5885bd16eddaf7e022c81389f9a48fe"
        );

        // JVC X'Eye (v2.00)
        us_firmware.add_version (
            "xeye-v2.00",
            "82ce2363f7ddc620b9c255d35833118f",
            "843b8b829bea1cb1c9a610457c379333c1ee9597ccce6cce6d59791bef02e0513b5c3facf176c9ec39710a70c551f655e16a49721e471b6b35bb678c51bbba7c"
        );

        add_firmware (us_firmware);

        var jp_firmware = new Firmware ("jp", _("Mega-CD BIOS (Japan)"));

        jp_firmware.filename = "bios_CD_J.bin";

        // Mega-CD (v1.00g) (Japan)
        jp_firmware.add_version (
            "v1.00g",
            "bc6ae4e1db01a2f349d9af392bf7e2bd",
            "c9a7e344e7d1060a20f2b75a6abd9ede158094bc587da7161d2132f97585afd79509af46d7d9cb4c1758e5c8843ca5a4b9f59a8499d6acf4589a5227a8967b5c"
        );

        // Mega-CD (v1.00l) (Japan)
        jp_firmware.add_version (
            "v1.00l",
            "29ad9ce848b49d0f9cefc294137f653c",
            "fca201db7e7c29783b6a620a617ad3435e2982b743e2bb9966fe9ec43a29204c4a4f567f1e5ac3ffb4e613a80530b81314ced1227fbecc1d12de931b4d879157"
        );

        // Mega-CD (v1.00o) (Japan)
        jp_firmware.add_version (
            "v1.00o",
            "cc049159d7e744c15eee080c241273b4",
            "99f5704d6c5a8147c730f79c5f8d6a13861a34877cc08e695ca29f6c60800c2da0ae5ba55a893aaa0f774ccc463cf82a901aa911a9512b58dcadf61777a6324e"
        );

        // Mega-CD (v1.00P) (Japan)
        jp_firmware.add_version (
            "v1.00P",
            "278a9397d192149e84e820ac621a8edd",
            "4eb5ce7fa53b821271e8821e9c4e7bf12df024e75093b2cf3b7f95018dcf5062a1804154653ac7d1a36238a932e3509c56a2c94b24210f39343fa15c6b8cb9f2"
        );

        // Mega-CD (v1.00S) (Japan)
        jp_firmware.add_version (
            "v1.00S",
            "a3ddcc8483b0368141adfd99d9a1e466",
            "db90c80b8a3b4055870f967c986fc7844f06a85c2b96a2039b96ea58e4c819f6dacb4430b9e7cfb291694e9e1a457af67d45d9eb43d40e971361e1d2991245ec"
        );

        // Mega-CD (v1.00S) (Asia / PAL)
        jp_firmware.add_version (
            "v1.00S-alt",
            "bdeb4c47da613946d422d97d98b21cda",
            "abdaecbc7222392ba4c0c25bc700316ec0a80fcf3e3080a49d6b736fea58e6ec750ac8c477b8ae016c76cf536c1442d834c243fab939d17b856fbc9ed8db8fde"
        );

        // Mega-CD (v1.11) (Japan)
        jp_firmware.add_version (
            "v1.11",
            "3dcb4e9924b0df8fa5d7252a9cd43f78",
            "2c0ca2ec3cf89d972732d98c777a55b62270ee6bc380c14ceccee34cab3b6f7d8ed9cba7090d0922ed339645da05eaed5a0025725b05a8045211ce401680b2c1"
        );

        // Mega-CD 2 (v2.00C) (Japan)
        jp_firmware.add_version (
            "v2.00C",
            "683a8a9e273662561172468dfa2858eb",
            "faeb24a875653008cc899b7b9a4ac7c6c99482973d1d4d22fe4a1208db348c49932fce47fca267bf38a5c92d37c061024c0b03ed0f89d38c6f6c740b39de4186"
        );

        // WonderMega (v1.00)
        jp_firmware.add_version (
            "wm-v1.00",
            "732b60960226caf33df6b487f376de69",
            "d5a6280253e53e43a8f08a6eda981e7a1fffde8fb9428e97884b5c0f0931f58375a554d2182503d1f2fb14d2d2058eb2d23c56b17da4d0fb05e18d083bf1ccb3"
        );

        // WonderMega M2 (v2.00)
        jp_firmware.add_version (
            "wm2-v2.00",
            "d32f50fb7f4355c45d5db306a0d38fa4",
            "f3584f479824dc5c29fb91524182f6dfc8d5b1c9678aabb8ee30159db5ebb91f88df80b40e139cb7518cb2f236ea81e1c5190f690202b5975f761407c7d6bfe1"
        );

        // Aiwa CSD-GM1
        jp_firmware.add_version (
            "aiwa-csd-gm1",
            "7e85dd6ae3ecf51eac71cd6ced8fdc6d",
            "9211e879c524c24983f8e6ce19a7b6e50b5e00d2b6b01dff1212245545ef41402533be1a66792f4478f2e2e9f84912c48165b865bdb029250c35397243c7f658"
        );

        add_firmware (jp_firmware);

        var eu_firmware = new Firmware ("eu", _("Mega-CD BIOS (Europe)"));

        eu_firmware.filename = "bios_CD_E.bin";

        // Mega-CD (v1.00) (Europe)
        eu_firmware.add_version (
            "v1.00",
            "e66fa1dc5820d254611fdcdba0662372",
            "b3725b0577260d8e2b12b782869573824741f5cbe09f2bc49fd8b2346229d1b308a9f54ef08177aa26be7a3580fa8317d0426a2ef7f6bb5103ce039c8e25148f"
        );

        // Mega-CD 2 (v2.00) (Europe)
        eu_firmware.add_version (
            "v2.00",
            "9b562ebf2d095bf1dabadbc1881f519a",
            "3340c41f9eb8b9d9056eed56cd2db7d5ba63ba6f6bc440b3189003f91bbc25d7d336250fb11f16c5028852ec4116925f72e12dd991dae361b5e2d9f201c2dc04"
        );

        // Mega-CD 2 (v2.00) (Europe) (bad dump)
        eu_firmware.add_version (
            "v2.00-bad",
            "8d07eb19cabecb6b515834705d36f7ad",
            "eec728121b8a00cb7abbded80425327cc93603571e072e25fcf6ba37457cdfd8f5cafffd72f57cb9a4c356a6069569e7b6e11789481e5b3a1666739ae592ccca"
        );

        // Mega-CD 2 (v2.00) (Europe) (different bad dump)
        eu_firmware.add_version (
            "v2.00-bad-alt",
            "d8b8b720dea6c6ba25c309ed633930f4",
            "965a0ed38103d4235aace0c58a1043fe6a07007e0043d064c13a8f072b0a106697b481494e10cf86ad6e098986daabe12cd37fbf8d896116829b351dfe56d119"
        );

        // Mega-CD 2 (v2.00W) (Europe)
        eu_firmware.add_version (
            "v2.00W",
            "b10c0a97abc57b758497d3fae6ab35a4",
            "108be14598db8604f02c6a2782d7446e2cd638858e8694fba45a24ac4140d27dd64ed5c0262233c9557025de720bf98c08d12fab3bc4c32b90aef21498b1b997"
        );

        // Multi-Mega (v2.21X)
        eu_firmware.add_version (
            "v2.21X",
            "d91b0fd488d29624c4ef2ee7b19efff0",
            "575ef327aae9ca92bb591bccd5ef643815b41bd06a1a7cc14e89bc63d4d9b1d498c291001e09c3eb911c37714368cf1d7897f938b3d048d228ce95cd8189492d"
        );

        // Multi-Mega (v2.21X) (alternative)
        eu_firmware.add_version (
            "v2.21X-alt",
            "ae52bad8ad2ef483d87fb472e521294d",
            "c2e6359182d21fb80a9e684e3f005b33508c357b0688418a951406cc7143c7e47cd36ef1b9d0c15356c078f79644a8199705c14392e6e7622d7482c40f4603c8"
        );

        add_firmware (eu_firmware);
    }

    public override async void load (string id, File file, Runner runner) throws Error {
        var proxy = runner.get_platform_proxy (MEGA_CD) as Proxy;

        if (id == "us")
            yield proxy.set_bios_path (US, file.get_path ());
        else if (id == "jp")
            yield proxy.set_bios_path (JP, file.get_path ());
        else if (id == "eu")
            yield proxy.set_bios_path (EU, file.get_path ());
    }

    public override async Firmware[] get_used_firmware (Runner runner) throws Error {
        var proxy = runner.get_platform_proxy (MEGA_CD) as Proxy;

        switch (yield proxy.get_used_bios ()) {
            case JP:
                return { get_firmware ("jp") };
            case US:
                return { get_firmware ("us") };
            case EU:
                return { get_firmware ("eu") };
            default:
                assert_not_reached ();
        }
    }
}
