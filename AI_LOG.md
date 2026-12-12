# AI Log

Tool used: Claude. For each significant use: what I asked, what the AI produced, and what was wrong or what I changed.

---

## 1. Project plan and first version of the service

- **Asked:** a step-by-step plan for the project brief, then the `Country` model and the REST Countries service.
- **AI produced:** a plan in 8 steps and a first service with its own `ApiException` class, a `switch` on status codes, timeouts and safety limits.
- **What I changed:** it was too complicated compared to what we do in the workshop, and I could not have explained it in the defense. I asked for a simpler version in the same style as our `travel_journal` workshop (`ChangeNotifier`, `context.watch` to display, `context.read` to act). The final service only uses `http.get`, simple `if` on the status code and `throw Exception(...)`.

## 2. Testing the API key in the browser

- **Asked:** how to test my key before calling it from Dart.
- **AI produced:** a test URL with `&apikey=MY_KEY`.
- **What was wrong:** the API answered `general.auth_key_missing`. In the REST Countries docs the parameter is `api-key` (with a hyphen). Fixed the URL. In the app I kept the `Authorization: Bearer` header, which was already correct.

## 3. First run errors

- `Method not found: 'CountryService'`: the import was missing in `main.dart`, then the file did not exist yet. I created `services/` and `models/`.
- **401 Invalid API key:** I had launched the app with the placeholder `ta_cle` instead of my real key in `--dart-define`.
- To check that the key reached the app, the AI suggested printing the key length (not the key itself). I put the line in `main.dart`, where `apiKey` does not exist → compile error. Fixed with `CountryService.apiKey` because `apiKey` is `static`. Result: length 40, so the key was passed correctly.

## 4. "API error" without details → 403 origin not allowed

- **Problem:** after the 401 was fixed, the app only showed `API error`, so I could not know what was wrong.
- **What I changed:** the exception now contains the status code and the body: `API error ${response.statusCode}: ${response.body}`.
- **Result:** `403 origin_not_allowed`. On Chrome, `localhost` must be added to the key's allowed origins on the REST Countries dashboard. No code change needed. I kept the detailed message because it helps the user and the debugging.

## 5. Flags not displayed on Chrome

- **Problem:** red error boxes instead of flags. Two different errors: `statusCode: 0` (CORS: Flutter web could not download the image) and, for Abkhazia, `File header was [0x3c 0x21 0x44 ...]`, which is `<!DOCTYPE`: the server returned an HTML page because this territory has no flag image.
- **What I changed:** `webHtmlElementStrategy: WebHtmlElementStrategy.fallback` (Flutter uses a normal `<img>` when CORS blocks the image) and an `errorBuilder` that shows a grey flag icon.
- Also: cards were huge with `crossAxisCount: 2` on a PC screen → replaced by `SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 200)`.

## 6. Search, filter, sort and refresh

- **AI produced:** the search / region / sort logic in the provider (`filteredCountries`) and the UI in the Explore screen.
- **What I checked:** the full list `_countries` is never modified, the filtered list is recalculated from it, so filtering never calls the API again.
- **Problem found:** pull to refresh cannot be done with a mouse on Chrome. A refresh button was added in the app bar. When I added the My Trips button later, I lost the refresh button by mistake; I noticed it during the final review and put it back.

## 7. Detail screen and weather

- **AI produced:** a `StatefulWidget` that calls Open-Meteo in `initState()` and shows it with a `FutureBuilder`.
- **What I checked:** the call is not in `build()` (PS-03). The Retry button creates a new `Future` with `setState`.

## 8. Favorites, My Trips and persistence

- **AI produced:** favorites in `CountryProvider`, a `Trip` model with `toJson` / `fromJson`, a `TripsProvider`, and saving with `shared_preferences`.
- **Note:** after adding the `shared_preferences` plugin, a hot restart (`R`) is not enough: the app has to be stopped (`q`) and launched again.

## 9. Personal twist: Compare

- **AI produced:** the Compare screen with two dropdowns and a comparison table.
- **What was missing:** the brief asks to compare the area, but my model did not have it. I added `area.kilometers` to `response_fields` and an `area` field to `Country`.
- The weather of each country is fetched when the country is selected, not in `build()`, otherwise the `FutureBuilder` would call the API again on every rebuild.

## 10. Custom design

- **First proposal:** a new seed color, rounded corners and a dark mode. I refused it: it was the "default AI" style that every student would have.
- **What I asked instead:** something personal. Final design: "Sidi Bou Saïd" blue theme, country cards as postcards (flag in background), distance from Tunis on each country (Haversine formula in the model), trips shown as boarding passes `TUN ✈ FRA` with a countdown, dark / light mode with a `ThemeProvider`.

## 11. Outdated package usage: google_fonts

- **AI produced:** `textTheme: GoogleFonts.poppinsTextTheme(base.textTheme)`.
- **What was wrong:** with `google_fonts 9.0.0`, compile error: two different `TextTheme` types (one from Flutter, one from the new `material_ui` package used by google_fonts).
- **What I changed:** only the font name is passed: `fontFamily: GoogleFonts.poppins().fontFamily`.
- Also: `flutter pub add google_fonts` showed "Building with plugins requires symlink support" → I enabled Developer Mode in Windows settings.

---

## What I learned about using AI

- The AI's code often worked "in general" but not in my exact situation (Chrome, CORS, my file names, package versions).
- The most useful thing was to make errors visible (status code + body) instead of guessing.
- I always tested each step before committing, and I rewrote or simplified what I could not explain.
