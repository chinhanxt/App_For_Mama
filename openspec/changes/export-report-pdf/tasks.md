# Tasks: Export Report to PDF

## Phase 1: Environment & Dependencies
- [x] Add `pdf`, `printing`, `share_plus`, `path_provider` to `pubspec.yaml`.
- [x] Download a Vietnamese-compatible font (e.g. *Roboto*) and add it to `assets/fonts/`.
- [x] Update `pubspec.yaml` assets section for the new font.

## Phase 2: PDF Logic
- [x] Create `ReportExportService` in `lib/core/services/report_export_service.dart`.
- [x] Implement PDF document creation using the `pdf` package.
- [x] Design the table layout with columns: Number, Name, Quantity.
- [x] Ensure the title uses the report date (e.g., "Báo cáo ngày 06/04/2026").
- [x] Ensure full Vietnamese Unicode support with embedded fonts.

## Phase 3: State Management
- [x] Update `AppController` to handle the export process.
- [x] Add `isExporting` flag if needed for long-running generation.
- [x] Implement file saving to temporary directory using `path_provider`.
- [x] Integrate `share_plus` to open the system share sheet.

## Phase 4: UI
- [x] Update `lib/features/reports/reports_screen.dart`.
- [x] Add a share icon button to the `ScreenShell.trailing`.
- [x] Show a "Exporting PDF..." status while generating.

## Phase 5: QA
- [x] Verify Vietnamese accents render correctly in the final PDF.
- [x] Verify the file name follows the specified pattern.
- [x] Test sharing to external applications in local development.
