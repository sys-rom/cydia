# Tweaks

Jailbreak tweaks by sys-rom. Each folder is a separate Theos project.

| Tweak | Description |
|---|---|
| [DeviceInfo](DeviceInfo) | Adds a **Device Info** page to Settings: model, board codename (e.g. `D63AP`), identifier, chip, model number, region, serial and iOS build. iOS 14+, rootless by default. |

## Building

Requires [Theos](https://theos.dev/docs/installation).

```bash
cd DeviceInfo
make package                         # rootless .deb in packages/
make package THEOS_PACKAGE_SCHEME=   # rootful .deb
```

Device list comes from [iphone-database](https://github.com/sys-rom/iphone-database). Not affiliated with Apple.
