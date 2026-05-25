import 'pharmacy_order_item_model.dart';
import 'doctor_specialty.dart';

enum PharmacyOrderStatus {
  pending('Pending'),
  approved('Approved'),
  rejected('Rejected'),
  preparing('Preparing'),
  readyForPickup('ReadyForPickup'),
  completed('Completed'),
  cancelled('Cancelled');

  const PharmacyOrderStatus(this.wire);
  final String wire;

  String get label => switch (this) {
        PharmacyOrderStatus.pending => 'Pending',
        PharmacyOrderStatus.approved => 'Approved',
        PharmacyOrderStatus.rejected => 'Rejected',
        PharmacyOrderStatus.preparing => 'Preparing',
        PharmacyOrderStatus.readyForPickup => 'Ready',
        PharmacyOrderStatus.completed => 'Completed',
        PharmacyOrderStatus.cancelled => 'Cancelled',
      };

  static PharmacyOrderStatus fromWire(Object? value) {
    final s = value?.toString();
    return PharmacyOrderStatus.values.firstWhere(
      (e) => e.wire == s,
      orElse: () => PharmacyOrderStatus.pending,
    );
  }
}

class PharmacyOrder {
  PharmacyOrder({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialization,
    required this.prescriptionId,
    required this.status,
    required this.totalPrice,
    required this.notes,
    required this.rejectionReason,
    required this.createdAt,
    required this.updatedAt,
    required this.items,
  });

  final int id;
  final int patientId;
  final String patientName;
  final int? doctorId;
  final String doctorName;
  final String doctorSpecialization;
  final int? prescriptionId;
  final PharmacyOrderStatus status;
  final double totalPrice;
  final String notes;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<PharmacyOrderItem> items;

  String get doctorDisplaySpecialty =>
      doctorSpecialtyOrGeneral(doctorSpecialization);

  factory PharmacyOrder.fromJson(Map<String, dynamic> json) {
    return PharmacyOrder(
      id: json['id'] as int,
      patientId: json['patientId'] as int? ?? 0,
      patientName: json['patientName'] as String? ?? '',
      doctorId: json['doctorId'] as int?,
      doctorName: json['doctorName'] as String? ?? '',
      doctorSpecialization: readDoctorSpecialty(json, const [
        'doctorSpecialty',
        'doctorSpecialization',
        'specialty',
        'specialization',
        'department',
        'specialtyName',
      ]),
      prescriptionId: json['prescriptionId'] as int?,
      status: PharmacyOrderStatus.fromWire(json['status']),
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0,
      notes: json['notes'] as String? ?? '',
      rejectionReason: json['rejectionReason'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      items: ((json['items'] as List?) ?? const [])
          .cast<Map<String, dynamic>>()
          .map(PharmacyOrderItem.fromJson)
          .toList(),
    );
  }
}

class CreatePharmacyOrderRequest {
  CreatePharmacyOrderRequest({
    required this.patientId,
    required this.items,
    this.prescriptionId,
    this.notes,
  });

  final int patientId;
  final int? prescriptionId;
  final String? notes;
  final List<CreatePharmacyOrderItemRequest> items;

  Map<String, dynamic> toJson() => {
        'patientId': patientId,
        'prescriptionId': prescriptionId,
        'notes': notes,
        'items': items.map((e) => e.toJson()).toList(),
      };
}

class CreatePharmacyOrderItemRequest {
  CreatePharmacyOrderItemRequest({
    required this.medicineId,
    required this.quantity,
  });

  final int medicineId;
  final int quantity;

  Map<String, dynamic> toJson() => {
        'medicineId': medicineId,
        'quantity': quantity,
      };
}
