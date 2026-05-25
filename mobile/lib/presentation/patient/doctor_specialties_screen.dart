import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/async_view.dart';
import '../../domain/models/doctor_specialty.dart';
import '../../domain/models/patient_models.dart';
import '../../l10n/l10n.dart';
import 'patient_providers.dart';

const _pageBg = Color(0xFFF9FBFF);
const _headerStart = Color(0xFF1E2B86);
const _headerEnd = Color(0xFF3B4DC1);
const _titleColor = Color(0xFF161616);
const _mutedText = Color(0xFFA2A2A2);

class DoctorSpecialtiesPage extends ConsumerWidget {
  const DoctorSpecialtiesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final specialties = ref.watch(doctorSpecialtiesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFF),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: ColoredBox(
            color: _pageBg,
            child: RefreshIndicator(
              onRefresh: () => ref.refresh(doctorSpecialtiesProvider.future),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  const SliverToBoxAdapter(child: _SpecialtiesHeader()),
                  ...specialties.when(
                    loading: () => const [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _SpecialtiesLoadingState(),
                      ),
                    ],
                    error: (error, _) => [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _SpecialtiesErrorState(
                          message: error.toString(),
                          onRetry: () =>
                              ref.invalidate(doctorSpecialtiesProvider),
                        ),
                      ),
                    ],
                    data: (list) => _buildSpecialtySlivers(context, list),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSpecialtySlivers(
    BuildContext context,
    List<DoctorSpecialty> specialties,
  ) {
    if (specialties.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _EmptySpecialtiesState(),
        ),
      ];
    }

    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final scaledHeightBonus = (textScale - 1.0).clamp(0.0, 1.0).toDouble() * 56;
    final cardExtent = 244.0 + scaledHeightBonus;
    final cards = specialties.map(_SpecialtyInfo.fromModel).toList();

    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          26,
          28,
          26,
          36 + bottomPadding,
        ),
        sliver: SliverGrid(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _SpecialtyCard(specialty: cards[index]),
            childCount: cards.length,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 26,
            mainAxisSpacing: 28,
            mainAxisExtent: cardExtent,
          ),
        ),
      ),
    ];
  }
}

class DoctorsBySpecialtyPage extends ConsumerWidget {
  const DoctorsBySpecialtyPage({
    super.key,
    required this.specialtyName,
  });

  final String specialtyName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedSpecialty = specialtyName.trim();
    final specialty = _findSpecialty(selectedSpecialty);
    final provider = doctorsBySpecialtyProvider(selectedSpecialty);
    final doctors = ref.watch(provider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFF),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: ColoredBox(
            color: _pageBg,
            child: Column(
              children: [
                _DoctorsHeader(specialty: specialty),
                Expanded(
                  child: AsyncView<List<DoctorListItem>>(
                    value: doctors,
                    onRetry: () => ref.invalidate(provider),
                    data: (list) => RefreshIndicator(
                      onRefresh: () => ref.refresh(provider.future),
                      child: _DoctorsList(
                        specialty: specialty,
                        doctors: list,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpecialtiesHeader extends StatelessWidget {
  const _SpecialtiesHeader();

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: 245 + topPadding,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_headerStart, _headerEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 16,
              top: topPadding + 18,
              child: IconButton(
                icon: Icon(
                  _backIcon(context),
                  size: 34,
                  color: const Color(0xFF101426),
                ),
                onPressed: () => _closePage(context),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24, topPadding, 24, 0),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _TopHospitalIcon(),
                    const SizedBox(height: 26),
                    Text(
                      context.l10n.medicalDepartments,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 13),
                    Text(
                      context.l10n.chooseDepartment,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xB8FFFFFF),
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoctorsHeader extends StatelessWidget {
  const _DoctorsHeader({required this.specialty});

  final _SpecialtyInfo specialty;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final displayName = specialty.displayName(context);
    return SizedBox(
      height: 218 + topPadding,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_headerStart, _headerEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 16,
              top: topPadding + 18,
              child: IconButton(
                icon: Icon(
                  _backIcon(context),
                  size: 34,
                  color: const Color(0xFF101426),
                ),
                onPressed: () => _closePage(context),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24, topPadding, 24, 0),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SpecialtyCircle(specialty: specialty, size: 76),
                    const SizedBox(height: 18),
                    Text(
                      '$displayName Doctors',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      'Available specialists in $displayName',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xB8FFFFFF),
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopHospitalIcon extends StatelessWidget {
  const _TopHospitalIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.local_hospital_rounded,
        size: 46,
        color: Color(0xE61E2B86),
      ),
    );
  }
}

class _SpecialtiesLoadingState extends StatelessWidget {
  const _SpecialtiesLoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: 30,
        height: 30,
        child: CircularProgressIndicator(strokeWidth: 2.6),
      ),
    );
  }
}

class _SpecialtiesErrorState extends StatelessWidget {
  const _SpecialtiesErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFF44336),
            size: 42,
          ),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF667085),
              fontSize: 13,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.tonal(
            onPressed: onRetry,
            child: Text(context.l10n.retry),
          ),
        ],
      ),
    );
  }
}

class _EmptySpecialtiesState extends StatelessWidget {
  const _EmptySpecialtiesState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.local_hospital_rounded,
            color: Color(0xFF2AA8DF),
            size: 50,
          ),
          SizedBox(height: 16),
          Text(
            'No specialties available yet.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _titleColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecialtyCard extends StatelessWidget {
  const _SpecialtyCard({required this.specialty});

  final _SpecialtyInfo specialty;

  @override
  Widget build(BuildContext context) {
    final displayName = specialty.displayName(context);
    final description = specialty.displayDescription(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(
          '/patient/specialties/${Uri.encodeComponent(specialty.name)}/doctors',
        ),
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xD9E0E8F4)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1A2E78).withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SpecialtyCircle(specialty: specialty),
              const SizedBox(height: 20),
              Text(
                displayName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _titleColor,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _mutedText,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              if (specialty.doctorCount != null) ...[
                const SizedBox(height: 10),
                Text(
                  _doctorCountLabel(specialty.doctorCount!),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF667085),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SpecialtyCircle extends StatelessWidget {
  const _SpecialtyCircle({
    required this.specialty,
    this.size = 84,
  });

  final _SpecialtyInfo specialty;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: specialty.background,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(
        specialty.icon,
        color: specialty.foreground,
        size: size * 0.5,
      ),
    );
  }
}

class _DoctorsList extends StatelessWidget {
  const _DoctorsList({
    required this.specialty,
    required this.doctors,
  });

  final _SpecialtyInfo specialty;
  final List<DoctorListItem> doctors;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    if (doctors.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(26, 56, 26, 36 + bottomPadding),
        children: [
          _EmptyDoctorsState(specialty: specialty),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(26, 28, 26, 36 + bottomPadding),
      itemCount: doctors.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, index) => _DoctorResultCard(doctor: doctors[index]),
    );
  }
}

class _DoctorResultCard extends StatelessWidget {
  const _DoctorResultCard({required this.doctor});

  final DoctorListItem doctor;

  @override
  Widget build(BuildContext context) {
    final hasAvatar = doctor.avatarUrl?.isNotEmpty ?? false;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => context.push('/patient/book'),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE0E8F4)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1A2E78).withValues(alpha: 0.06),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: const Color(0xFFE7F5FF),
                    backgroundImage:
                        hasAvatar ? NetworkImage(doctor.avatarUrl!) : null,
                    child: hasAvatar
                        ? null
                        : const Icon(
                            Icons.person_rounded,
                            color: Color(0xFF2AA8DF),
                            size: 30,
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _titleColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          doctor.displaySpecialty,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF667085),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF7ED),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_hospital_rounded,
                      color: Color(0xFF37AA55),
                      size: 22,
                    ),
                  ),
                ],
              ),
              if (doctor.email.isNotEmpty) ...[
                const SizedBox(height: 12),
                _DoctorInfoLine(
                  icon: Icons.alternate_email_rounded,
                  text: doctor.email,
                ),
              ],
              if (doctor.phoneNumber.isNotEmpty) ...[
                const SizedBox(height: 8),
                _DoctorInfoLine(
                  icon: Icons.phone_rounded,
                  text: doctor.phoneNumber,
                ),
              ],
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: () => context.push('/patient/book'),
                  icon: const Icon(Icons.event_available_rounded, size: 18),
                  label: Text(context.l10n.bookAppointment),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DoctorInfoLine extends StatelessWidget {
  const _DoctorInfoLine({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF98A2B3), size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF667085),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyDoctorsState extends StatelessWidget {
  const _EmptyDoctorsState({required this.specialty});

  final _SpecialtyInfo specialty;

  @override
  Widget build(BuildContext context) {
    final displayName = specialty.displayName(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SpecialtyCircle(specialty: specialty, size: 88),
        const SizedBox(height: 18),
        Text(
          'No doctors found for $displayName.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _titleColor,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Pull down to refresh or choose another department.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF667085),
            fontSize: 13,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class _SpecialtyInfo {
  const _SpecialtyInfo({
    required this.name,
    this.nameAr,
    required this.description,
    this.descriptionAr,
    this.doctorCount,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  factory _SpecialtyInfo.fromModel(DoctorSpecialty specialty) {
    final style = _styleFor(specialty.name, specialty.icon);
    return _SpecialtyInfo(
      name: specialty.name,
      nameAr: specialty.nameAr,
      description: specialty.description ?? style.description,
      descriptionAr: specialty.descriptionAr,
      doctorCount: specialty.doctorCount,
      icon: style.icon,
      background: style.background,
      foreground: style.foreground,
    );
  }

  final String name;
  final String? nameAr;
  final String description;
  final String? descriptionAr;
  final int? doctorCount;
  final IconData icon;
  final Color background;
  final Color foreground;

  String displayName(BuildContext context) {
    final localized =
        Directionality.of(context) == TextDirection.rtl ? nameAr?.trim() : null;
    return localized?.isNotEmpty == true ? localized! : name;
  }

  String displayDescription(BuildContext context) {
    final localized = Directionality.of(context) == TextDirection.rtl
        ? descriptionAr?.trim()
        : null;
    return localized?.isNotEmpty == true ? localized! : description;
  }
}

class _SpecialtyStyle {
  const _SpecialtyStyle({
    required this.description,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final String description;
  final IconData icon;
  final Color background;
  final Color foreground;
}

const _defaultSpecialtyStyle = _SpecialtyStyle(
  description: 'Available doctors',
  icon: Icons.local_hospital_rounded,
  background: Color(0xFFE7F5FF),
  foreground: Color(0xFF2AA8DF),
);

const _specialtyStyles = <String, _SpecialtyStyle>{
  'cardiology': _SpecialtyStyle(
    description: 'Heart and blood vessels',
    icon: Icons.favorite_rounded,
    background: Color(0xFFFFEDED),
    foreground: Color(0xFFF44336),
  ),
  'dermatology': _SpecialtyStyle(
    description: 'Skin and hair conditions',
    icon: Icons.face_rounded,
    background: Color(0xFFFDE8F2),
    foreground: Color(0xFFE91E63),
  ),
  'pediatrics': _SpecialtyStyle(
    description: 'Children and newborn care',
    icon: Icons.child_care_rounded,
    background: Color(0xFFE9FBFF),
    foreground: Color(0xFF16BFD4),
  ),
  'orthopedics': _SpecialtyStyle(
    description: 'Bones, joints, and fractures',
    icon: Icons.accessible_rounded,
    background: Color(0xFFF6E7FA),
    foreground: Color(0xFF9C27B0),
  ),
  'neurology': _SpecialtyStyle(
    description: 'Brain and nervous system',
    icon: Icons.psychology_rounded,
    background: Color(0xFFF0F0FF),
    foreground: Color(0xFF5B5CE2),
  ),
  'internalmedicine': _SpecialtyStyle(
    description: 'General adult diseases',
    icon: Icons.accessibility_new_rounded,
    background: Color(0xFFE7F5FF),
    foreground: Color(0xFF2AA8DF),
  ),
  'internal': _SpecialtyStyle(
    description: 'General adult diseases',
    icon: Icons.accessibility_new_rounded,
    background: Color(0xFFE7F5FF),
    foreground: Color(0xFF2AA8DF),
  ),
  'dentistry': _SpecialtyStyle(
    description: 'Teeth and oral health',
    icon: Icons.sentiment_satisfied_alt_rounded,
    background: Color(0xFFFFF4E4),
    foreground: Color(0xFFF2A900),
  ),
  'ent': _SpecialtyStyle(
    description: 'Ear, nose, and throat',
    icon: Icons.hearing_rounded,
    background: Color(0xFFE9F8F7),
    foreground: Color(0xFF159D95),
  ),
  'ophthalmology': _SpecialtyStyle(
    description: 'Eye diseases and vision',
    icon: Icons.visibility_rounded,
    background: Color(0xFFEAF7ED),
    foreground: Color(0xFF37AA55),
  ),
  'eyes': _SpecialtyStyle(
    description: 'Eye diseases and vision',
    icon: Icons.visibility_rounded,
    background: Color(0xFFEAF7ED),
    foreground: Color(0xFF37AA55),
  ),
  'generalsurgery': _SpecialtyStyle(
    description: 'Surgical consultation',
    icon: Icons.medical_services_rounded,
    background: Color(0xFFFFF0E8),
    foreground: Color(0xFFE66A2C),
  ),
};

_SpecialtyInfo _findSpecialty(String name) {
  final style = _styleFor(name, null);
  return _SpecialtyInfo(
    name: name.trim().isEmpty ? 'General Medicine' : name.trim(),
    description: style.description,
    icon: style.icon,
    background: style.background,
    foreground: style.foreground,
  );
}

_SpecialtyStyle _styleFor(String name, String? iconName) {
  final normalized = _normalizeSpecialtyName(name);
  final byName = _specialtyStyles[normalized];
  if (byName != null) return byName;

  final byIcon = _specialtyStyles[_normalizeSpecialtyName(iconName ?? '')];
  return byIcon ?? _defaultSpecialtyStyle;
}

String _normalizeSpecialtyName(String value) {
  return value
      .trim()
      .toLowerCase()
      .replaceAll(' ', '')
      .replaceAll('-', '')
      .replaceAll('_', '');
}

String _doctorCountLabel(int count) =>
    count == 1 ? '1 doctor available' : '$count doctors available';

void _closePage(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/patient');
  }
}

IconData _backIcon(BuildContext context) {
  return Directionality.of(context) == TextDirection.rtl
      ? Icons.arrow_forward_rounded
      : Icons.arrow_back_rounded;
}
