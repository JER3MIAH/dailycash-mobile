import 'package:dailycash/src/shared/utils/parse_utils.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.username,
    required this.referralCode,
    required this.referralBalance,
    required this.role,
    this.phone,
    this.businesses = const [],
    this.subscription,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: parseToString(json['id']),
        email: parseToString(json['email']),
        name: parseToString(json['name']),
        username: parseToString(json['username']),
        referralCode: parseToString(json['referralCode']),
        referralBalance: parseToInt(json['referralBalance']),
        role: parseToString(json['role'], fallback: 'USER'),
        phone: parseToStringOrNull(json['phone']),
        businesses:
            parseToList(json['businesses'] ?? [], BusinessModel.fromJson),
        subscription: parseToObjectOrNull(
          json['subscription'],
          SubscriptionModel.fromJson,
        ),
      );

  final String id;
  final String email;
  final String name;
  final String username;
  final String referralCode;
  final int referralBalance;
  final String role;
  final String? phone;
  final List<BusinessModel> businesses;
  final SubscriptionModel? subscription;

  bool get hasSetupBusiness => businesses.isNotEmpty;
  bool get isAdmin => role == 'ADMIN';
  bool get isStaff => role == 'STAFF';
  bool get isOnTrial => subscription == null || subscription!.isTrial;
  bool get hasTeamPlan =>
      subscription != null &&
      subscription!.isTeamPlan &&
      subscription!.isActive;
  int? get trialDaysLeft => subscription?.daysUntilExpiry;
}

class BusinessModel {
  const BusinessModel({
    required this.id,
    required this.name,
    required this.type,
    this.userId,
  });

  factory BusinessModel.fromJson(Map<String, dynamic> json) => BusinessModel(
        id: parseToString(json['id']),
        name: parseToString(json['name']),
        type: parseToString(json['type'], fallback: 'SHOP'),
        userId: parseToStringOrNull(json['userId']),
      );

  final String id;
  final String name;
  final String type;
  final String? userId;
}

class SubscriptionModel {
  const SubscriptionModel({
    required this.id,
    required this.plan,
    required this.status,
    this.currentPeriodEnd,
    this.isAdminGranted = false,
    this.isUnlimited = false,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) =>
      SubscriptionModel(
        id: parseToString(json['id']),
        plan: parseToString(json['plan'], fallback: 'PRO'),
        status: parseToString(json['status'], fallback: 'ACTIVE'),
        currentPeriodEnd: parseToDateTime(json['currentPeriodEnd']),
        isAdminGranted: json['isAdminGranted'] as bool? ?? false,
        isUnlimited: json['isUnlimited'] as bool? ?? false,
      );

  final String id;
  final String plan;
  final String status;
  final DateTime? currentPeriodEnd;
  final bool isAdminGranted;
  final bool isUnlimited;

  bool get adminGrantExpired =>
      isAdminGranted &&
      !isUnlimited &&
      currentPeriodEnd != null &&
      currentPeriodEnd!.isBefore(DateTime.now());

  bool get isTrialExpired =>
      isTrial &&
      currentPeriodEnd != null &&
      currentPeriodEnd!.isBefore(DateTime.now());

  bool get isActive => status == 'ACTIVE';
  bool get isTrial => status == 'TRIAL';
  bool get isPastDue => status == 'PAST_DUE';
  bool get isCancelling => status == 'CANCELLING';
  bool get isCancelled => status == 'CANCELLED' || status == 'EXPIRED';
  bool get isTeamPlan => plan == 'TEAM' || plan == 'BUSINESS';

  int? get daysUntilExpiry {
    if (currentPeriodEnd == null) return null;
    final days = currentPeriodEnd!.difference(DateTime.now()).inDays;
    return days >= 0 ? days : 0;
  }

  String get planDisplayName => isTeamPlan ? 'Team' : 'Solo';
  String get planPrice => isTeamPlan ? '₦3,000/month' : '₦1,000/month';

  String get statusDisplayName => switch (status) {
        'TRIAL' => 'Free Trial',
        'ACTIVE' => 'Active',
        'PAST_DUE' => 'Payment Due',
        'CANCELLING' => 'Cancelling',
        'CANCELLED' || 'EXPIRED' => 'Inactive',
        _ => status,
      };

  String? get periodEndLabel {
    if (currentPeriodEnd == null) return null;
    return switch (status) {
      'TRIAL' => 'Trial ends',
      'CANCELLING' => 'Access until',
      'PAST_DUE' => 'Expires',
      _ => 'Next renewal',
    };
  }
}

class AuthResponse {
  const AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
        accessToken: parseToString(json['accessToken']),
        refreshToken: parseToString(json['refreshToken']),
        user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      );

  final String accessToken;
  final String refreshToken;
  final UserModel user;
}
