class PharmacyOrderItem {
  PharmacyOrderItem({
    required this.medicineId,
    required this.medicineNameEn,
    required this.medicineNameAr,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  final int medicineId;
  final String medicineNameEn;
  final String medicineNameAr;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  String get displayName =>
      medicineNameEn.isNotEmpty ? medicineNameEn : medicineNameAr;

  factory PharmacyOrderItem.fromJson(Map<String, dynamic> json) {
    return PharmacyOrderItem(
      medicineId: json['medicineId'] as int? ?? 0,
      medicineNameEn: json['medicineNameEn'] as String? ?? '',
      medicineNameAr: json['medicineNameAr'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 0,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0,
    );
  }
}
