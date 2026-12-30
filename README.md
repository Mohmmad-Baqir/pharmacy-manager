# Pharmacy Manager

[![App](https://github.com/Mohmmad-ow/pharmacy-manager/actions/workflows/app.yml/badge.svg)](https://github.com/Mohmmad-ow/pharmacy-manager/actions/workflows/app.yml)

A point-of-sale and stock app for independent pharmacies in Iraq. It runs on Android and Windows from one Flutter codebase, in Arabic and English, and works fully offline.

![The sales counter on a PC, with common medicines, the cart and the change to return](docs/images/showcase/sell-pc.png)

<p align="center">
  <img src="docs/images/showcase/sale.png" width="260" alt="One sale on a phone, from picking medicines to the receipt">
  <img src="docs/images/showcase/sell-phone-ar.png" width="260" alt="The sales counter in Arabic, right to left">
  <img src="docs/images/showcase/reorder-phone-dark.png" width="260" alt="The reorder list in dark mode">
</p>

**[Showcase](https://mohmmad-ow.github.io/pharmacy-manager/showcase/)** · **[Try the design prototype](https://mohmmad-ow.github.io/pharmacy-manager/prototype/?lang=en)** · **[Documentation](https://mohmmad-ow.github.io/pharmacy-manager/)** · **[Author's portfolio](https://mohmmad-ow.github.io/portfolio/)**

## What it does

- **Sells** by box, strip or unit, with a barcode scanner or the phone's camera, for cash, by card or on a customer's account.
- **Tracks stock by batch**, sells the batch that expires first, and lists what is about to expire or run out.
- **Follows the dollar:** suggests new prices for medicines bought in dollars when the rate changes.
- **Keeps accounts** with suppliers and customers, records expenses and closes the day against the counted cash.
- **Prints** Arabic receipts and dose labels on thermal printers.
- **Backs up** to one encrypted file that restores everything on another device.

## How it is built

| Area | Choice |
| --- | --- |
| App | Flutter for Android and Windows |
| Data | SQLite through Drift, encrypted with SQLCipher |
| Security | Ed25519 activation codes checked offline; Argon2id, X25519 and AES-256-GCM for the data key |
| Printing | Receipts drawn as images and sent as ESC/POS, so Arabic prints correctly |
| Licensing tool | Go |
| CI | GitHub Actions: format, analysis, tests, and Windows and Android builds |

Stock and money change only by adding rows to a ledger, never by overwriting a total. The [showcase page](docs/showcase.md) explains the harder parts, and the [journal](docs/build/journal.md) records how it was built.

## Run it

You need Flutter 3.50.1, and Visual Studio's C++ tools for Windows or the Android SDK for Android.

```bash
cd app
flutter pub get
flutter run -d windows
```

Choose **Try the demo** on the first screen. It opens a made-up pharmacy and needs no activation code. Choose **English** first for English demo data.

```bash
flutter test
```

## Repository

| Folder | Holds |
| --- | --- |
| [`app/`](app) | The Flutter app and its tests |
| [`tools/licensing/`](tools/licensing) | The Go tool that signs activation codes and library files |
| [`library/`](library) | The build script for medicine library files |
| [`design/`](design) | The clickable prototype made before the app |
| [`docs/`](docs) | Decisions, architecture, security, and the [Arabic user guide](docs/guide/index.md) |

## Status

All planned screens for version 1.0 are built. It is not released yet and no pharmacy uses it. Still to do: Bluetooth printing on Android, trials on real printers and tablets, a real medicine list, and a pilot in a pharmacy.

## Author

Built by Mohammed Baqir. See more of my work on my [portfolio](https://mohmmad-ow.github.io/portfolio/) and [GitHub](https://github.com/Mohmmad-ow).

## License

[MIT](LICENSE)
