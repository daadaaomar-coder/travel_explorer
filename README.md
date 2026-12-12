# Travel Explorer

A Flutter app to explore the world's countries, check live weather at any destination, compare two countries and plan your own trips — always **departing from Tunis**.

Atelier Flutter · Licence Informatique 3 · Polytech INTL 2026/2027

---

## Screenshots

| Explore | Detail | My Trips | Compare |
|---|---|---|---|
| ![Explore](screenshots/explore.png) | ![Detail](screenshots/detail.png) | ![My Trips](screenshots/mytrips.png) | ![Compare](screenshots/compare.png) |

---

## Features

**Explore**
- Grid of ~250 countries shown as "postcards": flag in the background, name, capital and distance from Tunis
- Search bar that filters as you type
- Filter by region, sort by name or population
- Pull to refresh (on mobile) + refresh button in the app bar (on Chrome)
- Loading indicator, error message with a **Retry** button, "No country found" when the search is empty

**Detail**
- Flag, capital, region, population, currency, distance from Tunis
- **Current weather** from Open-Meteo, chained from the country's coordinates (with its own loading / error / Retry)
- Favorite button and "Plan a trip" button

**My Trips**
- Favorites shown as a horizontal row of postcards (same reusable `CountryCard` widget)
- Planned trips shown as **boarding passes**: `TUN ✈ FRA`, dates, notes and a countdown (`D-12`)
- Favorites and trips are saved with `shared_preferences` and survive an app restart
- A favorite toggled anywhere updates instantly on Explore, Detail and My Trips (Provider)

---

## My personal twist: Compare

Pick two countries and compare them side by side: capital, region, population, area, currency and current weather.
The weather of each country is fetched only once, when the country is selected (not in `build()`).

Screen: `lib/screens/comparescreen.dart` — open it with the ⇄ icon in the Explore app bar.

## Bonus

- **Dark / light mode** (moon icon in the app bar), managed by a `ThemeProvider`
- **Custom design** "Sidi Bou Saïd": Mediterranean blue theme, Poppins font, rounded cards
- Postcard country cards, boarding-pass trip cards, distance from Tunis (Haversine formula)

---

## APIs used

| API | Used for | Key |
|---|---|---|
| [REST Countries v5](https://restcountries.com) | List of countries: name, flag, capital, region, population, currency, coordinates, area | Yes (Bearer token) |
| [Open-Meteo](https://open-meteo.com) | Current weather from the country's latitude / longitude | No |

REST Countries is loaded **once** in `CountryProvider` (3 requests: offset 0, 100, 200), never in `build()`, to respect the free quota of 1,000 requests per month.

---

## How to run

1. Install the packages:
   ```bash
   flutter pub get
   ```
2. Create a free API key on [restcountries.com](https://restcountries.com/api-keys).
   If you run on Chrome, add `localhost` to the key's **allowed origins** (otherwise the API answers `403 origin_not_allowed`).
3. Run the app and pass your key with `--dart-define`:
   ```bash
   flutter run -d chrome --dart-define=RC_API_KEY=your_key
   ```

The key is **never written in the code** and never committed. It is read with:
```dart
static const apiKey = String.fromEnvironment('RC_API_KEY');
```
Without `--dart-define`, the key is empty and the app shows "Invalid API key" with a Retry button.

---

## Project structure

```
lib/
├── main.dart                 # Providers + theme (light / dark)
├── models/
│   ├── country.dart          # Country + fromJson + distanceFromTunis
│   ├── trip.dart             # Trip + toJson / fromJson
│   └── weather.dart          # Weather + fromJson
├── services/
│   ├── countryserv.dart      # REST Countries (http, async/await, errors)
│   └── weatherserv.dart      # Open-Meteo
├── providers/
│   ├── countryprov.dart      # Countries, search, filter, sort, favorites
│   ├── tripsprov.dart        # Trips + persistence
│   └── themeprov.dart        # Dark / light mode
├── screens/
│   ├── explorescreen.dart
│   ├── detailscreen.dart
│   ├── addtripscreen.dart
│   ├── mytripscreen.dart
│   └── comparescreen.dart    # Personal twist
└── widgets/
    └── countrycard.dart      # Reusable postcard card
```

All HTTP code is in `services/`, all state in `providers/`. Widgets only display data (`context.watch`) and call provider methods (`context.read`).

---

## Error handling

| Situation | What the user sees |
|---|---|
| No internet / API down | Error message + Retry |
| Invalid API key (401) | "Invalid API key" + Retry |
| Quota reached (429) | "Quota reached" + Retry |
| Other API error | The status code and the API's message + Retry |
| Empty search result | "No country found" |
| Missing flag image | Grey flag icon instead of a crash |
| Country without capital / currency | "No capital" / "N/A" |
| Weather unavailable | "Could not load the weather" + Retry |

No request is retried automatically (to avoid repeated 4xx errors on the API key).

---

## AI usage

AI was used during this project. Every significant use, and what I had to fix, is described in [AI_LOG.md](AI_LOG.md).
