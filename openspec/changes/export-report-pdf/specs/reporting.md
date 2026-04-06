# Specification: Export Report to PDF

## Overview
This specification defines the functional requirements for generating a PDF document representing the current report view and sharing it through the standard system share interface.

## Requirements

### R1: Data Integrity
- The PDF exported must exactly match the data shown in the active report on the device (Daily, Monthly, or Yearly).
- If filters or specific dates are selected, the PDF MUST use that data.

### R2: Vietnamese Support
- All characters (including diacritics like đ, ă, â, ơ, ư, etc.) must render correctly in the generated PDF.
- The item names (Tôm, Gà, Lẩu, v.v) must be readable without encoding errors.

### R3: Presentation Structure
- **Header**: Centered title of the report (e.g., "Báo cáo ngày 06/04/2026").
- **Table**: A simple numbered list with columns for "STT" (Serial Number), "Tên món" (Item Name), and "Số lượng" (Quantity).
- **Footer**: A summary row showing the total amount for the period.
- **Font**: Use a clear, professional sans-serif font (like Roboto).

### R4: Sharing Capability
- When export is successful, the system "Share Sheet" must appear, suggesting compatible apps like Zalo, Messenger, Mail, and Files.
- The file name of the exported PDF should follow the pattern: `bao_cao_ngay_DD_MM_YYYY.pdf`.

### R5: User Feedback
- During generation, show a progress message (Busy state).
- If an error occurs (e.g. storage full), show an error status.

## Non-Functional Requirements
- **Performance**: The PDF generation should complete in under 2 seconds on modern mobile devices.
- **Memory**: The PDF should avoid large graphics or images to keep the shared file size minimal (<500KB).
