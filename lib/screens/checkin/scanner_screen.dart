import 'package:business_app/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:business_app/services/checkin_service.dart';
import '../point_allocation_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({Key? key}) : super(key: key);

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with WidgetsBindingObserver {
  bool _isScanning = false;
  bool _hasError = false;
  String _errorMessage = '';
  bool _isProcessing = false;
  bool _isScannerInitialized = false;
  MobileScannerController? _scannerController;
  final TextEditingController _uidController = TextEditingController();
  bool _isManualEntry = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissionAndInitialize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scannerController?.dispose();
    _uidController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isScanning) {
      _scannerController?.start();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _scannerController?.stop();
    }
  }

  Future<void> _checkPermissionAndInitialize() async {
    final status = await Permission.camera.status;
    if (status.isGranted) {
      if (mounted) {
        setState(() {
          _isScanning = true;
          _hasError = false;
        });
      }
      await _initializeScanner();
    } else {
      await _requestCameraPermission();
    }
  }

  Future<void> _initializeScanner() async {
    if (!mounted) return;

    // ✅ Create controller only once — never recreate mid-session
    if (_scannerController == null) {
      _scannerController = MobileScannerController(
        detectionSpeed: DetectionSpeed.normal,
        facing: CameraFacing.back,
        torchEnabled: false,
      );
      setState(() {
        _hasError = false;
        _errorMessage = '';
        _isScannerInitialized = false;
      });
    }

    // ✅ Use postFrameCallback so MobileScanner widget is in tree before start()
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      try {
        await _scannerController?.start();
        if (mounted) {
          setState(() => _isScannerInitialized = true);
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isScannerInitialized = false;
            _hasError = true;
            _errorMessage = 'Error initializing camera: $e';
          });
        }
      }
    });
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      if (mounted) {
        setState(() {
          _isScanning = true;
          _hasError = false;
        });
      }
      await _initializeScanner();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                const Text('Camera permission is required to scan QR codes'),
            action: SnackBarAction(
              label: 'Settings',
              onPressed: () => openAppSettings(),
            ),
          ),
        );
      }
    }
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) {
      debugPrint('Already processing a QR code, ignoring new scan');
      return;
    }

    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null || barcode!.rawValue!.isEmpty) return;

    setState(() {
      _isProcessing = true;
      _isScanning = false;
    });

    // ✅ Stop without disposing — controller stays alive
    await _scannerController?.stop();

    try {
      debugPrint('Raw QR value: ${barcode.rawValue}');

      final response = await CheckinService.checkInCustomer(
        qrData: barcode.rawValue!,
      );

      if (!mounted) return;

      debugPrint('Check-in successful');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Customer checked in successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      final customerData = response['data'] ?? response;
      final customerId = customerData['customer_id']?.toString() ?? '0';
      final customerName = customerData['customer_name'] ?? 'Customer';

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PointAllocationScreen(
            customerId: customerId,
            customerName: customerName,
          ),
        ),
      );

      if (mounted) {
        debugPrint('Returned from point allocation, resetting scanner');
        setState(() {
          _isScanning = true;
          _isProcessing = false;
        });
        // ✅ Just restart — no recreate
        await _scannerController?.start();
      }
    } catch (e) {
      debugPrint('Check-in error occurred: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Check-in failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isScanning = true;
          _isProcessing = false;
        });
        // ✅ Restart on error too
        await _scannerController?.start();
      }
    }
  }

  Widget _buildScannerView() {
    if (_hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              const Text(
                'An error occurred while initializing the camera.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isProcessing
                      ? null
                      : () {
                          // ✅ On retry, fully reset then re-init
                          _scannerController?.dispose();
                          _scannerController = null;
                          setState(() {
                            _hasError = false;
                            _isScannerInitialized = false;
                          });
                          _initializeScanner();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F6D88),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Retry',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ✅ Show spinner only while controller hasn't been created yet
    if (_scannerController == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // ✅ MobileScanner always renders once controller exists
    // It handles its own internal loading state
    return MobileScanner(
      controller: _scannerController!,
      onDetect: _onDetect,
      overlayBuilder: (context, constraints) {
        return Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                width: 250,
                height: 250,
              ),
              Positioned(
                bottom: 32,
                left: 0,
                right: 0,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Align QR code within the frame',
                    style: TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              Positioned(
                top: 32,
                right: 32,
                child: IconButton(
                  icon: const Icon(
                    LucideIcons.flashlight,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    if (_isScannerInitialized) {
                      _scannerController?.toggleTorch();
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleUidCheckIn() async {
    if (_uidController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a customer UID'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      debugPrint('Attempting check-in with UID: ${_uidController.text}');
      final success = await CheckinService.checkInWithUID(
        customerUid: _uidController.text,
      );

      if (!mounted) return;

      if (success) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PointAllocationScreen(
              customerId: _uidController.text,
              customerName: "Customer",
            ),
          ),
        );
        if (mounted) {
          setState(() {
            _isProcessing = false;
            _uidController.clear();
          });
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Check-in failed. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isProcessing = false);
      }
    } catch (e) {
      debugPrint('UID check-in error occurred: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Check-in failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF005B71),
        elevation: 0,
        title: Text(
          _isManualEntry ? 'Manual Check-in' : 'QR Scanner',
          style: const TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        leading:CustomBackButton(size: 35,),
        actions: [
          // ✅ Keyboard icon: visible in scanner mode → switches TO manual
          if (!_isManualEntry)
            IconButton(
              icon: const Icon(LucideIcons.keyboard, color: Colors.white),
              onPressed: () {
                _scannerController?.stop();
                setState(() {
                  _isManualEntry = true;
                  _isProcessing = false;
                });
              },
            ),
          // ✅ QR icon: visible in manual mode → switches TO scanner
          if (_isManualEntry)
            IconButton(
              icon: const Icon(LucideIcons.qrCode, color: Colors.white),
              onPressed: () {
                setState(() {
                  _isManualEntry = false;
                  _isProcessing = false;
                });
                // ✅ Outside setState — async call
                _checkPermissionAndInitialize();
              },
            ),
        ],
      ),
      body: _isManualEntry ? _buildManualEntryView() : _buildScannerView(),
    );
  }

  Widget _buildManualEntryView() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            LucideIcons.userCheck,
            size: 64,
            color: Color(0xFF2F6D88),
          ),
          const SizedBox(height: 24),
          const Text(
            'Enter Customer UID',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2F6D88),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Enter the customer\'s UID to check them in',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _uidController,
            decoration: InputDecoration(
              hintText: 'Enter Customer UID',
              prefixIcon: const Icon(LucideIcons.user),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF2F6D88),
                  width: 2,
                ),
              ),
            ),
            textCapitalization: TextCapitalization.characters,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isProcessing ? null : _handleUidCheckIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2F6D88),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isProcessing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Check In',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
