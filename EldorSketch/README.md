# EldorSketch

    flutter create . --platforms=web,android,ios
    flutter pub get
    flutter run -d chrome

Typeface: Inter. Add it under `fonts:` in pubspec.yaml, or it falls back to the system sans-serif.

## API connection
- The app uses `https://eldor-fastapi.onrender.com` by default. Override it with `--dart-define=ELDOR_API_URL=https://your-api-host`.
- Register or log in with an email and password. Access tokens are stored with `flutter_secure_storage`.
- Design generation requires a room photo. The app uploads it, creates a project, queues a generation job, polls its status, and displays the completed image.
- Project palettes are saved through the API. The current API does not persist material/lighting options or provide project rename/delete, duplicate, or regeneration endpoints; those controls are kept local or hidden where appropriate.
- Google sign-in is not available because the API does not expose an OAuth endpoint.
