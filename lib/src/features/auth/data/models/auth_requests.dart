class LoginRequest {
  const LoginRequest({required this.email, required this.password});

  final String email;
  final String password;

  Map<String, dynamic> toJson() => {
        'email': email.trim().toLowerCase(),
        'password': password,
      };
}

class RegisterRequest {
  const RegisterRequest({
    required this.email,
    required this.name,
    required this.password,
    this.referralCode,
  });

  final String email;
  final String name;
  final String password;
  final String? referralCode;

  Map<String, dynamic> toJson() => {
        'email': email.trim().toLowerCase(),
        'name': name.trim(),
        'password': password,
        if (referralCode != null && referralCode!.isNotEmpty)
          'referralCode': referralCode,
      };
}

class VerifyOtpRequest {
  const VerifyOtpRequest({required this.email, required this.otp});

  final String email;
  final String otp;

  Map<String, dynamic> toJson() => {
        'email': email.trim().toLowerCase(),
        'otp': otp.trim(),
      };
}

class ResendOtpRequest {
  const ResendOtpRequest({required this.email});

  final String email;

  Map<String, dynamic> toJson() => {
        'email': email.trim().toLowerCase(),
      };
}

class ForgotPasswordRequest {
  const ForgotPasswordRequest({required this.email});

  final String email;

  Map<String, dynamic> toJson() => {
        'email': email.trim().toLowerCase(),
      };
}

class ResetPasswordRequest {
  const ResetPasswordRequest({
    required this.email,
    required this.otp,
    required this.password,
  });

  final String email;
  final String otp;
  final String password;

  Map<String, dynamic> toJson() => {
        'email': email.trim().toLowerCase(),
        'otp': otp.trim(),
        'password': password,
      };
}

class CreateBusinessRequest {
  const CreateBusinessRequest({
    required this.name,
    required this.type,
  });

  final String name;
  final String type;

  Map<String, dynamic> toJson() => {
        'name': name.trim(),
        'type': type,
      };
}
