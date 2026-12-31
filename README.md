# GroundTruth AI — Citizen Android App (Flutter / Dart)

Native Android application for the **GroundTruth AI** civic intelligence platform, built with **Flutter (Dart)** and configured for **Firebase Studio**.

## Features

- **Authentication:** Citizen Sign In & Registration (JWT persisted via `SharedPreferences`).
- **Live Backend Health Check:** Real-time API status check against the deployed backend.
- **Dashboard:** Personal report count, live city incidents, and quick report action.
- **Interactive Civic Map:** OpenStreetMap (`flutter_map`) with priority-coded incident pins, GPS recenter, and detail bottom sheet.
- **Report Civic Issue:** Camera / gallery photo evidence (`image_picker`), category selection, GPS coordinates (`geolocator`), and multipart upload.
- **My Reports & AI Analysis:** Track submitted reports and trigger on-demand AI analysis.
- **Firebase Studio Ready:** Includes `.idx/dev.nix` for one-click workspace setup and Android preview.

## Backend API Configuration

By default, the app connects to the deployed GroundTruth AI backend:

```text
https://groundtruthai-1-ydoo.onrender.com/api/v1
```

To point to a different backend URL:

```bash
flutter run --dart-define=API_BASE_URL=https://your-backend-url/api/v1
```

## Open in Firebase Studio

1. Open [Firebase Studio](https://studio.firebase.google.com).
2. Click **Import Repo** and paste:
   `https://github.com/Nithish016/citizen-app`
3. Firebase Studio automatically detects `.idx/dev.nix`, runs `flutter pub get`, and launches the Android preview.

## Run Locally

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

---

**Developer:** Gubba Nithish
