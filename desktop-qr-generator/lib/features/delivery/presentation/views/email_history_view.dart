import 'dart:io';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:qr_management_software/core/theme/app_theme.dart';
import 'package:qr_management_software/features/delivery/domain/entities/email_history_record.dart';
import 'package:qr_management_software/features/delivery/presentation/bloc/delivery_bloc.dart';

class EmailHistoryView extends StatefulWidget {
  const EmailHistoryView({super.key});

  @override
  State<EmailHistoryView> createState() => _EmailHistoryViewState();
}

class _EmailHistoryViewState extends State<EmailHistoryView> {
  String _selectedFilter = 'ALL'; // ALL, PENDING, SENDING, SENT, FAILED
  String? _selectedBatchFilter; // null = All Batches
  final TextEditingController _searchCtrl = TextEditingController();
  final Set<String> _selectedRegIds = {};
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

  @override
  void initState() {
    super.initState();
    context.read<DeliveryBloc>().add(LoadEmailHistoryEvent());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<EmailHistoryRecord> _filterRecords(List<EmailHistoryRecord> records) {
    final query = _searchCtrl.text.trim().toLowerCase();

    return records.where((r) {
      // 1. Status Filter
      if (_selectedFilter != 'ALL') {
        if (r.emailStatus.name.toUpperCase() != _selectedFilter) {
          return false;
        }
      }

      // 2. Batch Filter
      if (_selectedBatchFilter != null) {
        if (r.batchId != _selectedBatchFilter) {
          return false;
        }
      }

      // 3. Search Query
      if (query.isNotEmpty) {
        final matchesId = r.registrationId.toLowerCase().contains(query);
        final matchesName = r.participantName.toLowerCase().contains(query);
        final matchesEmail = r.email.toLowerCase().contains(query);
        if (!matchesId && !matchesName && !matchesEmail) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  void _showRecordDetails(EmailHistoryRecord record) {
    showDialog(
      context: context,
      builder: (ctx) => ContentDialog(
        title: Text('${record.participantName} (${record.registrationId})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Recipient Email:', record.email),
            _buildDetailRow('Delivery Status:', record.emailStatus.name.toUpperCase(), color: _getStatusFg(record.emailStatus)),
            _buildDetailRow('QR Code on Disk:', record.qrGenerated ? 'Yes (Valid PNG)' : 'No'),
            _buildDetailRow('Sent Timestamp:', record.sentAt != null ? _dateFormat.format(record.sentAt!) : 'Not Delivered'),
            _buildDetailRow('Last Attempt:', record.lastAttemptAt != null ? _dateFormat.format(record.lastAttemptAt!) : 'Never'),
            _buildDetailRow('Retry Count:', '${record.retryCount}'),
            _buildDetailRow('SMTP Duration:', '${record.smtpDuration} ms'),
            _buildDetailRow('Batch ID:', record.batchId ?? 'Single Send'),
            const SizedBox(height: 14),
            if (record.failureReason != null && record.failureReason!.isNotEmpty) ...[
              const Text('Failure Diagnostic & Classification:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textPrimary)),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.statusErrorBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppTheme.statusErrorFg.withValues(alpha: 0.3)),
                ),
                child: SelectableText(
                  record.failureReason!,
                  style: const TextStyle(color: AppTheme.statusErrorFg, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (record.smtpResponse != null && record.smtpResponse!.isNotEmpty) ...[
              const Text('Available SMTP Diagnostics:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textPrimary)),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxHeight: 120),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    record.smtpResponse!,
                    style: const TextStyle(fontSize: 11, fontFamily: 'Consolas', color: AppTheme.textPrimary),
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          Button(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color ?? AppTheme.textPrimary)),
        ],
      ),
    );
  }

  Color _getStatusFg(EmailDeliveryStatus status) {
    switch (status) {
      case EmailDeliveryStatus.sent:
        return AppTheme.statusSuccessFg;
      case EmailDeliveryStatus.failed:
        return AppTheme.statusErrorFg;
      case EmailDeliveryStatus.sending:
        return AppTheme.statusInfoFg;
      case EmailDeliveryStatus.pending:
        return AppTheme.statusWarningFg;
    }
  }

  Color _getStatusBg(EmailDeliveryStatus status) {
    switch (status) {
      case EmailDeliveryStatus.sent:
        return AppTheme.statusSuccessBg;
      case EmailDeliveryStatus.failed:
        return AppTheme.statusErrorBg;
      case EmailDeliveryStatus.sending:
        return AppTheme.statusInfoBg;
      case EmailDeliveryStatus.pending:
        return AppTheme.statusWarningBg;
    }
  }

  Future<void> _exportCsv(BuildContext context) async {
    final logsDir = Directory(p.join(Directory.current.path, 'logs'));
    if (!logsDir.existsSync()) {
      logsDir.createSync(recursive: true);
    }
    final targetPath = p.join(logsDir.path, 'email_history_export_${DateTime.now().millisecondsSinceEpoch}.csv');
    context.read<DeliveryBloc>().add(ExportEmailHistoryCsvEvent(targetPath));

    displayInfoBar(
      context,
      builder: (ctx, close) => InfoBar(
        title: const Text('CSV Export Generated'),
        content: Text('File saved to: $targetPath'),
        severity: InfoBarSeverity.success,
        action: Button(
          onPressed: () => OpenFile.open(targetPath),
          child: const Text('Open CSV File'),
        ),
        onClose: close,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeliveryBloc, DeliveryState>(
      builder: (context, state) {
        final filteredRecords = _filterRecords(state.historyRecords);
        final selectedRecords = state.historyRecords.where((r) => _selectedRegIds.contains(r.registrationId)).toList();

        // Extract available unique batches
        final batchIds = state.batchHistory.map((b) => b.batchId).toList();

        return ScaffoldPage(
          header: PageHeader(
            title: const Text('Delivery History & Reports'),
            commandBar: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Button(
                  onPressed: () => context.read<DeliveryBloc>().add(LoadEmailHistoryEvent()),
                  child: const Row(
                    children: [
                      Icon(FluentIcons.refresh, size: 14),
                      SizedBox(width: 6),
                      Text('Refresh'),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Button(
                  onPressed: () => _exportCsv(context),
                  child: const Row(
                    children: [
                      Icon(FluentIcons.excel_document, size: 14),
                      SizedBox(width: 6),
                      Text('Export CSV'),
                    ],
                  ),
                ),
                if (state.failedEmails > 0) ...[
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: state.status == DeliveryOpStatus.running
                        ? null
                        : () {
                            context.read<DeliveryBloc>().add(RetryFailedEmailsEvent());
                          },
                    child: Row(
                      children: [
                        const Icon(FluentIcons.sync_occurence, size: 14),
                        const SizedBox(width: 6),
                        Text('Retry Failed (${state.failedEmails})'),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          content: Column(
            children: [
              // Filter Tabs, Batch Dropdown & Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        // Filter Buttons
                        _buildFilterButton('ALL', 'All (${state.historyRecords.length})'),
                        const SizedBox(width: 6),
                        _buildFilterButton('SENT', 'Delivered (${state.sentEmails})'),
                        const SizedBox(width: 6),
                        _buildFilterButton('FAILED', 'Failed (${state.failedEmails})'),
                        const SizedBox(width: 6),
                        _buildFilterButton('PENDING', 'Queued (${state.pendingEmails})'),
                        const SizedBox(width: 14),

                        // Batch Dropdown Filter
                        if (batchIds.isNotEmpty) ...[
                          ComboBox<String?>(
                            value: _selectedBatchFilter,
                            placeholder: const Text('All Batches'),
                            items: [
                              const ComboBoxItem<String?>(
                                value: null,
                                child: Text('All Batches'),
                              ),
                              ...batchIds.map((b) => ComboBoxItem<String?>(
                                    value: b,
                                    child: Text('Batch $b'),
                                  )),
                            ],
                            onChanged: (val) => setState(() => _selectedBatchFilter = val),
                          ),
                        ],

                        const Spacer(),

                        // Search Box
                        SizedBox(
                          width: 260,
                          child: TextBox(
                            controller: _searchCtrl,
                            placeholder: 'Search ID, Name, or Email...',
                            prefix: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Icon(FluentIcons.search, size: 14),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),

                    // Dedicated Batch Actions Bar for selected rows
                    if (selectedRecords.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.3)),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryColor.withValues(alpha: 0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Text(
                              '${selectedRecords.length} record(s) selected',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary, fontSize: 13),
                            ),
                            const Spacer(),
                            Button(
                              onPressed: () => setState(() => _selectedRegIds.clear()),
                              child: const Text('Deselect All'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: state.status == DeliveryOpStatus.running
                                  ? null
                                  : () {
                                      context.read<DeliveryBloc>().add(RetrySelectedEmailsEvent(selectedRecords));
                                    },
                              child: Row(
                                children: [
                                  const Icon(FluentIcons.mail, size: 14),
                                  const SizedBox(width: 6),
                                  Text('Retry Selected (${selectedRecords.length})'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Divider(),

              // Data Table / List
              Expanded(
                child: filteredRecords.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(FluentIcons.history, size: 40, color: AppTheme.textMuted),
                            SizedBox(height: 12),
                            Text('No email delivery records match your current filter.', style: TextStyle(color: AppTheme.textSecondary)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        itemCount: filteredRecords.length,
                        separatorBuilder: (_, __) => const Divider(style: DividerThemeData(thickness: 0.5)),
                        itemBuilder: (context, i) {
                          final r = filteredRecords[i];
                          final isSelected = _selectedRegIds.contains(r.registrationId);

                          return ListTile(
                            leading: Checkbox(
                              checked: isSelected,
                              onChanged: (val) {
                                setState(() {
                                  if (val ?? false) {
                                    _selectedRegIds.add(r.registrationId);
                                  } else {
                                    _selectedRegIds.remove(r.registrationId);
                                  }
                                });
                              },
                            ),
                            title: Row(
                              children: [
                                Text(r.participantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textPrimary)),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppTheme.cardColor,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: AppTheme.borderColor),
                                  ),
                                  child: Text(r.registrationId, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.primaryColor)),
                                ),
                                if (r.batchId != null) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: AppTheme.backgroundColor,
                                      borderRadius: BorderRadius.circular(3),
                                      border: Border.all(color: AppTheme.borderColor),
                                    ),
                                    child: Text(r.batchId!, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                                  ),
                                ],
                              ],
                            ),
                            subtitle: Text('${r.email} • Last attempt: ${r.lastAttemptAt != null ? _dateFormat.format(r.lastAttemptAt!) : "Pending"}', style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildStatusBadge(r.emailStatus),
                                const SizedBox(width: 8),
                                Tooltip(
                                  message: 'View Full Diagnostic Details',
                                  child: IconButton(
                                    icon: const Icon(FluentIcons.info, size: 14),
                                    onPressed: () => _showRecordDetails(r),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterButton(String filterKey, String label) {
    final isSelected = _selectedFilter == filterKey;
    return ToggleButton(
      checked: isSelected,
      onChanged: (_) => setState(() => _selectedFilter = filterKey),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  Widget _buildStatusBadge(EmailDeliveryStatus status) {
    Color fg = _getStatusFg(status);
    Color bg = _getStatusBg(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: fg),
      ),
    );
  }
}
