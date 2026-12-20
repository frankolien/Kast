# Kast clone (Building ARC)

A Kast clone, hand-coded in Flutter and Rust. Season 1: Foundations.

```
apps/consumer/            Flutter app (iOS + Android): bootstrap, get_it wiring, go_router shell
packages/core/            Result, Failure, Money (int minor units), service locator
packages/ui_kit/          Design tokens (KastColors, KastSpace, KastType), KastTheme, KastButton, MoneyText
packages/api_client/      Dio + interceptors (RequestId, ClientHeaders, Auth single-flight refresh, Idempotency), error mapping
packages/local_store/     hydrated_bloc on Hive, hive_ce JSON boxes, secure storage
packages/features/
  feature_auth/           AuthBloc (drives the router guard), dev session until passkeys in Season 3
  feature_home/           Balances: cache first, then network; hide-balance (hydrated)
  feature_cards/          Cards list, freeze/unfreeze (CardsBloc with droppable())
backend/                  Rust Cargo workspace
  crates/domain/          Money, Card rules (pure, no IO)
  crates/platform/        Layered config, tracing
  bins/api/               Actix-web: /health, /wms/v1/accounts, /cms/v1/cards/*; other Kast scopes answer 501
```

## Run it

```sh
# 1. API (in-memory demo data; Postgres arrives in Season 2)
cd backend && cargo run -p api            # http://localhost:8080

# 2. App
flutter pub get                           # from the repo root (pub workspace)
cd apps/consumer
flutter run --dart-define-from-file=env/dev.json           # iOS simulator
flutter run --dart-define-from-file=env/dev.android.json   # Android emulator (10.0.2.2)
```

## Check it

```sh
flutter analyze                                   # whole workspace
dart run melos run test                           # every package's tests
cd backend && cargo test && cargo clippy --all-targets
# End-to-end on a simulator, with the API running:
cd apps/consumer && flutter test integration_test --dart-define-from-file=env/dev.json -d <device-id>
```

## Notes

- Toolchain here: Flutter 3.47.2 / Dart 3.13.2. Some newest package releases need Dart 3.14, so constraints use the versions pinned in `03-system-design/flutter-architecture.md`.
- Rust builds on the default nightly. Local `stable` is 1.92; run `rustup update stable` before Season 4 (Solana crates need ≥ 1.98.1).
- `apps/consumer/assets/` holds the raw Kast APK asset dump (gitignored, not bundled). Assets a screen needs are copied into `packages/ui_kit/assets/` and declared in its `pubspec.yaml`.
- Keep Kast-branded builds on your own devices: don't publish them to a store or a public repo.
