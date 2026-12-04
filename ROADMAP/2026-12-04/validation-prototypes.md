# Validation Sprint: Flutter + Rust Prototypes

- **Duration:** 1–2 weeks
- **Target platforms:** Windows desktop and a modest Android tablet
- **Parent plan:** [overview.md](overview.md)

## Schedule

```mermaid
gantt
    title Flutter + Rust Validation Sprint
    dateFormat YYYY-MM-DD
    section Setup
    Rust workspace & Flutter scaffold     :s1, 2026-12-04, 2d
    Rust-Flutter bridge & CI (Win/And)    :s2, after s1, 3d
    section Prototypes
    Long clinical form & IME              :p2, after s1, 2d
    Schedule (cabinet/day + drag & drop)  :p1, after s2, 3d
    Odontogram (CustomPainter)            :p3, after s2, 2d
    Radiograph (multi-MB + thumbnail)     :p4, after p3, 2d
    RFID + PIN login & quick user switch  :p5, after p1, 2d
    section Evaluation
    Accessibility & keyboard audit        :p7, after p5, 2d
    Go/No-Go decision & RECORD entry      :dec, after p7, 1d
```

## Prototypes to Build and Run

Each prototype must be built and exercised on both **Windows** and a **modest Android tablet**:

1. **Schedule:** treatment-room (cabinet) and day view with drag-and-drop appointment rescheduling.
2. **Long clinical form:** keyboard navigation, autocomplete, date picker, text paste, and IME behavior.
3. **Odontogram:** interactive drawing with `CustomPainter` and individual tooth selection.
4. **Radiograph:** loading a multi-megabyte image with an upfront thumbnail preview and off-UI-thread decoding/downscaling.
5. **Card + PIN login:** authentication flow and fast user switching on a shared workstation.
6. **Rust bridge:** a real call from Flutter to `client-core` on both platforms, including cross-compiled CI builds (Windows + Android NDK).
7. **Basic accessibility:** screen-reader traversal and full keyboard navigation.

## Acceptance Criteria

Evaluate all prototypes against:

- Smoothness / frame pacing on both Windows and the modest Android tablet.
- CPU and battery consumption.
- Text input quality (keyboard shortcuts, copy/paste, IME).
- Baseline accessibility (screen reader + keyboard navigation).
- Overall development effort (especially custom schedule and FFI debugging friction).

## Fallback Trigger

If Flutter fails severely on **text input** or **accessibility**, pause MVP development and re-evaluate the alternative stacks documented in [RECORD/2026-12-04.initial-plan-and-stack-decisions.completed.md](../../RECORD/2026-12-04.initial-plan-and-stack-decisions.completed.md).
