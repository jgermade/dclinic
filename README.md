# dclinic

Dental clinic management software for patients, scheduling, clinical records, staff, and billing, targeting desktop (Windows) and Android.

## Stack

- **Backend:** Rust (`axum` + `tower`), PostgreSQL + `sqlx`, OpenAPI contract
- **Shared client core:** Rust (`api-types`, `client-core`, `bindings-flutter` via `flutter_rust_bridge`)
- **Client UI:** Flutter (desktop and Android)

## Project documentation

- [`ROADMAP/2026-12-04/overview.md`](ROADMAP/2026-12-04/overview.md) — current project plan, architecture, phases, and risks.
- [`ROADMAP/2026-12-04/validation-prototypes.md`](ROADMAP/2026-12-04/validation-prototypes.md) — Flutter + Rust validation sprint plan.
- [`RECORD/`](RECORD/) — project memory and decision log (`.WIP` append-only, `.completed` read-only).
- [`AGENTS.md`](AGENTS.md) — repository conventions for AI agents and contributors (`CLAUDE.md` symlinks to it).

All code, commit messages, and Markdown documentation in this repository are written in English.
