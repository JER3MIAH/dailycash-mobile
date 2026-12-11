abstract final class ApiEndpoints {
  // ── Auth ──────────────────────────────────────────────────────────────────
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyOtp = '/auth/verify-otp';
  static const String resendOtp = '/auth/resend-otp';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';

  // ── User ──────────────────────────────────────────────────────────────────
  static const String me = '/users/me';

  // ── Business ──────────────────────────────────────────────────────────────
  static const String business = '/business';
  static String businessById(String id) => '/business/$id';

  // ── Transactions ──────────────────────────────────────────────────────────
  static const String transactions = '/transactions';
  static String transactionById(String id) => '/transactions/$id';

  // ── Debts ─────────────────────────────────────────────────────────────────
  static const String debts = '/debts';
  static String debtById(String id) => '/debts/$id';
  static String debtPayments(String debtId) => '/debts/$debtId/payments';
  static String debtPaymentById(String debtId, String paymentId) =>
      '/debts/$debtId/payments/$paymentId';

  // ── Contacts ──────────────────────────────────────────────────────────────
  static const String contacts = '/contacts';
  static String contactById(String id) => '/contacts/$id';

  // ── Analytics ─────────────────────────────────────────────────────────────
  static const String analyticsSummary = '/analytics/summary';
  static const String analyticsChart = '/analytics/chart';
  static const String analyticsCategories = '/analytics/categories';

  // ── Staff ─────────────────────────────────────────────────────────────────
  static const String staff = '/staff';
  static const String staffInvite = '/staff/invite';
  static String staffById(String id) => '/staff/$id';
  static String staffPermissions(String id) => '/staff/$id/permissions';

  // ── Activity ──────────────────────────────────────────────────────────────
  static const String activity = '/activity';

  // ── Referral ──────────────────────────────────────────────────────────────
  static const String referral = '/referral';
  static const String referralHistory = '/referral/history';
  static const String referralBankVerify = '/referral/bank/verify';

  // ── Wallet ────────────────────────────────────────────────────────────────
  static const String wallet = '/wallet';
  static const String walletWithdraw = '/wallet/withdraw';

  // ── Subscriptions ─────────────────────────────────────────────────────────
  static const String subscriptions = '/subscriptions';
  static const String subscriptionPlans = '/subscriptions/plans';
  static const String subscriptionInitialize = '/subscriptions/initialize';

  // ── Sync ──────────────────────────────────────────────────────────────────
  static const String sync = '/sync';
}
