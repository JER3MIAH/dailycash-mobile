abstract final class ApiEndpoints {
  // ── Auth ──────────────────────────────────────────────────────────────────
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyOtp = '/auth/verify-otp';
  static const String sendOtp = '/auth/send-otp';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String refreshToken = '/auth/refresh';
  static const String me = '/auth/me';

  // ── Business ──────────────────────────────────────────────────────────────
  static const String businesses = '/businesses';
  static String businessById(String id) => '/businesses/$id';

  // ── Transactions ──────────────────────────────────────────────────────────
  static const String transactions = '/transactions';
  static String transactionById(String id) => '/transactions/$id';

  // ── Debts ─────────────────────────────────────────────────────────────────
  static const String debts = '/debts';
  static String debtById(String id) => '/debts/$id';
  static String debtPayments(String debtId) => '/debts/$debtId/payments';

  // ── Contacts ──────────────────────────────────────────────────────────────
  static const String contacts = '/contacts';
  static String contactById(String id) => '/contacts/$id';

  // ── Analytics ─────────────────────────────────────────────────────────────
  static const String analyticsSnapshot = '/analytics/snapshot';
  static const String analyticsPeriod = '/analytics/period';

  // ── Staff ─────────────────────────────────────────────────────────────────
  static const String staff = '/staff';
  static const String staffInvite = '/staff/invite';
  static String staffById(String id) => '/staff/$id';
  static String staffPermissions(String id) => '/staff/$id/permissions';

  // ── Activity ──────────────────────────────────────────────────────────────
  static const String activity = '/activity';

  // ── Referral ──────────────────────────────────────────────────────────────
  static const String referralDashboard = '/referral/dashboard';
  static const String referralHistory = '/referral/history';
  static const String referralBankVerify = '/referral/verify-bank';
  static const String referralWithdrawals = '/referral/withdrawals';

  // ── Wallet ────────────────────────────────────────────────────────────────
  static const String walletHistory = '/wallet/history';

  // ── Subscriptions ─────────────────────────────────────────────────────────
  static const String subscriptionInitiate = '/subscriptions/initiate';
  static const String subscriptionManageUrl = '/subscriptions/manage-url';
  static const String subscriptionSync = '/subscriptions/sync';

  // ── Users ─────────────────────────────────────────────────────────────────
  static const String updateProfile = '/users/profile';
}
