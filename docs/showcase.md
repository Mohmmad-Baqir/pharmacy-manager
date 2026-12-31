# Showcase

Pharmacy Manager is a point-of-sale and stock app for independent pharmacies in Iraq. One Flutter codebase runs on Android and Windows, in Arabic and English, without an internet connection.

[Try the design prototype](https://mohmmad-baqir.github.io/pharmacy-manager/prototype/?lang=en){ .md-button .md-button--primary } [See the code](https://github.com/Mohmmad-Baqir/pharmacy-manager){ .md-button }

![The sales counter on a PC](images/showcase/sell-pc.png)

!!! info "What the links and pictures show"
    The pictures are the real app with made-up data. The prototype is the clickable web version made to settle the design before the app was written, so the two differ in places. Its sign-in PIN is `1234`.

## The problem

A small pharmacy in Iraq works with conditions most shop software ignores:

- The power and the internet go out during the working day.
- Medicines are often bought in dollars and sold in dinars, so prices move with the exchange rate.
- The same medicine is sold by the box, the strip or the single tablet, and each batch has its own expiry date and cost.
- Staff work in Arabic, on a cheap tablet or an old PC.

## One sale

![One sale on a phone, from picking medicines to the receipt](images/showcase/sale.png){ width="300" }

Common medicines are one tap away, the app works out the change, and the sale is saved before the receipt is printed.

## The harder parts

### No sale is lost in a power cut

A sale, its lines and its stock changes are written in one transaction, and the database confirms it only once it is on disk. A test tool kills the process at random moments during sales, then checks that every confirmed sale is still there. A trial with the plug really pulled is still to come. [Power-cut test](security/power-cut-test.md)

### Stock and money that can be traced

No screen overwrites a stock count or a balance. Each change adds a row to a ledger, and totals are worked out from it. That also leaves room for several devices to sync later. [Sync-ready rules](architecture/sync-ready.md)

### Encrypted, but recoverable

The whole database is encrypted. Its key is locked three ways: with the owner's PIN, with the backup password, and with a recovery key held by the app's maker. A forgotten PIN therefore does not mean lost data. [Encryption](security/encryption.md)

### Activation without internet

The app shows a device code, a tool written in Go signs an activation code for it, and the app checks the signature offline. The code works on that device only. [Licensing](security/licensing.md)

### Fast with 20,000 medicines

The first version of the search took over a minute on a list that size. Keeping names in memory and adding database indexes brought it to 18–91 ms at the sales counter, measured on the development PC. [Journal](build/journal.md)

### Arabic that prints correctly

Many receipt printers cannot join Arabic letters. The app draws each receipt as a picture and sends that to the printer. So far this is tested without a real printer. [Printing](operations/printing.md)

## More screens

![Medicines and stock, with expiry and low-stock warnings](images/showcase/stock-pc.png)

![The Today page in dark mode](images/showcase/today-pc-dark.png)

![Selling in Arabic](images/showcase/sell-phone-ar.png){ width="220" } ![An Arabic receipt](images/showcase/receipt-ar.png){ width="220" } ![The reorder list in dark mode](images/showcase/reorder-phone-dark.png){ width="220" }

## Status

All planned screens for version 1.0 are built. It is not released yet and no pharmacy uses it. Still to do: Bluetooth printing on Android, trials on real printers and tablets, a real medicine list, and a pilot in a pharmacy.
