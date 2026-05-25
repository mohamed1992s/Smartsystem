class BloodDonation {
  BloodDonation({
    required this.id,
    required this.donorName,
    this.donorPhone,
    required this.donorBloodType,
    required this.unitsDonated,
    required this.donationDate,
    this.notes,
    required this.createdAt,
  });

  final int id;
  final String donorName;
  final String? donorPhone;
  final String donorBloodType;
  final int unitsDonated;
  final DateTime donationDate;
  final String? notes;
  final DateTime createdAt;

  factory BloodDonation.fromJson(Map<String, dynamic> json) {
    return BloodDonation(
      id: _asInt(json['id']),
      donorName: json['donorName'] as String? ?? '',
      donorPhone: json['donorPhone'] as String?,
      donorBloodType: json['donorBloodType'] as String? ?? '',
      unitsDonated: _asInt(json['unitsDonated']),
      donationDate: DateTime.tryParse(json['donationDate']?.toString() ?? '') ??
          DateTime.now(),
      notes: json['notes'] as String?,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class CreateBloodDonationRequest {
  CreateBloodDonationRequest({
    required this.donorName,
    this.donorPhone,
    required this.donorBloodType,
    required this.unitsDonated,
    required this.donationDate,
    this.notes,
  });

  final String donorName;
  final String? donorPhone;
  final String donorBloodType;
  final int unitsDonated;
  final DateTime donationDate;
  final String? notes;

  Map<String, dynamic> toJson() => {
        'donorName': donorName,
        'donorPhone': _nullIfBlank(donorPhone),
        'donorBloodType': donorBloodType,
        'unitsDonated': unitsDonated,
        'donationDate': donationDate.toUtc().toIso8601String(),
        'notes': _nullIfBlank(notes),
      };
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

String? _nullIfBlank(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
