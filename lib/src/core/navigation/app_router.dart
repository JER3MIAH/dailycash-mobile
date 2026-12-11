import 'package:dailycash/src/core/navigation/app_routes.dart';
import 'package:dailycash/src/core/providers/auth_provider.dart';
import 'package:dailycash/src/features/onboarding/screens/onboarding_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:dailycash/src/features/auth/screens/forgot_password_screen.dart';
import 'package:dailycash/src/features/auth/screens/login_screen.dart';
import 'package:dailycash/src/features/auth/screens/register_screen.dart';
import 'package:dailycash/src/features/auth/screens/reset_password_screen.dart';
import 'package:dailycash/src/features/auth/screens/splash_screen.dart';
import 'package:dailycash/src/features/auth/screens/verify_otp_screen.dart';
import 'package:dailycash/src/features/business/screens/business_setup_screen.dart';
import 'package:dailycash/src/features/shell/shell_screen.dart';
import 'package:dailycash/src/features/dashboard/screens/dashboard_screen.dart';
import 'package:dailycash/src/features/transactions/screens/transactions_screen.dart';
import 'package:dailycash/src/features/transactions/screens/add_transaction_screen.dart';
import 'package:dailycash/src/features/transactions/data/models/transaction_models.dart';
import 'package:dailycash/src/features/debts/screens/debts_screen.dart';
import 'package:dailycash/src/features/debts/screens/add_debt_screen.dart';
import 'package:dailycash/src/features/analytics/screens/analytics_screen.dart';
import 'package:dailycash/src/features/more/screens/more_screen.dart';
import 'package:dailycash/src/features/contacts/screens/add_contact_screen.dart';
import 'package:dailycash/src/features/contacts/screens/contacts_screen.dart';
import 'package:dailycash/src/features/debts/data/models/debt_models.dart';
import 'package:dailycash/src/features/debts/screens/record_payment_screen.dart';
import 'package:dailycash/src/features/more/screens/activity_screen.dart';
import 'package:dailycash/src/features/more/screens/referral_screen.dart';
import 'package:dailycash/src/features/more/screens/settings_screen.dart';
import 'package:dailycash/src/features/more/screens/staff_screen.dart';
import 'package:dailycash/src/features/more/screens/wallet_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.read(authProvider.notifier);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final onboardingSeen =
          Hive.box<dynamic>('prefs').get('onboarding_seen', defaultValue: false)
              as bool;
      final location = state.uri.path;

      if (!onboardingSeen) {
        return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }

      final authStatus = ref.read(authProvider).status;

      final isAuthRoute = location.startsWith('/login') ||
          location.startsWith('/register') ||
          location.startsWith('/verify-otp') ||
          location.startsWith('/forgot-password') ||
          location.startsWith('/reset-password');

      switch (authStatus) {
        case AuthStatus.checking:
          return location == AppRoutes.splash ? null : AppRoutes.splash;

        case AuthStatus.unauthenticated:
          return isAuthRoute ? null : AppRoutes.login;

        case AuthStatus.setupRequired:
          return location == AppRoutes.businessSetup
              ? null
              : AppRoutes.businessSetup;

        case AuthStatus.authenticated:
          if (isAuthRoute ||
              location == AppRoutes.splash ||
              location == AppRoutes.businessSetup) {
            return AppRoutes.dashboard;
          }
          return null;
      }
    },
    routes: [
      // ── Onboarding ────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, __) => const OnboardingScreen(),
      ),

      // ── Auth ──────────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyOtp,
        builder: (_, state) =>
            VerifyOtpScreen(email: state.extra as String? ?? ''),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (_, state) =>
            ResetPasswordScreen(email: state.extra as String? ?? ''),
      ),
      GoRoute(
        path: AppRoutes.businessSetup,
        builder: (_, __) => const BusinessSetupScreen(),
      ),

      // ── Shell (bottom nav) ────────────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ShellScreen(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                builder: (_, __) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.transactions,
                builder: (_, __) => const TransactionsScreen(),
                routes: [
                  GoRoute(
                    path: 'add',
                    builder: (_, state) {
                      final extra = state.extra;
                      if (extra is TransactionEditData) {
                        return AddTransactionScreen(editData: extra);
                      }
                      return AddTransactionScreen(
                        initialDirection: extra as String?,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.debts,
                builder: (_, __) => const DebtsScreen(),
                routes: [
                  GoRoute(
                    path: 'add',
                    builder: (_, __) => const AddDebtScreen(),
                  ),
                  GoRoute(
                    path: 'payment',
                    builder: (_, state) => RecordPaymentScreen(
                      debt: state.extra as DebtModel,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.analytics,
                builder: (_, __) => const AnalyticsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                builder: (_, __) => const MoreScreen(),
                routes: [
                  GoRoute(
                    path: 'contacts',
                    builder: (_, __) => const ContactsScreen(),
                    routes: [
                      GoRoute(
                        path: 'add',
                        builder: (_, __) => const AddContactScreen(),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'staff',
                    builder: (_, __) => const StaffScreen(),
                  ),
                  GoRoute(
                    path: 'referral',
                    builder: (_, __) => const ReferralScreen(),
                  ),
                  GoRoute(
                    path: 'wallet',
                    builder: (_, __) => const WalletScreen(),
                  ),
                  GoRoute(
                    path: 'activity',
                    builder: (_, __) => const ActivityScreen(),
                  ),
                  GoRoute(
                    path: 'settings',
                    builder: (_, __) => const SettingsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    // Refresh router when auth state changes.
    refreshListenable: _AuthListenable(ref, authNotifier),
  );

  return router;
});

// Bridges Riverpod auth state changes into a Listenable for GoRouter.
class _AuthListenable extends ChangeNotifier {
  _AuthListenable(Ref ref, AuthNotifier notifier) {
    ref.listen(authProvider.select((s) => s.status), (_, __) {
      notifyListeners();
    });
  }
}
