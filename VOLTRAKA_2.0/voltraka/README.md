# VOLTRAKA 2.0 — Dart Console Project

VOLTRAKA is a terminal-based electrical fault reporting and EDSA field operations program for Sierra Leone. This version keeps the original three user levels and adds the selected version 2.0 features.

## Scope
- Dart console application only.
- No authentication or login; selecting a role/profile is a demonstration, not identity verification.
- No database. Records are stored in local JSON files.
- No GUI / Flutter.
- No automated tests included.
- No third-party Dart packages required.

## Run
Install Dart SDK 3.0 or later, open this project folder in a terminal, then run:

```bash
dart run bin/voltraka.dart
```

## User levels

### Citizen
- Submit electrical fault reports with district, chiefdom, community and optional landmark.
- Receive a submission receipt with a unique reference code.
- View and track own reports through a dated timeline.
- Receive electrical safety warnings for emergency/high-risk reports.
- View the count and basic details of active incidents recorded in a specified community. This is an awareness count, not a live EDSA outage map or proof that every household is affected.
- Duplicate-report warning for matching active issue/location.

### EDSA Field Officer
- Select one of the sample officer profiles.
- View available and assigned reports.
- Accept an assigned report.
- Complete an inspection checklist.
- Assess fault severity; Emergency severity raises report priority to Emergency.
- Record repair materials/equipment.
- Request reinspection while repair is in progress.
- Update investigation, confirmation, repair, rejection and resolution status.
- View activity history for assigned reports.

### Administrator
- View, search, assign and reassign reports; view report details and timeline.
- View system and district statistics.
- Compare officer assigned, active and resolved counts and completion rates.
- Monitor active emergency reports and reports at least three days old.
- Review reassignment history and the system activity log.
- Create and restore JSON backups.

## Data storage and backup

The program automatically loads and saves `data/voltraka_data.json`. The folder/file is created the first time data is saved. Reports, status timelines, checklist items, materials, officer actions, reassignment history and the activity log are persisted. Reference numbers continue from the highest saved number after restart.

Backups are written to `backups/` as timestamped JSON files. To restore, use Administrator → Restore JSON backup and enter the backup file path, for example `backups/voltraka_backup_2026-12-09T22-30-00.000.json`.

**Important:** Keep the `data` and `backups` folders with the project. Do not edit the JSON file while the program is running. Make an extra copy of the project folder for off-device backup.

## Report workflow

Submitted → Assigned → Under investigation → Fault confirmed → Repair in progress → Resolved.

The existing permitted transitions remain enforced. Reports may be rejected before closure. Reinspection is recorded as a request/event; it does not silently reopen or change the report status. An administrator/officer must then update progress through the permitted workflow.

## Reference codes

A report receives a code such as `VLT-2026-000001`. The counter is restored from saved reports so it continues after restarting. Do not delete or manually alter reference codes in the JSON file.

## Safety notice

The terminal displays general safety guidance for reported fallen lines, exposed wires, electrical fires and emergency priority. VOLTRAKA does not contact EDSA or emergency services automatically. Citizens must use official local reporting/emergency channels. Never approach or touch electrical equipment to inspect it.

## Limitations
- No authentication: anyone at the computer can select any role/profile. Do not use this prototype as a secure public service.
- The three field officers are sample profiles; the program is not connected to EDSA staff records.
- Citizen profiles are matched by name. Two citizens with the same name may share a profile.
- Community awareness uses only reports entered into this copy of VOLTRAKA; it is not a verified real-time outage feed.
- Officer performance figures are simple counts, not a formal quality or productivity assessment.
- JSON files are local files, not a database. There is no multi-computer synchronization or simultaneous-user protection.
- No automated tests were added, as requested.
