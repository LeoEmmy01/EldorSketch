# Maison AI (Flutter prototype)

    flutter create . --platforms=web,android,ios
    flutter pub get
    flutter run -d chrome

Typeface: Inter. Add it under `fonts:` in pubspec.yaml, or it falls back to the system sans-serif.

## Demo vs live
- `MockDesignService` returns a *demo scene* (a vector room drawn in code). The UI labels it "Demo scene".
- Palette, flooring, curtains and lighting warmth edit that scene locally.
- Options the scene can't render (wall finish, sofa material, decor style) are flagged "Needs regeneration".
- To go live, register `ApiDesignService(dio)` in `app/bindings/initial_binding.dart`. No UI changes needed.
