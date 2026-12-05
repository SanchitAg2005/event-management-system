import 'package:fluent_ui/fluent_ui.dart';
import 'package:logger/logger.dart';
import 'package:qr_management_software/core/logging/app_logger.dart';
import 'package:qr_management_software/core/theme/app_theme.dart';

class LogsView extends StatefulWidget {
  const LogsView({super.key});

  @override
  State<LogsView> createState() => _LogsViewState();
}

class _LogsViewState extends State<LogsView> {
  Level? _selectedLevel;

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Diagnostic & System Logs'),
        commandBar: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Button(
              onPressed: () {
                AppLogger.clearLogs();
                setState(() {});
              },
              child: const Row(
                children: [
                  Icon(FluentIcons.delete, size: 14),
                  SizedBox(width: 6),
                  Text('Clear Console'),
                ],
              ),
            ),
          ],
        ),
      ),
      content: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Filter Bar
            Row(
              children: [
                const Text('Log Level Filter: ', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                const SizedBox(width: 8),
                ComboBox<Level?>(
                  value: _selectedLevel,
                  items: const [
                    ComboBoxItem<Level?>(value: null, child: Text('All Severity Levels')),
                    ComboBoxItem<Level?>(value: Level.info, child: Text('INFO Only')),
                    ComboBoxItem<Level?>(value: Level.warning, child: Text('WARNING Only')),
                    ComboBoxItem<Level?>(value: Level.error, child: Text('ERROR Only')),
                  ],
                  onChanged: (val) => setState(() => _selectedLevel = val),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Log Console Terminal Container
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A), // Slate 900
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: StreamBuilder<List<LogEntry>>(
                  stream: AppLogger.logStream,
                  initialData: AppLogger.logs,
                  builder: (context, snapshot) {
                    final allLogs = snapshot.data ?? [];
                    final filtered = _selectedLevel == null
                        ? allLogs
                        : allLogs.where((l) => l.level == _selectedLevel).toList();

                    if (filtered.isEmpty) {
                      return const Center(
                        child: Text(
                          'No diagnostic events recorded yet in this session.',
                          style: TextStyle(color: Color(0xFF64748B), fontFamily: 'Consolas', fontSize: 12),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final log = filtered[index];
                        Color color = const Color(0xFF94A3B8);
                        if (log.level == Level.error) color = const Color(0xFFF87171); // Red 400
                        if (log.level == Level.warning) color = const Color(0xFFFBBF24); // Amber 400
                        if (log.level == Level.info) color = const Color(0xFF34D399); // Emerald 400

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: SelectableText.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '[${log.formattedTime}] ',
                                  style: const TextStyle(color: Color(0xFF64748B), fontFamily: 'Consolas', fontSize: 12),
                                ),
                                TextSpan(
                                  text: '[${log.level.name.toUpperCase()}] ',
                                  style: TextStyle(color: color, fontWeight: FontWeight.bold, fontFamily: 'Consolas', fontSize: 12),
                                ),
                                TextSpan(
                                  text: log.message,
                                  style: const TextStyle(color: Color(0xFFF1F5F9), fontFamily: 'Consolas', fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
