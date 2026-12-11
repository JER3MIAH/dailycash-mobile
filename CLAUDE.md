# DailyCash Mobile — Claude Instructions

## Project Overview

Flutter mobile app for small business cash-flow tracking. Users log income/expense transactions, track debts, manage contacts, and view analytics. The app uses a free-trial model (1 week, no card required) gated by a subscription check on the backend.

**Key packages:** `flutter_riverpod` (state), `go_router` (navigation), `hive_flutter` (local storage), `flutter_animate` (animations), `smooth_page_indicator` (onboarding), `url_launcher` (external links), `material_ui` (custom theme wrapper — exposes `context.cs` for `ColorScheme`).

---

## Animation Standards

The app uses `flutter_animate` throughout. Every screen and significant widget must feel alive — static screens are unfinished screens.

### Entry animations (required on every screen)

Use staggered fade + slide for content entering the viewport:

```dart
// Single widget
widget.animate().fadeIn(duration: 350.ms).slideY(begin: 0.08, end: 0, duration: 350.ms)

// Staggered group (use on List.generate or spread lists)
[...widgets].animate(interval: 50.ms, delay: 80.ms).fadeIn(duration: 280.ms).slideX(begin: 0.05, end: 0)

// List.builder items (index-based stagger)
itemBuilder: (_, i) => Widget(...)
    .animate(delay: (i * 40).ms)
    .fadeIn(duration: 260.ms)
    .slideX(begin: 0.04, end: 0, duration: 260.ms)
```

**Timing guidelines:**
- Primary hero (logo, big card): 300–650ms, `Curves.elasticOut` for scale
- Body text / headings: 280–350ms, `Curves.easeOut`
- Form fields: sequential 50ms intervals, start at ~180ms delay
- List items: 40–50ms per item, cap at ~8 items (don't animate item 20+)
- Delay between sections: 60–120ms

### Looping animations (use sparingly)

```dart
widget.animate(onPlay: (c) => c.repeat(reverse: true))
    .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.0, 1.0), duration: 600.ms)
```

Only for intentional "breathing" effects (e.g., loading dots). Never loop decorative elements.

### Screens with animations complete
`splash_screen`, `login_screen`, `register_screen`, `onboarding_screen`, `shell_screen`, `dashboard_screen`, `more_screen`, `transactions_screen`

### Screens still needing animation treatment
`debts_screen`, `contacts_screen`, `analytics_screen`, `activity_screen`, `staff_screen`, `wallet_screen`, `referral_screen`, `add_transaction_screen`, `add_debt_screen`, `add_contact_screen`, `verify_otp_screen`, `forgot_password_screen`, `reset_password_screen`, `business_setup_screen`, `record_payment_screen`

**Rule:** When touching any screen from the second list, add entry animations to it as part of that change. Never leave a screen in the second list after editing it.

---

## Haptic Feedback Standards

All interactive taps must trigger haptics via the central `Haptics` utility (`lib/src/core/utils/haptics.dart`). Never call `HapticFeedback` directly.

```dart
Haptics.light()      // navigation, list tile taps, filter chips, icon buttons
Haptics.medium()     // FABs, primary action buttons, confirmations
Haptics.heavy()      // destructive confirmations (delete, irreversible)
Haptics.selection()  // segmented controls, filter pill selection, toggles
```

### Where each level applies

| Element | Level |
|---|---|
| `ListTile.onTap` | `light` |
| `InkWell` navigation | `light` |
| `GestureDetector` filter/selection chips | `selection` |
| `IconButton` (non-destructive) | `light` |
| FAB `onPressed` | `medium` |
| `AppButton` primary | `light` (handled by `_withHaptics` in `app_button.dart`) |
| `AppButton` danger | `medium` (handled by `_withHaptics`) |
| Delete / sign out confirmation | `heavy` |

`AppButton` already wraps haptics internally — do not add a second call at the call site.

### Screens with haptics complete
`app_button` (all variants), `shell_screen` (tab taps), `dashboard_screen` (tiles, quick actions, FAB), `more_screen` (menu items, settings icon), `transactions_screen` (filter chips, tiles, FAB, category filter), `settings_screen` (all tiles), `login_screen` (forgot password, sign up link), `register_screen` (sign in link)

### Screens still needing haptics
Same list as animations above. Apply both together when touching a screen.

---

## Navigation & Routing

- Router: `go_router` with `StatefulNavigationShell` for the bottom tab shell
- Routes: all defined as `static const String` in `AppRoutes` (`lib/src/core/navigation/app_routes.dart`)
- Redirect logic lives in `app_router.dart`: onboarding gate (Hive `onboarding_seen`) runs before auth gate
- Use `context.push()` for stack navigation, `context.go()` for tab-level navigation
- Wrap `context.push()` returns in `unawaited()` when inside a sync callback

## Onboarding

- Shown once on first launch, gated by `Hive.box<dynamic>('prefs').get('onboarding_seen')`
- After completion: sets `onboarding_seen = true`, then `context.go(AppRoutes.splash)` to re-enter auth flow
- 4 slides: Track Every Naira → Know Who Owes You → Understand Your Business → Free for 1 Week
- Free trial messaging: **1 week free, no card required** — this appears on the last onboarding slide and the register screen badge

## State Management

- Riverpod (`flutter_riverpod`) with code-gen providers
- Auth state: `authProvider` (AsyncNotifier)
- Feature data: one provider per feature, invalidated on mutation (`ref.invalidate(provider)`)
- Local UI state (filters, loading): `StateProvider` or `StateNotifierProvider`
- Never directly invalidate a provider from a UI widget without an `onMutated` callback — keep invalidation close to the data source

## Color & Theme

- Primary green: `AppColors.primary`
- Income: `AppColors.income` (green)
- Expense: `AppColors.expense` (red)
- Debt: `AppColors.debt`
- Use `context.cs` (shorthand for `Theme.of(context).colorScheme`) for surface/text colours
- Never hardcode colours that should follow the theme (backgrounds, text on surface, dividers)
- Dark/light mode support is implemented — always test both when adding new colour usage

## Free Trial

- Duration: **1 week** (not 1 month — changed in all layers)
- Backend: calculated as `Date.now() + 7 * 24 * 60 * 60 * 1000` in `auth.service.ts`
- Mobile: shown as "1 week free · No card required" badge on register screen and final onboarding slide
- Web: landing page, register page, and ToS all say "1 week"
- Do not revert this to 1 month anywhere

## Code Style

- No trailing comments explaining what code does — names should be self-documenting
- Trailing commas on all multi-line widget constructors (linter enforces this)
- `unawaited()` import from `dart:async` for fire-and-forget futures in sync callbacks
- `const` constructors wherever possible
- Private widget classes (prefixed `_`) for sub-widgets within a screen file — don't extract to separate files unless reused across screens
