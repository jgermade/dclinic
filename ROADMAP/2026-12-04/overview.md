# Dental Clinic Management Software — Project Plan

- **Status:** Stack decided (Rust + Flutter), pending validation via prototypes.
- **Plan date:** 2026-12-04 (based on draft updated 2026-12-03).
- **Detailed validation plan:** [validation-prototypes.md](validation-prototypes.md)

## Schedule

> Note: The 1–2 week validation sprint is fixed; subsequent phase durations are tentative estimates to be refined once prototypes and open scope questions are resolved.

```mermaid
gantt
    title dclinic Project Roadmap
    dateFormat YYYY-MM-DD
    section Validation
    Workspace, CI & Flutter/Rust prototypes :val, 2026-12-04, 14d
    section Foundation
    DB schema, RBAC & OpenAPI contract      :fnd, after val, 14d
    RFID hardware validation (DESFire/NTAG) :rfid, after val, 10d
    section Phase 1 (MVP)
    Auth, RBAC & audit logging              :p1_auth, after fnd, 14d
    Patients, clinical record & odontogram  :p1_pat, after p1_auth, 28d
    Schedule (cabinets & practitioners)     :p1_sch, after p1_auth, 28d
    Staff, roles & shifts                   :p1_stf, after p1_pat, 14d
    Packaging, signing & pilot rollout      :p1_pkg, after p1_stf, 14d
    section Phase 2
    Billing, payments & Veri*factu          :p2_bil, after p1_pkg, 28d
    Treatment quotes & commissions/leave    :p2_quo, after p2_bil, 21d
    section Phase 3
    Inventory, suppliers & reporting        :p3_inv, after p2_quo, 28d
    Dentist tablet app (if confirmed)       :p3_tab, after p3_inv, 28d
```

## 1. Goal

Management software for **patients and staff** at a dental clinic, covering scheduling, clinical records, billing, and role-based access control. Clients target **desktop and Android**. Maintained by a single developer (with AI assistance), which prioritizes a small number of moving parts, strong typing, and solid documentation.

## 2. Technology Stack

| Area | Decision |
|---|---|
| Backend | Rust (`axum` + `tower`) |
| Database | PostgreSQL + `sqlx` (compile-time checked queries, migrations) |
| Client | **Flutter** (desktop and Android), no WebView |
| Shared core | Rust crate with client logic, bridged to Flutter via `flutter_rust_bridge` |
| Authentication | Username + password (`argon2`, server-side) + TOTP. **No passkeys** on shared workstations |
| Quick access | RFID cards + PIN (see Section 5) |
| API contract | OpenAPI as the stable contract between server and clients |

Full rationale, accepted trade-offs, and evaluated alternatives are documented in [RECORD/2026-12-04.initial-plan-and-stack-decisions.completed.md](../../RECORD/2026-12-04.initial-plan-and-stack-decisions.completed.md).

## 3. Architecture

```text
[Flutter: desktop / Android]
        |  flutter_rust_bridge
[client-core (Rust): auth, API client, cache, sync, RFID (PC/SC)]
        |  HTTPS (OpenAPI contract)
[Rust API (axum)] --> [PostgreSQL]
        |
[Encrypted file storage]
```

### Workspace layout

- `api-types`: `serde` DTOs and validations shared between server and client.
- `client-core`: login, API client, caching, and synchronization. No direct platform I/O: HTTP, storage, and clock are injected via traits.
- `bindings-flutter`: thin export layer using `flutter_rust_bridge`.
- `server`: `axum` + `sqlx`. Persistence is not shared with clients.
- `app`: Flutter project.

### Design principles

- **Small, coarse-grained public core API:** simple DTOs; avoid chatty FFI calls.
- **Permissions (RBAC) enforced on the backend**, never solely in the UI.
- **Multi-clinic readiness (if built as a product):** PostgreSQL Row-Level Security with `clinic_id` on every table, designed from the start.
- **Files:** radiographs and documents stored in encrypted S3-compatible object storage, not in the database.
- **Password hashing performed on the server.**

## 4. Modules and Phases

### Validation (1–2 weeks)

Validate Flutter + Rust across Windows and a modest Android tablet through 7 targeted prototypes before committing to full MVP development. See [validation-prototypes.md](validation-prototypes.md).

### Phase 1 (MVP)

- **Patients:** profile, clinical history, odontogram, treatments, consents.
- **Schedule:** appointments by treatment room (cabinet) and practitioner, reminders.
- **Staff and roles:** profiles, permissions, shifts.
- **Security foundation:** authentication, audit trail, and access logging.

### Phase 2

- **Billing and payments:** split payments, insurers/mutuals; Veri\*factu compliance if applicable.
- **Treatment quotes/estimates.**
- **Treatment commissions and staff leave/vacations.**

### Phase 3

- **Inventory and suppliers.**
- **Statistics and reporting.**
- **Dentist tablet app** (if the need is confirmed).

## 5. Authentication and RFID Reader

- **Short sessions:** inactivity timeout (5–10 minutes) and automatic lock. No "remember me".
- **Fast user switching:** RFID card + short PIN on an already authenticated workstation, or password.
- **Do not rely on card UID alone** (clonable on Mifare Classic). Prefer cards with cryptographic authentication (**DESFire EV2/EV3** or **NTAG 424 DNA**) combined with a PIN.
- **Desktop reader:** PC/SC from Rust (`pcsc` crate), exposed to Flutter through the bridge. Simple fallback: keyboard-emulating reader.
- **Android:** built-in device NFC via plugin, no external reader.
- **No sensitive data in persistent cache** on shared workstations.
- **Audit logging:** record logins, failed attempts, and locks.
- **Personal devices:** if personal devices exist (e.g. a dentist's tablet), reconsider passkeys strictly for those devices.

## 6. Packaging and Updates

- **Initial desktop target:** Windows (to be confirmed with the clinic). macOS and Linux only if requested.
- **Windows installer:** MSI (WiX) for silent or policy-managed deployment, or Inno Setup/MSIX wrapping `flutter build windows` output.
- **Mandatory code signing** (EV certificate or cloud signing service) to avoid SmartScreen warnings.
- **Updates:** signed manifest (`ed25519`/`minisign`) hosted on the server; client verifies the signature before installing. Flutter lacks built-in auto-update: use a WinSparkle/Sparkle-based package or a custom updater.
- **Never interrupt an appointment:** update on close or outside clinic hours, under clinic control.
- **N-1 compatibility:** backend accepts the previous client version.
- **Staged rollout:** start with a pilot clinic.
- **Configurable deployment settings** (server URL, clinic ID, kiosk mode) via config file or registry for silent installation.
- **CI:** GitHub Actions with platform matrix, signing via repository secrets, SBOM generation, and dependency scanning (`cargo audit`, `cargo deny`).
- **Android:** signed `.aab`; distribution via private Play Store or managed APK depending on deployment model.

## 7. Security and Compliance

- Clinical records are **health data**, requiring enhanced protection under **GDPR** and **LOPDGDD** (Spain).
- Encryption in transit and at rest; column-level encryption for highly sensitive fields.
- **Append-only audit log** tracking who accesses or modifies each record.
- **Retention:** retain clinical records for statutory periods (in Spain, minimum 5 years from discharge; verify applicable regional regulations).
- Encrypted backups with periodic restore drills.
- Legal review before production (data protection, consents, clinic contracts).

## 8. Performance

- Keep the UI thread free: queries, networking, and encryption off the main thread (Dart isolates, Rust `async`).
- Large images (radiographs): decode and downscale off the UI thread; display thumbnails before full-resolution images.
- Long lists (patients, appointments): virtualize or paginate.
- Always test on the most modest target Android tablet.

## 9. Solo Maintenance Strategy

- **Repository context:** `AGENTS.md`, `ROADMAP/`, and `RECORD/` so any session or contributor can pick up the project cleanly.
- **Tests from the start**, especially for permissions, billing, and auditing, to enable safe refactoring.
- **Automate repetitive work:** CI, migrations, backups, code signing, and updates.
- **Operations:** monitoring with alerts and backups with tested restores (operational responsibility sits with the maintainer).
- **Bus-factor / Plan B:** sufficient documentation and shared access with a trusted second person if the product grows.
- **Third-party dependencies:** pin versions, archive active license texts, and review changes before upgrading.

## 10. Risks and Open Questions

- **Flutter on desktop:** text input, accessibility, and system plugins. *Mitigation:* validation prototypes.
- **Rust–Flutter bridge in CI:** cross-compilation (Android NDK, Windows). *Mitigation:* validate early in CI.
- **Custom schedule widget:** may take more effort than anticipated.
- **Scope:** single clinic or multi-clinic product? Impacts multi-tenancy, support, and compliance.
- **Clinic hardware:** confirm real operating systems and hardware at the clinic.
- **Tablet/mobile timing:** required in MVP or deferred to a later phase?
- **Kiosk mode / dedicated machines:** confirm implications if delivering dedicated devices that only run the app.

## 11. Next Steps

1. Create the **Rust workspace** (`api-types`, `client-core`, `bindings-flutter`, `server`) and the **Flutter project**.
2. Set up **CI** with the Rust–Flutter bridge building for Windows and Android.
3. Build the **validation prototypes** ([validation-prototypes.md](validation-prototypes.md)) and evaluate acceptance criteria.
4. Design the **database schema** (patients, appointments, staff, treatments, audit log).
5. Define the **RBAC permission model** (roles and actions) and the **OpenAPI contract**.
6. Test the **RFID reader** with DESFire / NTAG 424 DNA cards.
7. Resolve the open questions in Section 10 and record decisions in `RECORD/`.
