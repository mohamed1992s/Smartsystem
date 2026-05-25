class DoctorSpecialty {
  const DoctorSpecialty({
    required this.name,
    this.nameAr,
    this.description,
    this.descriptionAr,
    this.doctorCount,
    this.icon,
  });

  final String name;
  final String? nameAr;
  final String? description;
  final String? descriptionAr;
  final int? doctorCount;
  final String? icon;

  factory DoctorSpecialty.fromJson(Object? value) {
    if (value is String) {
      return DoctorSpecialty(name: value.trim());
    }

    final json = value is Map<String, dynamic> ? value : <String, dynamic>{};
    return DoctorSpecialty(
      name: _readString(json, const ['name', 'specialty', 'specialization']),
      nameAr: _readNullableString(json, const ['nameAr', 'arabicName']),
      description: _readNullableString(
          json, const ['description', 'details', 'summary']),
      descriptionAr: _readNullableString(
          json, const ['descriptionAr', 'arabicDescription']),
      doctorCount:
          _readInt(json, const ['doctorCount', 'count', 'doctorsCount']),
      icon: _readNullableString(json, const ['icon', 'iconName']),
    );
  }
}

String readDoctorSpecialty(
  Map<String, dynamic> json,
  List<String> keys,
) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) continue;

    final text = value.toString().trim();
    if (text.isNotEmpty) return text;
  }

  return '';
}

String doctorSpecialtyOrGeneral(String? specialty) {
  final text = specialty?.trim() ?? '';
  return text.isEmpty ? 'General' : text;
}

String _readString(Map<String, dynamic> json, List<String> keys) {
  final value = _readNullableString(json, keys);
  return value ?? '';
}

String? _readNullableString(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) continue;

    final text = value.toString().trim();
    if (text.isNotEmpty) return text;
  }

  return null;
}

int? _readInt(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) continue;
    if (value is int) return value;
    if (value is num) return value.toInt();

    final parsed = int.tryParse(value.toString());
    if (parsed != null) return parsed;
  }

  return null;
}
