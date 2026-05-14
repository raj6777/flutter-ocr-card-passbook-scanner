# OCR Card & Passbook Scanner

A Flutter technical assignment project that demonstrates OCR (Optical Character Recognition

https://github.com/user-attachments/assets/51a9e841-dda7-4a27-ad0e-90f224ad7bef

) and manual document parsing capabilities for banking and credit cards.

## 🚀 Overview

This application allows users to scan Credit/Debit cards and Bank Passbooks using the device camera or gallery. It leverages **Google ML Kit** for text recognition and implements **custom manual parsing logic** in Dart to extract structured information without relying on third-party parsing libraries or backend services.

## ✨ Features

- **Card Scanner**: Extracts Card Number, Expiry Date, and Card Holder Name.
- **Passbook Scanner**: Extracts Account Holder Name, Account Number, and IFSC Code.
- **Luhn Algorithm**: Mandatory manual implementation for card number validation.
- **Security**: Card numbers are always masked in the UI; full numbers are never displayed.
- **Duplicate Scan Detection**: Prevents processing the same document multiple times consecutively.
- **Material 3 UI**: Clean, modern interface with robust loading and error states.

## 🛠 Tech Stack

- **Flutter SDK**: 3.32.0
- **Language**: Dart
- **State Management**: BLoC (Business Logic Component)
- **OCR Engine**: Google ML Kit Text Recognition
- **Image Selection**: Image Picker

## 🏗 Architecture

The project follows a clean architecture pattern using **BLoC <Event, State>**.
- **No Cubit used**: Strictly uses BLoC to manage complex state transitions and events.
- **Repository Pattern**: Decouples services from business logic.
- **Parser Layer**: Pure Dart logic for all text extraction and validation.
- **Service Layer**: Thin wrappers around external plugins.

### Folder Structure
```
lib/
  app.dart          # App root and dependency injection
  main.dart         # Entry point
  blocs/            # Business logic (Events/States)
  models/           # Data entities (CardDetails, BankDetails)
  parsers/          # Manual parsing logic and Luhn algorithm
  repositories/     # Data coordination layer
  services/         # Image picking and OCR services
  utils/            # Text cleaning and masking helpers
  ui/
    screens/        # Feature screens
    widgets/        # Reusable UI components
test/               # Comprehensive unit tests for parsers and Luhn
```

## ⚙️ Steps to Run

1. **Clone the repository.**
2. **Ensure Flutter 3.32.0 is installed.**
   ```bash
   PATH=/Users/agilemac58/Documents/fluttersdk/flutter_3.32.0/bin:$PATH
   ```
3. **Install dependencies:**
   ```bash
   flutter pub get
   ```
4. **Run unit tests:**
   ```bash
   flutter test
   ```
5. **Run the app:**
   ```bash
   flutter run
   ```

## 🤖 Android Setup

- **Permissions**:
  - `CAMERA`: For real-time document scanning.
  - `READ_MEDIA_IMAGES` / `READ_EXTERNAL_STORAGE`: For gallery picking.
- **Min SDK**: 21 (Required by ML Kit)
- **Permissions are pre-configured** in `AndroidManifest.xml`.

## 📦 Libraries Used

- `flutter_bloc`: State management.
- `equatable`: Value-based equality for states and models.
- `google_mlkit_text_recognition`: On-device OCR processing.
- `image_picker`: Camera and gallery access.
- `path_provider`: Local file path handling.

## 🧠 Core Algorithms & Logic

### 1. Luhn Algorithm
Manually implemented to validate Credit/Debit card numbers.
- Normalizes input (removes spaces/hyphens).
- Iterates from right to left.
- Doubles every second digit; subtracts 9 if the result is > 9.
- Returns true if total sum modulo 10 is zero.

### 2. Card Parser
- **Number Extraction**: Uses regex and cleaning (O → 0, I/l → 1) to find 13-19 digit candidates. Validates via Luhn.
- **Expiry**: Detects `MM/YY`, `MM-YY`, `MM YY`, and `MMYY`. Normalizes to `MM/YY`.
- **Name**: Filters out keywords like "VISA", "DEBIT", "BANK" and identifies uppercase alphabetic lines.

### 3. Passbook Parser
- **IFSC**: Matches the Indian standard `[A-Z]{4}0[A-Z0-9]{6}`.
- **Account Number**: Uses label-based proximity search (e.g., "A/C No") and digit-count heuristics (9-18 digits). Intelligently ignores phone numbers and PIN codes.
- **Name**: Extracts values near "Name" labels or uses uppercase line fallbacks while excluding banking terminology.

## ⚠️ Assumptions & Edge Cases

- **Assumptions**: Documents are in English/Latin script. Standard document layouts are generally followed.
- **Edge Cases Handled**:
  - OCR noise (misreading 'O' as '0' or 'I' as '1' in numeric fields).
  - Varied date formats for card expiry.
  - Inconsistent spacing and hyphenation in account/card numbers.
  - User cancellation during image picking.
  - Consecutive duplicate scans of the same document.

## 📝 What Was Skipped
- **iOS Configuration**: Android is the primary supported platform for this assignment. iOS setup is minimal.
- **Real-time Camera Stream**: Used `image_picker` for stability and to focus on the parsing logic as per requirements.

## 🧪 Testing
Run `flutter test` to execute the comprehensive suite of parser tests, ensuring the manual logic is robust against noisy OCR data and various formatting styles.

## 💬 Interview Discussion Notes
- **Why BLoC instead of Cubit?** BLoC provides better traceability for events and is better suited for the complex asynchronous flows involved in OCR processing.
- **Manual Parsing**: Instead of an AI-based parser, manual logic was used to demonstrate algorithmic thinking, regex proficiency, and handling of OCR edge cases.
- **Masking**: Security-first approach by masking card numbers at the model/utility level before they reach the UI.

## 🚀 Future Improvements
- Support for multi-lingual document parsing.
- Real-time bounding box visualization over the camera feed.
- Advanced image pre-processing (grayscale, contrast adjustment) to improve OCR accuracy on low-quality prints.
