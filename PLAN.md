# DailyCash Mobile — Build Plan

> Financial management app for small businesses, traders, and POS operators in Africa.
> Target: Android & iOS · Stack: Flutter + Riverpod + GoRouter + Dio

---

## Architecture

```
lib/
└── src/
    ├── app.dart                   # MaterialApp / GoRouter mount
    ├── core/
    │   ├── config/                # API base URL, timeouts
    │   ├── constants/             # Colors, spacing, typography, radius, durations
    │   ├── extensions/            # BuildContext helpers
    │   ├── navigation/            # GoRouter config + route constants
    │   ├── network/               # ApiClient (Dio), exceptions, endpoints, providers
    │   ├── providers/             # Cross-cutting Riverpod providers (auth, shell, theme)
    │   └── theme/                 # AppTheme (ThemeData builders)
    ├── features/
    │   ├── auth/                  # Login · Register · OTP · Forgot/Reset password
    │   ├── business/              # Business setup (post-registration)
    │   ├── shell/                 # Bottom navigation shell
    │   ├── dashboard/             # Home tab: summary cards, quick actions
    │   ├── transactions/          # Transactions tab: list, add, detail
    │   ├── debts/                 # Debts tab: receivables & payables
    │   ├── contacts/              # Customer & supplier directory
    │   ├── analytics/             # Charts, trends, category breakdown
    │   ├── staff/                 # Team management + permissions
    │   ├── referral/              # Referral dashboard + history
    │   ├── wallet/                # Wallet balance + withdrawals
    │   ├── activity/              # Audit log
    │   └── settings/              # Profile, business settings, subscription
    └── shared/
        ├── services/              # AppSnackbar, AppDialog, AppBottomSheet
        ├── utils/                 # parseUtils, formatUtils, validators
        └── widgets/               # AppButton, AppTextField, AppCard, etc.
```

Each feature follows clean architecture:
```
features/[feature]/
├── screens/                       # ConsumerWidget / ConsumerStatefulWidget
└── data/
    ├── datasources/               # Remote (Dio) + Local (Hive/SecureStorage)
    ├── models/                    # fromJson response models + request objects
    └── repositories/              # Exception wrapping, delegates to datasources
```

---

## Package Decisions

| Concern | Package | Reason |
|---|---|---|
| State management | flutter_riverpod + hooks_riverpod | Same as reference RPM-App |
| Navigation | go_router | Shell routes for bottom nav, deep linking |
| HTTP client | dio | Interceptors for auth + refresh |
| Secure storage | flutter_secure_storage | Encrypted tokens on both platforms |
| Local cache | hive_flutter | Fast NoSQL, great for preferences + sync queue |
| Typography | google_fonts (Plus Jakarta Sans) | Premium financial-app feel |
| Charts | fl_chart | Smooth, customisable, no native dependencies |
| OTP input | pinput | Purpose-built, great UX |
| Connectivity | connectivity_plus | Offline detection |
| Images | cached_network_image | Cache profile pictures |
| Shimmer | shimmer | Skeleton loading states |
| Formatting | intl | Naira + date formatting |

---

## Design System

**Font:** Plus Jakarta Sans (Google Fonts)

**Color Palette:**
- Primary: `#1A6B4A` (deep forest green — money, growth, trust)
- Primary light: `#D1FAE5`
- Accent: `#F59E0B` (amber — wealth, action)
- Income (Cash In): `#059669`
- Expense (Cash Out): `#DC2626`
- Background: `#F3F6F4`
- Surface: `#FFFFFF`
- Text primary: `#0F172A`
- Text secondary: `#64748B`

**Border radius:** 16px cards · 12px buttons · 10px inputs

**Navigation:** Bottom nav with 5 tabs:
1. Home (Dashboard)
2. Transactions
3. Debts
4. Analytics
5. More (Settings, Staff, Referral, Wallet…)

---

## Build Phases

### Phase 1 — Infrastructure ✅
- [x] pubspec.yaml
- [x] analysis_options.yaml
- [x] Android permissions
- [x] iOS permissions
- [x] Core constants (colors, spacing, typography, radius, durations)
- [x] App theme
- [x] Network layer
- [x] Navigation (GoRouter)
- [x] Shared utilities & widgets
- [x] main.dart + app.dart

### Phase 2 — Auth ✅
- [x] Auth models & requests
- [x] Auth datasource (remote + local/secure storage)
- [x] Auth repository
- [x] Auth provider (Riverpod NotifierProvider)
- [x] Splash screen (token check → redirect)
- [x] Login screen
- [x] Register screen
- [x] OTP verification screen
- [x] Forgot password screen
- [x] Reset password screen

### Phase 3 — Shell + Business Setup ✅
- [x] Business setup screen (post-registration)
- [x] Shell screen (bottom navigation)

### Phase 4 — Dashboard ✅
- [x] Dashboard models + datasource + repository
- [x] Dashboard provider
- [x] Dashboard screen (summary, quick stats, recent transactions)

### Phase 5 — Transactions ✅
- [x] Transaction models + requests
- [x] Transactions datasource + repository
- [x] Transactions provider
- [x] Transactions screen (list + filter)
- [x] Add/edit transaction screen

### Phase 6 — Debts ✅
- [x] Debt models + requests
- [x] Debts datasource + repository
- [x] Debts provider
- [x] Debts screen (receivables + payables tabs)
- [x] Add debt screen + record payment

### Phase 7 — Contacts ✅
- [x] Contact models + requests
- [x] Contacts datasource + repository
- [x] Contacts provider
- [x] Contacts screen + add contact screen

### Phase 8 — Analytics ✅
- [x] Analytics models
- [x] Analytics datasource + repository + provider
- [x] Analytics screen (charts, trends, categories)

### Phase 9 — Remaining Features ✅
- [x] Staff management (list, invite, permissions)
- [x] Referral screen
- [x] Wallet screen + withdraw
- [x] Activity log
- [x] Settings screen (profile, business, subscription)
- [x] More screen (hub for phase 9 features)

---

## API Notes
- Base URL: `http://localhost:3001` (dev) — configure for prod
- Auth: `Authorization: Bearer <accessToken>`
- Business scope: `X-Business-ID: <businessId>` on every request
- Token refresh: on 401, POST `/auth/refresh` → retry → logout on failure
- All amounts in **kobo** (NGN) → divide by 100 for display
