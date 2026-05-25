import '../../core/network/backend_url.dart';

class UserProfile {
  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.avatar,
    this.specialty,
    this.gender,
    this.age,
    this.address,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String? avatar;
  final String? specialty;
  final String? gender;
  final int? age;
  final String? address;

  bool get isDoctor => role.toLowerCase() == 'doctor';
  bool get isPatient => role.toLowerCase() == 'patient';

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id']?.toString() ?? '',
        name: (json['name'] ?? json['fullName'])?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        phone: (json['phone'] ?? json['phoneNumber'])?.toString() ?? '',
        role: json['role']?.toString() ?? '',
        avatar: resolveBackendUrl(
          (json['avatar'] ?? json['avatarUrl'] ?? json['profileImageUrl'])
              ?.toString(),
        ),
        specialty: json['specialty']?.toString(),
        gender: json['gender']?.toString(),
        age: (json['age'] as num?)?.toInt(),
        address: json['address']?.toString(),
      );
}

class UpdateProfileRequest {
  UpdateProfileRequest({required this.name, required this.phone});

  final String name;
  final String phone;

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
      };
}

class PaymentMethod {
  PaymentMethod({
    required this.id,
    required this.cardHolderName,
    required this.cardBrand,
    required this.last4,
    required this.expiryMonth,
    required this.expiryYear,
    required this.isDefault,
    required this.createdAt,
  });

  final int id;
  final String cardHolderName;
  final String cardBrand;
  final String last4;
  final int expiryMonth;
  final int expiryYear;
  final bool isDefault;
  final DateTime createdAt;

  factory PaymentMethod.fromJson(Map<String, dynamic> json) => PaymentMethod(
        id: (json['id'] as num).toInt(),
        cardHolderName: json['cardHolderName'] as String? ?? '',
        cardBrand: json['cardBrand'] as String? ?? '',
        last4: json['last4'] as String? ?? '',
        expiryMonth: (json['expiryMonth'] as num?)?.toInt() ?? 1,
        expiryYear: (json['expiryYear'] as num?)?.toInt() ?? 2000,
        isDefault: json['isDefault'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );
}

class CreatePaymentMethodRequest {
  CreatePaymentMethodRequest({
    required this.cardHolderName,
    required this.cardBrand,
    required this.last4,
    required this.expiryMonth,
    required this.expiryYear,
    required this.isDefault,
  });

  final String cardHolderName;
  final String cardBrand;
  final String last4;
  final int expiryMonth;
  final int expiryYear;
  final bool isDefault;

  Map<String, dynamic> toJson() => {
        'cardHolderName': cardHolderName,
        'cardBrand': cardBrand,
        'last4': last4,
        'expiryMonth': expiryMonth,
        'expiryYear': expiryYear,
        'isDefault': isDefault,
      };
}

enum SupportTicketStatus {
  open('Open', 'Open'),
  inProgress('InProgress', 'In progress'),
  closed('Closed', 'Closed');

  const SupportTicketStatus(this.wire, this.label);
  final String wire;
  final String label;

  static SupportTicketStatus fromWire(Object? value) {
    final raw = value?.toString();
    return SupportTicketStatus.values.firstWhere(
      (status) => status.wire == raw,
      orElse: () => SupportTicketStatus.open,
    );
  }
}

class SupportTicket {
  SupportTicket({
    required this.id,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String subject;
  final String message;
  final SupportTicketStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory SupportTicket.fromJson(Map<String, dynamic> json) => SupportTicket(
        id: (json['id'] as num).toInt(),
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        status: SupportTicketStatus.fromWire(json['status']),
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );
}

class CreateSupportTicketRequest {
  CreateSupportTicketRequest({required this.subject, required this.message});

  final String subject;
  final String message;

  Map<String, dynamic> toJson() => {
        'subject': subject,
        'message': message,
      };
}
