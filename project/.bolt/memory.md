# Project memory

## Product intent & audience

- Project "الشبح" (from GitHub `hic7am9/29`); Arabic-language apartment/booking management app.
- Domain model: sites (مواقع) → apartments (شقق) → bookings (حجوزات) + guest archive (أرشيف الضيوف).
- Includes cloud functions: iCal calendar export and external platform sync — deployed and active.
- Single-user ownership: all rows assigned to user `hic7am.skills@gmail.com`.

## Brand personality & voice

- Arabic-speaking user; assistant responds in Arabic.
- Concise, functional tone fits the "الشبح" name.

## Visual design & UX direction

- No confirmed visual/UX details yet; inspect codebase before proposing design changes.

## Decisions, constraints & rationale

- Repo imported, dependencies installed, build verified error-free; version deployed to server.
- Backup data restored into database via a temporary edge function executing SQL server-side (data too large for direct tools); function deleted after completion.
- Restored: 5 sites, 21 apartments, 550 bookings, 498 guest-archive records; each apartment linked to its current booking.
- Script had a reversed condition for linking current bookings — fixed manually (booking IDs preserved) and verified integrity: no apartments without sites, no bookings without apartments, all rows owned by the user.
- Temporary SQL script files and import tooling cleaned up after completion.
- A prior `invalid_credentials` login error was purely a wrong password; account itself is intact.

## Open questions & assumptions

- Unknown: external sync target platforms, intended audience, upcoming feature priorities.
- Assumption (to confirm): app centers on booking/calendar management.