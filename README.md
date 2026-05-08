# Divine Daily

Divine Daily is a Flutter Android/iOS app with three screens: splash, god selection, and home. Users pick a devotional focus, receive five IST reminders per day, view AI-generated Hindi/English blessings, play mantra audio, and share the daily card text.

## Features

- 12 cards: Shiva, Krishna, Lakshmi, Hanuman, Ganesha, Durga, Saraswati, Rama, Allah, Prophet, Jesus, Mary
- GPT-4o daily quote/story generation
- SerpAPI Google Search and Google Images via REST
- Unsplash Source fallback images
- Offline cache with `shared_preferences`
- Local notifications at 6 AM, 9 AM, 12 PM, 6 PM, and 9 PM IST
- FCM-ready initialization
- WorkManager background refresh
- Mantra audio hooks through `audioplayers`
- WhatsApp/share sheet support through `share_plus`

## Setup

1. Install Flutter.
2. Copy `.env.example` to `.env`.
3. Add keys:

```env
OPENAI_KEY=sk-your-openai-key
SERPAPI_KEY=your-serpapi-key
FCM_KEY=server-key-used-by-your-backend-only
```

The user prompt had `SKEPAPI_KEY`; the code supports both `SERPAPI_KEY` and `SKEPAPI_KEY`, but `SERPAPI_KEY` is the intended spelling.

4. Add Firebase files:

- Android: `android/app/google-services.json`
- iOS: `ios/Runner/GoogleService-Info.plist`

5. Add mantra audio MP3 files:

```text
assets/audio/shiva.mp3
assets/audio/krishna.mp3
assets/audio/lakshmi.mp3
assets/audio/hanuman.mp3
assets/audio/ganesha.mp3
assets/audio/durga.mp3
assets/audio/saraswati.mp3
assets/audio/rama.mp3
assets/audio/allah.mp3
assets/audio/prophet.mp3
assets/audio/jesus.mp3
assets/audio/mary.mp3
```

6. Install packages and run:

```bash
flutter pub get
flutter run
```

## Build

```bash
flutter build apk --release
flutter build ios --release
```

## Notes

- SerpAPI is implemented with `http` because no reliable current `serpapi` package is exposed on pub.dev. The official endpoint used is `https://serpapi.com/search.json`.
- If platform folders need regeneration for your Flutter version, run `flutter create --platforms=android,ios .` from the project root, then reapply package identifiers if needed.
- FCM server keys should not be shipped in mobile apps for production. Use a backend or Firebase Cloud Functions for server-triggered push campaigns.
