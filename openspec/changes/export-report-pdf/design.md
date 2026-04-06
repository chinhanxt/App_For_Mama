# Technical Design: PDF Export & Sharing

## Overview
We will implement an export pipeline that takes the current in-memory report data, renders it into a PDF bytes document using a custom Vietnamese-compatible font, and pipes it to the system's share sheet.

## Implementation Details

### 1. External Packages
We need to add the following to `pubspec.yaml`:
- **`pdf` & `printing`**: Core PDF rendering engine.
- **`share_plus`**: System sharing dialogs.
- **`path_provider`**: To save the binary PDF data to a temporary file for sharing.

### 2. Smart Export Logic
To handle the diacritic issue (Lẩu, Gà), we will include a `ttf` font file (e.g. *Roboto*) in the assets or use a default Unicode-supporting font from `printing`'s built-in fonts if available for the PDF document.

### 3. Service Layer (`ReportExportService`)
A new service class will manage the PDF layout:
- `generatePDF`: Takes `List<ReportEntry>` and `String title`.
- Draws a table with three columns: **No.**, **Item Name**, **Quantity**.
- A standard header with the app name and the report period.
- A footer with the total quantity and the export date.

### 4. Controller Layer (`AppController`)
Add a new method `exportCurrentReport()`:
1. Shows a "busy" indicator or status message during generation.
2. Generates PDF bytes using `ReportExportService`.
3. Saves to a temporary file `report_[timestamp].pdf`.
4. Triggers `Share.shareXFiles`.

### 5. UI Layer (`ReportsScreen`)
- Add a "Share" icon button in the `ScreenShell.trailing` area.
- This button will only be visible if `reportEntries` is not empty.

## Risks & Trade-offs
- **PDF File Size**: Embedding custom fonts will increase the app size slightly (~1-2MB).
- **Platform Specifics**: PDF generation and file sharing may behave slightly differently between Android and iOS (sharing sheets vary).
