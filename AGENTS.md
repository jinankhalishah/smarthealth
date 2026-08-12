# AGENTS.md

Flutter mobile app for booking doctor consultations at local puskesmas (health centers). Uses Supabase as the backend.

## Commands
- `flutter pub get` — install dependencies
- `flutter analyze` — lint/typecheck
- `flutter test` — run tests
- `flutter run -d <device>` — run the app
- There is no `flutter test` for individual packages; `test/` contains only a default `widget_test.dart`.

## Architecture
- Entry point: `lib/main.dart` — calls `Supabase.initialize()` (URL/anon key are hardcoded there) then `runApp`.
- `lib/services/` — stateless data/API layer:
  - `supabase_service.dart` — all DB access via `Supabase.instance.client`. All methods are `static`.
  - `location_service.dart` — Geolocator permission + position helpers.
  - `routing_service.dart` — OSRM driving-route API, returns `List<LatLng>` (coords are `[longitude, latitude]` from OSRM).
- `lib/screens/` — one file per screen (login, home, dokter, peta, qr_scanner, konsultasi, etc.).
- `lib/models/puskesmas.dart` — the only model class. Note: it maps JSON `name` (not `nama`).

## Key gotchas
- Supabase URLs/anon key are committed in `main.dart` — no `.env` loading. Don't introduce a config system without agreement.
- `supabase_service.dart` returns raw `Map<String, dynamic>` from queries (Dart Map + `List<Map<String, dynamic>>`); no codegen, no fromJson converters except `Puskesmas`.
- Table `puskesmas` uses `nama`/`no_telp`/`latitude`/`longitude` in queries, but the `Puskesmas` model reads JSON `name`/`no_telp`. Keep both in sync when changing either.
- Storage bucket `foto-dokter` — `getFotoDokterUrl()` resolves partial filenames to public URLs.
- Many `print()` debug statements are scattered throughout services/screens; follow that existing style if adding diagnostics.

## Conventions
- Lints from `flutter_lints` (via `analysis_options.yaml`). Run `flutter analyze` before finishing changes.
- No tests exist beyond the boilerplate `test/widget_test.dart`, which references the default counter app and will fail if not updated.