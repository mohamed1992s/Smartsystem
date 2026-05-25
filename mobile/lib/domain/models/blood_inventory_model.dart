class BloodInventory {
  BloodInventory({
    required this.id,
    required this.bloodType,
    required this.availableUnits,
    required this.reservedUnits,
    required this.minimumRequiredUnits,
    required this.isLowStock,
    required this.lastUpdatedAt,
  });

  final int id;
  final String bloodType;
  final int availableUnits;
  final int reservedUnits;
  final int minimumRequiredUnits;
  final bool isLowStock;
  final DateTime lastUpdatedAt;

  factory BloodInventory.fromJson(Map<String, dynamic> json) {
    return BloodInventory(
      id: _asInt(json['id']),
      bloodType: json['bloodType'] as String? ?? '',
      availableUnits: _asInt(json['availableUnits']),
      reservedUnits: _asInt(json['reservedUnits']),
      minimumRequiredUnits: _asInt(json['minimumRequiredUnits']),
      isLowStock: json['isLowStock'] as bool? ?? false,
      lastUpdatedAt:
          DateTime.tryParse(json['lastUpdatedAt']?.toString() ?? '') ??
              DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class AdjustBloodInventoryRequest {
  AdjustBloodInventoryRequest({
    required this.bloodType,
    required this.unitsChange,
    this.reason,
  });

  final String bloodType;
  final int unitsChange;
  final String? reason;

  Map<String, dynamic> toJson() => {
        'bloodType': bloodType,
        'unitsChange': unitsChange,
        'reason': _nullIfBlank(reason),
      };
}

const standardBloodTypes = <String>[
  'A+',
  'A-',
  'B+',
  'B-',
  'AB+',
  'AB-',
  'O+',
  'O-',
];

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

String? _nullIfBlank(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
