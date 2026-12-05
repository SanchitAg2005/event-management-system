import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:technika_volunteer_app/features/scanner/presentation/controllers/scanner_controller.dart';
import 'package:technika_volunteer_app/features/attendance/data/attendance_repository.dart';
import 'package:technika_volunteer_app/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:technika_volunteer_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:technika_volunteer_app/features/admin/presentation/views/live_monitor_view.dart';
import 'package:technika_volunteer_app/shared/routes/app_router.dart';
import 'package:technika_volunteer_app/core/theme/app_theme.dart';
import 'package:technika_volunteer_app/core/database/app_database.dart';
import 'package:technika_volunteer_app/core/services/secure_storage_service.dart';
import 'package:technika_volunteer_app/features/scanner/presentation/widgets/participant_verification_dialog.dart';
import 'package:technika_volunteer_app/features/scanner/presentation/widgets/manual_search_view.dart';
import 'package:drift/drift.dart' show Value;

class ScannerView extends ConsumerStatefulWidget {
  const ScannerView({super.key});

  @override
  ConsumerState<ScannerView> createState() => _ScannerViewState();
}

class _ScannerViewState extends ConsumerState<ScannerView> with WidgetsBindingObserver, RouteAware {
  MobileScannerController? _cameraController;
  bool _hasPermission = false;
  bool _isInitializing = true;
  Key _scannerKey = UniqueKey();

  // Mode: Camera QR Scanner vs. Manual Search (for students without phones)
  bool _isManualSearchMode = false;

  // Scanned Session statistics
  int _presentCount = 0;
  int _duplicateCount = 0;
  int _invalidCount = 0;

  // Admin selection state
  bool _adminEventConfigured = false;
  bool _isConfiguringAdminEvent = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadInitialStats();
    _checkAdminPreset();
  }

  Future<void> _checkAdminPreset() async {
    final authState = ref.read(authControllerProvider);
    if (authState.isAdmin) {
      final activeEvent = await SecureStorageService().getAssignedEventId();
      if (activeEvent != null && activeEvent != 'ALL_EVENTS' && activeEvent.isNotEmpty) {
        setState(() {
          _adminEventConfigured = true;
        });
        _requestAndStartCamera();
      } else {
        setState(() {
          _isInitializing = false;
        });
      }
    } else {
      _requestAndStartCamera();
    }
  }

  Future<void> _loadInitialStats() async {
    final present = await ref.read(databaseProvider).getPresentAttendanceCount();
    if (mounted) {
      setState(() {
        _presentCount = present;
      });
    }
  }

  Future<void> _requestAndStartCamera() async {
    if (!mounted) return;
    setState(() => _isInitializing = true);

    final status = await Permission.camera.request();
    if (status.isGranted || status.isLimited) {
      _startFreshController();
      if (mounted) {
        setState(() {
          _hasPermission = true;
          _isInitializing = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _hasPermission = false;
          _isInitializing = false;
        });
      }
    }
  }

  void _startFreshController() {
    _cameraController?.dispose();
    _cameraController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
      returnImage: false,
      autoStart: false,
    );
    _scannerKey = UniqueKey();

    // Start manually only if the scanner tab is active
    final activeTab = ref.read(activeTabProvider);
    final authState = ref.read(authControllerProvider);
    final shouldRun = !authState.isAdmin || _adminEventConfigured;
    if (activeTab == 0 && shouldRun) {
      _cameraController?.start();
    }
  }

  void _restartCamera() {
    setState(() {
      _isInitializing = true;
    });
    Future.delayed(const Duration(milliseconds: 200), () {
      _startFreshController();
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) {
      ref.read(routeObserverProvider).subscribe(this, route);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null) return;
    if (state == AppLifecycleState.resumed) {
      _cameraController?.start();
    } else if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _cameraController?.stop();
    }
  }

  @override
  void didPushNext() {
    // Covered by pushed route (Notifications, Settings, etc)
    _cameraController?.stop();
  }

  @override
  void didPopNext() {
    // Returned back to Scanner
    final activeTab = ref.read(activeTabProvider);
    final authState = ref.read(authControllerProvider);
    final shouldRun = !authState.isAdmin || _adminEventConfigured;
    if (activeTab == 0 && shouldRun) {
      _cameraController?.start();
    }
  }

  @override
  void dispose() {
    ref.read(routeObserverProvider).unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) async {
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final rawValue = barcodes.first.rawValue;
    if (rawValue == null || rawValue.isEmpty) return;

    final scannerNotifier = ref.read(scannerControllerProvider.notifier);
    final result = await scannerNotifier.handleQrDetected(rawValue);

    if (result != null && mounted) {
      if (result.status == AttendanceScanStatus.alreadyPresent) {
        setState(() {
          _duplicateCount++;
        });
      } else if (result.status == AttendanceScanStatus.invalidQr) {
        setState(() {
          _invalidCount++;
        });
      }

      // Pause camera and pop up the high-visibility Verification Card
      _cameraController?.stop();
      if (!mounted) return;

      await ParticipantVerificationDialog.show(
        context,
        result: result,
        onAllow: () async {
          // Explicit confirmation: commit attendance to database
          if (result.status == AttendanceScanStatus.readyToConfirm) {
            final confirmedResult = await ref.read(attendanceRepositoryProvider).confirmAttendance(result.registrationId);
            if (confirmedResult.status == AttendanceScanStatus.marked && mounted) {
              setState(() {
                _presentCount++;
              });
            }
          }
        },
        onReject: () {
          // Rejected by volunteer (e.g. badge does not match physical student ID)
          // Do nothing: participant remains un-marked and can scan again if needed
        },
      );

      // Reset controller processing state so the next QR can be scanned immediately
      scannerNotifier.resetLastScan();

      if (mounted && !_isManualSearchMode) {
        _cameraController?.start();
      }
    }
  }

  Future<void> _configureAdminEmergencyEvent(Map<String, dynamic> event) async {
    final eventId = event['event_id'] as String;
    final eventName = event['name'] as String;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: const Text('Emergency Scanner'),
        content: Text('Replace database and start scanning for event: $eventName?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
            child: const Text('CONFIRM', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isConfiguringAdminEvent = true;
    });

    try {
      final db = ref.read(databaseProvider);
      final repo = ref.read(authRepositoryProvider);

      // Clean local database (Deferred logout principle: wipe old event scope)
      await db.clearAllData();

      // Download scoped records for chosen event
      await repo.syncInitialEventDataFromSupabase(eventId);

      // Save custom assigned event ID to session configuration
      await SecureStorageService().saveSession(
        token: 'admin-temp-session-${DateTime.now().millisecondsSinceEpoch}',
        volunteerId: 'ADMIN',
        name: 'Master Administrator',
        assignedEventId: eventId,
        role: 'ADMIN',
      );

      // Insert assigned event locally
      await db.into(db.assignedEventsTable).insertOnConflictUpdate(
            AssignedEventsTableCompanion.insert(
              eventId: eventId,
              name: eventName,
              category: event['category'] ?? 'Competition',
              eventType: Value(event['event_type'] ?? 'COMPETITION'),
              lifecycleState: const Value('SCANNING_OPEN'),
            ),
          );

      if (mounted) {
        setState(() {
          _adminEventConfigured = true;
          _isConfiguringAdminEvent = false;
        });
        _loadInitialStats();
        _requestAndStartCamera();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isConfiguringAdminEvent = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: AppTheme.statusErrorBg, content: Text('Configuration failed: $e')),
        );
      }
    }
  }

  Future<void> _resetAdminScanner() async {
    setState(() {
      _adminEventConfigured = false;
      _cameraController?.stop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isAdmin = authState.isAdmin;

    // Trigger visibility-based start/stop listeners via Riverpod
    ref.listen<int>(activeTabProvider, (previous, next) {
      if (!mounted) return;
      final shouldRun = !isAdmin || _adminEventConfigured;
      if (next == 0 && shouldRun) {
        _cameraController?.start();
      } else {
        _cameraController?.stop();
      }
    });

    if (isAdmin && !_adminEventConfigured) {
      // Admin selection page
      final eventsAsync = ref.watch(liveEventsProvider);

      return Scaffold(
        appBar: AppBar(
          title: const Text('Admin Emergency Scanner'),
        ),
        body: _isConfiguringAdminEvent
            ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.emergency_share_outlined, size: 64, color: AppTheme.primaryColor),
                    const SizedBox(height: 16),
                    const Text(
                      'Emergency Scanning Mode',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Select an event to load its participants database and start scanning attendance.',
                      style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    eventsAsync.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (err, _) => Text('Error loading events: $err', style: const TextStyle(color: AppTheme.statusErrorFg)),
                      data: (events) {
                        return DropdownButtonFormField<Map<String, dynamic>>(
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Choose Target Event'),
                          items: events.map((e) {
                            return DropdownMenuItem<Map<String, dynamic>>(
                              value: e,
                              child: Text(e['name'] ?? '', overflow: TextOverflow.ellipsis),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              _configureAdminEmergencyEvent(val);
                            }
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
      );
    }

    if (_isInitializing) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppTheme.primaryColor),
              SizedBox(height: 16),
              Text('Starting camera...', style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      );
    }

    if (!_hasPermission) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.camera_alt_outlined, size: 54, color: AppTheme.statusErrorFg),
                const SizedBox(height: 16),
                const Text(
                  'Camera Access Required',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _requestAndStartCamera,
                  icon: const Icon(Icons.check),
                  label: const Text('ALLOW CAMERA ACCESS'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final metricsAsync = ref.watch(dashboardMetricsStreamProvider);
    final metrics = metricsAsync.value ?? DashboardMetrics.empty();

    if (_isManualSearchMode) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: const ManualSearchView(),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            setState(() {
              _isManualSearchMode = false;
            });
            _cameraController?.start();
          },
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.black,
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('Open Camera Scanner', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Camera preview
          Positioned.fill(
            child: SizedBox.expand(
              child: MobileScanner(
                key: _scannerKey,
                controller: _cameraController!,
                onDetect: _onDetect,
                errorBuilder: (context, error, child) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.videocam_off_outlined, color: AppTheme.statusErrorFg, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            'Camera error: ${error.errorCode.name}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            error.errorDetails?.message ?? error.toString(),
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          FilledButton.icon(
                            onPressed: _restartCamera,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Restart Camera'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // 2. Focus Reticle
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.8), width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),

          // 3. Compact Info Card & Scan Statistics (At the top of the scanner viewport)
          Positioned(
            top: 48,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderColor.withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          metrics.eventName.isNotEmpty ? metrics.eventName : 'Event Scanning',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isAdmin)
                        IconButton(
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.exit_to_app, color: AppTheme.statusErrorFg, size: 20),
                          onPressed: _resetAdminScanner,
                          tooltip: 'Switch Event',
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildMetricStat('Present', '$_presentCount', AppTheme.statusSuccessFg),
                      _buildMetricStat('Duplicate', '$_duplicateCount', AppTheme.statusAlreadyPresentFg),
                      _buildMetricStat('Invalid', '$_invalidCount', AppTheme.statusErrorFg),
                      _buildMetricStat('Unsynced', '${metrics.pendingSyncCount}', AppTheme.primaryColor),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      _cameraController?.stop();
                      setState(() {
                        _isManualSearchMode = true;
                      });
                    },
                    icon: const Icon(Icons.person_search, size: 16, color: Colors.white),
                    label: const Text(
                      'STUDENT HAS NO PHONE? SEARCH BY NAME',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.15),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: Colors.white24),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.white54, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
