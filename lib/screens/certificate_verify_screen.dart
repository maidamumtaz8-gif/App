import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../providers/app_state.dart';
import '../models/certificate_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../utils/file_upload.dart';
import 'verification_result_screen.dart';

class CertificateVerifyScreen extends StatefulWidget {
  const CertificateVerifyScreen({super.key});

  @override
  State<CertificateVerifyScreen> createState() =>
      _CertificateVerifyScreenState();
}

class _CertificateVerifyScreenState extends State<CertificateVerifyScreen> {
  bool _uploadTab = true;
  final _certificateId = TextEditingController();
  String _fileName = '';
  dynamic _fileBytes; // Uint8List once picked
  bool _uploading = false;
  bool _verifying = false;
  MobileScannerController? _scannerController;
  bool _scanHandled = false;

  @override
  void dispose() {
    _certificateId.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  void _switchTab(bool upload) {
    setState(() => _uploadTab = upload);
    if (!upload) {
      _scanHandled = false;
      _scannerController ??= MobileScannerController();
    } else {
      _scannerController?.dispose();
      _scannerController = null;
    }
  }

  Future<void> _pickFile() async {
    setState(() => _uploading = true);
    try {
      final picked = await pickFile(extensions: const ['pdf']);
      if (picked == null) {
        setState(() => _uploading = false);
        return;
      }
      if (!mounted) return;
      setState(() {
        _fileName = picked.name;
        _fileBytes = picked.bytes;
        _uploading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _uploading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    }
  }

  Future<void> _verify({String? scannedId}) async {
    final id = (scannedId ?? _certificateId.text).trim();
    if (id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a certificate ID.')));
      return;
    }
    setState(() => _verifying = true);
    try {
      final cert = await Get.find<AppState>().verifyCertificate(
        certificateId: id,
        fileName: _fileName.isEmpty ? null : _fileName,
        fileBytes: _fileBytes,
      );
      if (!mounted) return;
      setState(() {
        _verifying = false;
        _fileName = '';
        _fileBytes = null;
        _certificateId.clear();
      });
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => VerificationResultScreen(certificate: cert)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _verifying = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Verification failed: $e')));
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_scanHandled || _verifying) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    final raw = barcodes.first.rawValue;
    if (raw == null || raw.trim().isEmpty) return;
    _scanHandled = true;
    _verify(scannedId: raw.trim());
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppState>(
      builder: (appState) => _buildBody(context, appState),
    );
  }

  Widget _buildBody(BuildContext context, AppState appState) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Verify Certificate'),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enter a certificate ID, or scan its QR code',
                style: TextStyle(color: AppColors.textGrey)),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Expanded(child: _tabButton('Enter ID / Upload', true)),
                  Expanded(child: _tabButton('Scan QR', false)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (_uploadTab) ...[
                      AppTextField(
                        label: 'Certificate ID',
                        hint: 'e.g. NR-2024-1001',
                        controller: _certificateId,
                        prefixIcon: const Icon(Icons.tag_rounded),
                      ),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Attach Certificate PDF (Optional)',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark)),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: _uploading ? null : _pickFile,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: AppColors.border, style: BorderStyle.solid),
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.jobsBg,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: _uploading
                                    ? const SizedBox(
                                        width: 30,
                                        height: 30,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2.4),
                                      )
                                    : const Icon(Icons.description_outlined,
                                        color: AppColors.jobsFg, size: 30),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                _uploading
                                    ? 'Uploading...'
                                    : _fileName.isEmpty
                                        ? 'Upload Certificate (PDF)'
                                        : _fileName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              const Text('Tap to upload or choose file',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textGrey)),
                            ],
                          ),
                        ),
                      ),
                    ] else
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          width: double.infinity,
                          height: 300,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                            MobileScanner(
  controller: _scannerController,
  onDetect: _onDetect,
  errorBuilder: (context, error, child) => Container(
    color: Colors.black87,
    padding: const EdgeInsets.all(20),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.no_photography_outlined,
            color: Colors.white,
            size: 36,
          ),
          const SizedBox(height: 12),
          Text(
            _cameraErrorMessage(error),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ],
      ),
    ),
  ),
),
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: Colors.white, width: 2),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                margin: const EdgeInsets.all(40),
                              ),
                              Positioned(
                                bottom: 12,
                                left: 0,
                                right: 0,
                                child: Text(
                                  'Point your camera at the QR code',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      shadows: [
                                        Shadow(
                                            color: Colors.black.withOpacity(0.6),
                                            blurRadius: 4),
                                      ]),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 22),
                    if (_uploadTab)
                      PrimaryButton(
                        label: 'Verify Certificate',
                        onPressed: () => _verify(),
                        loading: _verifying,
                      ),
                    const SizedBox(height: 28),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Recent Verifications',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                    const SizedBox(height: 12),
                    appState.certificates.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: EmptyState(
                              icon: Icons.description_outlined,
                              title: 'No verifications yet',
                              message:
                                  'Certificates you verify will appear in this list.',
                            ),
                          )
                        : Column(
                            children: appState.certificates
                                .map((c) => _certificateTile(context, c))
                                .toList(),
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

  Widget _tabButton(String label, bool isUpload) {
    final selected = _uploadTab == isUpload;
    return InkWell(
      onTap: () => _switchTab(isUpload),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: selected ? Colors.white : AppColors.textGrey,
                fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _certificateTile(BuildContext context, CertificateModel c) {
    final valid = c.status == CertificateStatus.valid;
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => VerificationResultScreen(certificate: c)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.insert_drive_file_outlined,
                color: AppColors.textGrey),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.certificateId.isEmpty ? c.fileName : c.certificateId,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(
                    '${c.verifiedAt.day} ${_month(c.verifiedAt.month)} ${c.verifiedAt.year} • ${_time(c.verifiedAt)}',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
            Icon(
              valid ? Icons.check_circle_rounded : Icons.cancel_rounded,
              color: valid ? AppColors.valid : AppColors.invalid,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  /// Turns a low-level [MobileScannerException] into copy a non-technical
  /// user can act on. `permissionDenied` is by far the most common case —
  /// it means the OS-level camera permission was refused or was never
  /// declared for the app (see README.md "Certificate QR scanning —
  /// camera permission" for the native manifest/plist entries this needs).
  String _cameraErrorMessage(MobileScannerException error) {
    switch (error.errorCode) {
      case MobileScannerErrorCode.permissionDenied:
        return 'Camera permission was denied. Enable camera access for '
            'this app in your device Settings, then reopen this screen.';
      case MobileScannerErrorCode.unsupported:
        return 'QR scanning isn\'t supported on this device. '
            'Use "Enter ID / Upload" instead.';
      default:
        return 'Could not start the camera. Please try again, or use '
            '"Enter ID / Upload" instead.';
    }
  }

  String _month(int m) {
    const names = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return names[m - 1];
  }

  String _time(DateTime t) {
    final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}
