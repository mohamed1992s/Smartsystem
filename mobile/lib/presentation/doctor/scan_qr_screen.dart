import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../domain/models/patient_qr_models.dart';
import 'follow_up_helpers.dart';

/// Doctor: scan a patient's QR with the camera. On success, the backend
/// returns a [ScannedPatient] summary that we render inline with a CTA to
/// open the full patient record.
class ScanQrScreen extends ConsumerStatefulWidget {
  const ScanQrScreen({super.key});

  @override
  ConsumerState<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends ConsumerState<ScanQrScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
  );
  bool _busy = false;
  ScannedPatient? _result;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture cap) async {
    if (_busy || _result != null) return;
    final raw = cap.barcodes.firstWhere(
      (b) => (b.rawValue ?? '').isNotEmpty,
      orElse: () => const Barcode(),
    );
    final payload = raw.rawValue;
    if (payload == null || payload.isEmpty) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final patient = await ref.read(patientQrServiceProvider).scan(payload);
      if (!mounted) return;
      await _controller.stop();
      setState(() {
        _result = patient;
        _busy = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _busy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _busy = false;
      });
    }
  }

  Future<void> _scanAgain() async {
    setState(() {
      _result = null;
      _error = null;
    });
    await _controller.start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan patient QR'),
        actions: [
          IconButton(
            tooltip: 'Toggle torch',
            onPressed: () => _controller.toggleTorch(),
            icon: const Icon(Icons.flash_on_outlined),
          ),
          IconButton(
            tooltip: 'Switch camera',
            onPressed: () => _controller.switchCamera(),
            icon: const Icon(Icons.cameraswitch_outlined),
          ),
        ],
      ),
      body: _result != null
          ? _ScanResult(
              result: _result!,
              onScanAgain: _scanAgain,
              onOpen: () =>
                  context.push('/doctor/patients/${_result!.patientId}'),
            )
          : Stack(
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: _onDetect,
                ),
                _ScannerOverlay(busy: _busy, error: _error),
              ],
            ),
    );
  }
}

class _ScannerOverlay extends StatelessWidget {
  const _ScannerOverlay({required this.busy, this.error});
  final bool busy;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Stack(
      children: [
        // Reticle
        Center(
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
        ),
        if (busy)
          const Positioned.fill(
            child: ColoredBox(
              color: Colors.black54,
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
        if (error != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 24 + bottomPadding,
            child: Material(
              color: Colors.red.shade700,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  error!,
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ScanResult extends StatelessWidget {
  const _ScanResult({
    required this.result,
    required this.onScanAgain,
    required this.onOpen,
  });
  final ScannedPatient result;
  final VoidCallback onScanAgain;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fmtDob = DateFormat('MMM d, y');
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomPadding),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(Icons.person, color: scheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          result.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${result.gender.name.toUpperCase()} · DOB ${fmtDob.format(result.dateOfBirth)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  RiskChip(
                    label: result.conditionLevel.label,
                    color: conditionColor(result.conditionLevel),
                  ),
                  if (result.latestRiskLevel != null)
                    RiskChip(
                      label: 'Risk: ${result.latestRiskLevel!.label}',
                      color: riskColor(result.latestRiskLevel!),
                    ),
                  if (result.openAlerts > 0)
                    RiskChip(
                      label:
                          '${result.openAlerts} alert${result.openAlerts == 1 ? '' : 's'}',
                      color: Colors.red.shade700,
                    ),
                  if (result.hasActivePlan)
                    RiskChip(label: 'Active plan', color: scheme.primary),
                ],
              ),
              const SizedBox(height: 16),
              _kv(context, 'Diagnosis',
                  result.diagnosis.isEmpty ? '—' : result.diagnosis),
              _kv(context, 'Phone',
                  result.phoneNumber.isEmpty ? '—' : result.phoneNumber),
              if (result.lastCheckInAt != null)
                _kv(
                  context,
                  'Last check-in',
                  DateFormat('MMM d, h:mm a').format(result.lastCheckInAt!),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: onOpen,
          icon: const Icon(Icons.open_in_new),
          label: const Text('Open patient record'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onScanAgain,
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('Scan another'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
          ),
        ),
      ],
    );
  }

  Widget _kv(BuildContext context, String k, String v) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              k,
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(v, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
