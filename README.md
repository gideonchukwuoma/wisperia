# Wisperia

> **Daily inspiration for a better you.**

Wisperia is a premium offline-first inspirational quote app built with Flutter. It delivers curated daily quotes across multiple categories in a clean, minimalistic, and highly polished experience.

---

## Features

- **Daily Quote** — One fresh quote each day with bounce-in animation, share card, and favorite toggle
- **Yesterday's Quote** — Accessible via a subtle sheet so it never distracts from today
- **Daily Quote Calendar** — Scroll back through any day of the month and revisit previous quotes
- **Streak Tracking** — Current streak and best streak stored locally; increments on each daily open
- **Discover** — Grid of quotes searchable by text or author, with a sort & filter sheet (daily mix, author A–Z/Z–A, shortest/longest; multi-select categories)
- **Favorites** — Apple Wallet-style stacked cards with swipe-left/right card cycling
- **Quote Image Generator** — Locally generated shareable PNG cards (Minimal, Gradient, Dark, Premium templates) for WhatsApp, Instagram, X, and Facebook
- **Fully Offline** — All quotes seeded into an Isar local database on first launch; no network required
- **Platform Adaptive UI** — Material Design on Android; Cupertino + Liquid Glass navigation on iOS
- **Adaptive Navigation** — Bottom tab bar on phones; an expandable side navigation on tablets and unfolded foldables (≥ 600dp wide, starts expanded ≥ 840dp): a floating liquid glass sidebar on iOS, a Material `NavigationRail` on Android
- **Theming** — Light, Dark, and System theme modes with persistent preference
- **Ads (AdMob)** — Adaptive banner above the tab bar, native ads in the Discover grid, a frequency-capped interstitial after sharing, an app open ad on returning to the app, and a rewarded "remove ads for 24 hours" break — all gated behind Google UMP consent and iOS App Tracking Transparency

---

## Quote Categories

Discipline · Success · Leadership · Business · Wealth · Faith · Stoicism · Productivity · Focus · Relationships · Purpose · Growth

---

## Tech Stack

| Concern          | Package                                        |
| ---------------- | ---------------------------------------------- |
| State management | `flutter_riverpod`, `riverpod_generator`       |
| Navigation       | `go_router`                                    |
| Local database   | `isar`, `isar_flutter_libs`                    |
| Code generation  | `freezed`, `json_serializable`, `build_runner` |
| Fonts            | `google_fonts` (Plus Jakarta Sans)             |
| Animations       | `lottie`                                       |
| Sharing          | `share_plus`                                   |
| App info / links | `package_info_plus`, `url_launcher`            |
| In-app updates   | `in_app_update_flutter`                        |
| Notifications    | `flutter_local_notifications`                  |
| Permissions      | `permission_handler`                           |
| Icons / SVG      | `flutter_svg`                                  |
| iOS glass UI     | `liquid_glass_widgets`                         |
| Ads / consent    | `google_mobile_ads` (incl. UMP), `app_tracking_transparency` |

---

## Architecture

Clean Architecture with a feature-based folder structure. The UI layer never touches repositories or data sources directly.

```
UI → ViewModel → UseCase → Repository → Datasource → Isar
```

```
lib/
├── app/
│   ├── constants/       # AppColors, AppSpacing, AppRadius, AppDurations, AppAdUnits
│   ├── providers/       # App-wide Riverpod providers (prefs, storage, init, ads)
│   ├── routes/          # GoRouter configuration
│   ├── startup/         # Bootstrap (Isar + SharedPreferences setup)
│   └── theme/           # AppTheme, ThemeService
│
├── core/
│   ├── storage/         # IsarService
│   └── widgets/         # Shared widgets incl. CornerMarkCard, BannerAdFrame, NativeAdCard
│       └── platform/    # PlatformScaffold, PlatformButton, PlatformDialog,
│                        # PlatformTextField, PlatformNavigationBar
│
└── features/
    ├── onboarding/
    ├── splash/
    ├── home/
    ├── discover/
    ├── favorites/
    ├── settings/
    ├── navigation/
    ├── quotes/          # Domain, data, providers, services
    ├── categories/
    ├── streaks/
    ├── calendar/
    └── share_quote/
```

---

## Design System

**Font:** Plus Jakarta Sans — weights 400 / 500 / 600 / 700 / 800

**Colors:**

```dart
kcPrimary          = Color(0xFF5B5CF0)   // Brand purple
kcSecondary        = Color(0xFF8B7FFF)   // Lighter purple
kcAccent           = Color(0xFFFFB547)   // Orange accent
kcBackgroundLight  = Color(0xFFF8FAFC)
kcBackgroundDark   = Color(0xFF0F172A)
kcSurfaceLight     = Color(0xFFFFFFFF)
kcSurfaceDark      = Color(0xFF1E293B)
kcFavorite         = Color(0xFFFF5C7C)   // Heart red
kcQuoteCard        = Color(0xFFF4F2FF)   // Card fill
```

**Spacing:** 4 · 8 · 12 · 16 · 24 · 32 · 48 · 64

**Radius:** 16 · 20 · 24 · 32

**Animation durations:** 200ms · 300ms · 500ms

**Card corner marks:** quote and category cards use `CornerMarkCard`, which tucks a faded, slightly tilted `AppPngs.appIconAlt` mark into a random corner behind the content (tinted primary on light cards). The corner and tilt are seeded per card (e.g. quote id), so a card always looks the same.

---

## Screens

| Screen     | Description                                                                                   |
| ---------- | --------------------------------------------------------------------------------------------- |
| Splash     | Elastic scale + fade logo animation → routes based on onboarding state                        |
| Onboarding | 3 slides, 5-second auto-advance, per-slide progress bar, "Get Started" CTA on final slide     |
| Home       | Today's quote card (bounce animation), streak stats, calendar strip, share/favorite actions   |
| Discover   | Search bar + sort & filter bottom sheet (sort order, categories) + quote grid with native ads |
| Favorites  | Swipeable Apple Wallet-style card stack                                                       |
| Settings   | Appearance (theme), Reading (font size, animations), Notifications (daily reminder), Ads (24h ad-free via rewarded ad, privacy options in GDPR regions), About (version, rate, support, privacy policy, terms, licenses — links in `AppLinks`) |

---

## Getting Started

### Prerequisites

- Flutter SDK ≥ 3.x
- Dart SDK ≥ 3.11.3

### Setup

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Quotes are seeded automatically from `assets/data/quotes.json` on first launch and never re-read from assets afterward.

---

## Ads (Google AdMob)

| Piece | Location |
| ----- | -------- |
| App IDs | Android: `AndroidManifest.xml` (`com.google.android.gms.ads.APPLICATION_ID`) · iOS: `Info.plist` (`GADApplicationIdentifier`, currently Google's test App ID) |
| Ad unit IDs | `lib/app/constants/app_ad_units.dart` — debug builds always use Google test units; replace the `_release*` values before shipping |
| Consent + SDK init | `AdsController` in `lib/app/providers/ads_providers.dart`, started from the splash: UMP form (if required) → ATT prompt (iOS) → `MobileAds.initialize()` |
| Banner | `BannerAdFrame` wraps the main shell's tab stack; floats above the glass tab bar on iOS and extends `context.barInsets`, sits in a column above the navigation bar on Android |
| Native | `NativeAdCard` (Google small template, themed like a quote card) after every 12 quotes in Discover, max 4 |
| Interstitial | Shown after every 2nd card share (`AdsController.registerActionForInterstitial`) |
| App open | Shown when returning to the app after ≥ 30 s in the background; never on cold start or right after another full-screen ad |
| Rewarded | Settings → Ads → "Remove ads for 24 hours"; a completed view pauses all other formats for 24 h (persisted) |

Full-screen ads (interstitial, app open, rewarded) share a 2-minute cooldown.

No ads load until consent allows it. Configure the GDPR and IDFA messages in the AdMob console under **Privacy & messaging**.

---

## In-App Updates

`AppUpdateController` (`lib/app/providers/app_update_providers.dart`) checks the stores once per launch, after the main shell appears:

- **Android** — Google Play In-App Updates. Releases with in-app update priority ≥ 4 (set via the Play Developer API) run the blocking immediate flow; others download in the background and a "Update ready → Restart" dialog installs them.
- **iOS** — compares the installed version with the App Store and shows an "Update available" dialog that opens the App Store sheet in-app (StoreKit).
- "Later" snoozes that version for 3 days. Checks only succeed for store-installed builds on real devices (not simulators or sideloaded/debug installs).

---

## Future-Proof Modules

The repository interfaces are designed now so these features can be added without architecture changes:

- `QuoteExplanationRepository` — AI-powered quote explanations
- `JournalRepository` — Daily journaling
- `SyncRepository` — Backend synchronization
- `WidgetRepository` — Home screen widgets
- `SubscriptionRepository` — Premium tier
- `AudioRepository` — Audio quotes
- `AccountRepository` — User accounts
- `CloudFavoritesRepository` — Cloud-synced favorites

---

## Performance

- 60 fps target; Riverpod selectors prevent unnecessary rebuilds
- `IndexedStack` preserves tab state without remounting
- `RepaintBoundary` isolates the shareable quote card from repaints
- Quotes lazy-loaded and paginated in Discover
- Generated share images cached before export
