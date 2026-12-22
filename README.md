# cydia

Jailbreak tweaks by sys-rom. Each folder is a separate Theos project.

| Tweak | Description |
|---|---|
| [DeviceInfo](DeviceInfo) | Home screen app **iPhone Database** plus a Settings page: model, board codename (e.g. `D63AP`), identifier, chip, model number, region, serial and iOS build. iOS 6+, armv7, rootful (Cydia). |

## Building

Requires [Theos](https://theos.dev/docs/installation) with the `iPhoneOS10.3.sdk` from [theos/sdks](https://github.com/theos/sdks) (the newest SDK that still targets armv7 and links with current Xcode). Theos does not allow spaces in the project path.

```bash
cd DeviceInfo
make package FINALPACKAGE=1    # .deb in packages/
```

Device list comes from [iphone-database](https://github.com/sys-rom/iphone-database). Not affiliated with Apple.

## Cydia source

Add `https://sys-rom.github.io/cydia/` in Cydia (Sources → Edit → Add).

To publish a new package: copy its `.deb` into `debs/`, run `./update-repo.sh`, commit and push.
