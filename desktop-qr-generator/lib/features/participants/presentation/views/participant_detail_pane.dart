import 'dart:io';
import 'dart:typed_data';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:qr_management_software/core/config/config_manager.dart';
import 'package:qr_management_software/core/theme/app_theme.dart';
import 'package:qr_management_software/features/participants/domain/entities/participant.dart';
import 'package:qr_management_software/features/participants/presentation/bloc/participant_bloc.dart';
import 'package:qr_management_software/features/qr_generator/infrastructure/isolate_qr_worker.dart';
import 'package:qr_management_software/features/delivery/presentation/bloc/delivery_bloc.dart';

class ParticipantDetailPane extends StatefulWidget {
  final Participant participant;
  final VoidCallback onClose;

  const ParticipantDetailPane({
    super.key,
    required this.participant,
    required this.onClose,
  });

  @override
  State<ParticipantDetailPane> createState() => _ParticipantDetailPaneState();
}

class _ParticipantDetailPaneState extends State<ParticipantDetailPane> {
  Uint8List? _previewBytes;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  @override
  void didUpdateWidget(covariant ParticipantDetailPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.participant.registrationId != widget.participant.registrationId) {
      _loadPreview();
    }
  }

  Future<void> _loadPreview() async {
    final outDir = ConfigManager().appConfig.outputDirectory;
    final file = File(p.join(outDir, '${widget.participant.registrationId}.png'));
    if (file.existsSync()) {
      final bytes = await file.readAsBytes();
      if (mounted) setState(() => _previewBytes = bytes);
    } else {
      if (mounted) setState(() => _previewBytes = null);
    }
  }

  Future<void> _generateQr() async {
    setState(() => _isGenerating = true);
    try {
      final worker = IsolateQrWorker();
      final file = await worker.generateSingleQr(widget.participant);
      final bytes = await file.readAsBytes();
      if (mounted) {
        setState(() {
          _previewBytes = bytes;
          _isGenerating = false;
        });
        displayInfoBar(
          context,
          builder: (context, close) => InfoBar(
            title: const Text('QR Pass Generated'),
            content: Text('Successfully rendered to ${file.path}'),
            severity: InfoBarSeverity.success,
            onClose: close,
          ),
        );
        // Trigger reload to update list state
        context.read<ParticipantBloc>().add(LoadParticipantsEvent(
          query: context.read<ParticipantBloc>().state.searchQuery,
        ));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isGenerating = false);
        displayInfoBar(
          context,
          builder: (context, close) => InfoBar(
            title: const Text('Generation Failed'),
            content: Text(e.toString()),
            severity: InfoBarSeverity.error,
            onClose: close,
          ),
        );
      }
    }
  }

  Future<void> _openOutputFolder() async {
    final outDir = ConfigManager().appConfig.outputDirectory;
    final file = File(p.join(outDir, '${widget.participant.registrationId}.png'));
    if (file.existsSync()) {
      await OpenFile.open(file.path);
    } else {
      await OpenFile.open(outDir);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.participant;

    return Container(
      width: 440,
      decoration: const BoxDecoration(
        color: AppTheme.surfaceColor,
        border: Border(left: BorderSide(color: AppTheme.borderColor)),
      ),
      child: Column(
        children: [
          // Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              color: AppTheme.cardColor,
              border: Border(bottom: BorderSide(color: AppTheme.borderColor)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                    const SizedBox(height: 2),
                    Text(p.registrationId, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryColor)),
                  ],
                ),
                IconButton(
                  icon: const Icon(FluentIcons.chrome_close, size: 14),
                  onPressed: widget.onClose,
                ),
              ],
            ),
          ),

          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // QR Preview Section
                  Center(
                    child: Container(
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.borderColor),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(10),
                      child: _previewBytes != null
                          ? Image.memory(_previewBytes!)
                          : const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(FluentIcons.q_r_code, size: 40, color: AppTheme.textMuted),
                                  SizedBox(height: 8),
                                  Text(
                                    'No QR Pass on Disk',
                                    style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Action Buttons Grid
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: _isGenerating ? null : _generateQr,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(FluentIcons.q_r_code, size: 14),
                                const SizedBox(width: 6),
                                Text(_previewBytes != null ? 'Re-render Pass' : 'Generate QR Pass'),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Tooltip(
                        message: 'Open Output Directory',
                        child: Button(
                          onPressed: _previewBytes != null ? _openOutputFolder : null,
                          child: const Icon(FluentIcons.folder_open, size: 14),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Tooltip(
                        message: 'Print Entry Badge',
                        child: Button(
                          onPressed: () {
                            context.read<DeliveryBloc>().add(PrintBadgesEvent([p]));
                          },
                          child: const Icon(FluentIcons.print, size: 14),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Tooltip(
                        message: 'Dispatch Email Pass',
                        child: Button(
                          onPressed: () {
                            context.read<DeliveryBloc>().add(SendSingleEmailEvent(p));
                          },
                          child: const Icon(FluentIcons.mail, size: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Participant Profile Details Card
                  const Text('Participant Profile', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: Column(
                      children: [
                        _buildInfoRow('Email Address', p.email),
                        _buildInfoRow('WhatsApp Phone', p.whatsapp),
                        _buildInfoRow('Institution', p.institution),
                        _buildInfoRow('Course / Branch', '${p.course} (Sem ${p.semester})'),
                        _buildInfoRow('Age / Gender', '${p.age} / ${p.gender}'),
                        _buildInfoRow('Payment UTR', p.paymentUTR),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Enrolled Events
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Enrolled Events', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                      Text('${p.enrolledEvents.length} enrolled', style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (p.enrolledEvents.isEmpty)
                    const Text('No events enrolled yet.', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary))
                  else
                    ...p.enrolledEvents.map((ev) => Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.borderColor),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(ev.eventName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                                  Text(ev.category, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: ev.registrationType == 'TEAM' ? Colors.purple.withValues(alpha: 0.1) : Colors.blue.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  ev.registrationType,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: ev.registrationType == 'TEAM' ? Colors.purple : Colors.blue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
