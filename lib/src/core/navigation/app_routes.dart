abstract final class AppRoutes {
  // ── Onboarding ────────────────────────────────────────────────────────────
  static const String onboarding = '/onboarding';

  // ── Auth ──────────────────────────────────────────────────────────────────
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String verifyOtp = '/verify-otp';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String businessSetup = '/setup-business';

  // ── Shell (bottom nav host) ───────────────────────────────────────────────
  static const String shell = '/home';

  // ── Tabs ──────────────────────────────────────────────────────────────────
  static const String dashboard = '/home/dashboard';
  static const String transactions = '/home/transactions';
  static const String debts = '/home/debts';
  static const String analytics = '/home/analytics';
  static const String more = '/home/more';

  // ── Transactions sub-routes ───────────────────────────────────────────────
  static const String addTransaction = '/home/transactions/add';
  static const String transactionDetail = '/home/transactions/detail';

  // ── Debts sub-routes ──────────────────────────────────────────────────────
  static const String addDebt = '/home/debts/add';
  static const String debtDetail = '/home/debts/detail';
  static const String recordPayment = '/home/debts/payment';

  // ── Contacts ──────────────────────────────────────────────────────────────
  static const String contacts = '/home/more/contacts';
  static const String addContact = '/home/more/contacts/add';
  static const String contactDetail = '/home/more/contacts/detail';

  // ── Staff ─────────────────────────────────────────────────────────────────
  static const String staff = '/home/more/staff';
  static const String inviteStaff = '/home/more/staff/invite';

  // ── Referral & Wallet ─────────────────────────────────────────────────────
  static const String referral = '/home/more/referral';
  static const String wallet = '/home/more/wallet';
  static const String withdraw = '/home/more/wallet/withdraw';

  // ── Activity ──────────────────────────────────────────────────────────────
  static const String activity = '/home/more/activity';

  // ── Settings ──────────────────────────────────────────────────────────────
  static const String settings = '/home/more/settings';
  static const String editProfile = '/home/more/settings/profile';
  static const String subscription = '/home/more/settings/subscription';
}
