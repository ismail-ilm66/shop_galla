# Galla: Shop Khata & Udhaar Book

Offline-first shop ledger for small shops (customers, suppliers, cash book, bank & wallets, products, profit).
Publisher: SWTNOA · Package: `com.swtnoa.shopgalla` · Flutter (Android-first).

- Brief: [`docs/Galla_R1_DeveloperBrief.md`](docs/Galla_R1_DeveloperBrief.md)
- Design canvas (53 screens): [`docs/Galla_Design_Screens.html`](docs/Galla_Design_Screens.html)
- Setup (Firebase, Google Drive OAuth, signing): `docs/SETUP.md`

## Develop

```sh
flutter pub get
dart run build_runner build -d --force-jit   # Drift code generation
flutter test
flutter run
```
