import 'package:material_ui/material_ui.dart';

import 'package:image_picker/image_picker.dart';

import 'api_service.dart';
import 'farmer_dashboard.dart';
import 'kyc_verification_status.dart';
import 'project_discovery_feed.dart';

class FarmerKycScreen extends StatefulWidget {
  const FarmerKycScreen({super.key});

  @override
  State<FarmerKycScreen> createState() => _FarmerKycScreenState();
}

class _FarmerKycScreenState extends State<FarmerKycScreen> {
  XFile? _front;
  XFile? _back;
  XFile? _selfie;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _skipIfAlreadySubmitted();
  }

  // Returning users shouldn't upload their ID again
  Future<void> _skipIfAlreadySubmitted() async {
    if (Api.token == null) return;
    try {
      final data = await Api.get('/kyc/status');
      final status = data['status'];
      if (!mounted) return;
      Widget? next;
      if (status == 'pending' || status == 'flagged') {
        next = const KycVerificationStatusScreen();
      } else if (status == 'approved') {
        next = Api.user?['role'] == 'farmer'
            ? const FarmerDashboardScreen(kycPending: false)
            : const ProjectDiscoveryFeedScreen();
      }
      if (next == null) return;
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute<void>(builder: (_) => next!));
    } on ApiException catch (e) {
      _message(e.message);
    }
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pick(ImageSource source, void Function(XFile) save) async {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.front,
    );
    if (file != null && mounted) setState(() => save(file));
  }

  Future<void> _submit() async {
    final front = _front, back = _back, selfie = _selfie;
    if (front == null || back == null || selfie == null) {
      _message('Add the ID front, ID back and your selfie');
      return;
    }
    setState(() => _sending = true);
    try {
      await Api.upload(
        '/kyc',
        fields: {'documentType': 'national_id'},
        files: {
          'front': (await front.readAsBytes(), front.name),
          'back': (await back.readAsBytes(), back.name),
          'selfie': (await selfie.readAsBytes(), selfie.name),
        },
      );
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const KycVerificationStatusScreen(),
        ),
      );
    } on ApiException catch (e) {
      _message(e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE1E6E3)),
                    ),
                    child: IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(
                        Icons.arrow_back,
                        size: 19,
                        color: Color(0xFF17202D),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEEE4),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Mandatory KYC',
                      style: TextStyle(
                        color: Color(0xFF8B430A),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Verify your identity',
                style: TextStyle(
                  color: Color(0xFF17202D),
                  fontSize: 25,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.45,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Identity verification is mandatory for all Fambase\n'
                'accounts before enabling notifications or investing.',
                style: TextStyle(
                  color: Color(0xFF5F6570),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 19),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _DocumentCard(
                        active: _front != null,
                        step: 'Step 1 of 3',
                        title: 'Government ID\n(Front)',
                        icon: Icons.badge_outlined,
                        iconColor: const Color(0xFF0D715C),
                        status: _front != null ? 'Selected' : 'Required',
                        fileName: _front?.name,
                        onTap: () =>
                            _pick(ImageSource.gallery, (f) => _front = f),
                      ),
                      const SizedBox(height: 14),
                      _DocumentCard(
                        active: _back != null,
                        step: 'Step 2 of 3',
                        title: 'Government ID (Back)',
                        icon: Icons.credit_card_outlined,
                        iconColor: const Color(0xFF26332F),
                        status: _back != null ? 'Selected' : 'Required',
                        fileName: _back?.name,
                        onTap: () =>
                            _pick(ImageSource.gallery, (f) => _back = f),
                      ),
                      const SizedBox(height: 14),
                      _SelfieCard(
                        captured: _selfie != null,
                        onCapture: () =>
                            _pick(ImageSource.camera, (f) => _selfie = f),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: const ValueKey('farmer-kyc-submit'),
                  onPressed: _sending ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF075E4D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: const Text(
                    'Submit for Review',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 11),
              const Center(
                child: Text(
                  'Documents are encrypted and reviewed within 24 hours.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                ),
              ),
              const SizedBox(height: 21),
            ],
          ),
        ),
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    required this.active,
    required this.step,
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.status,
    this.fileName,
    required this.onTap,
  });

  final bool active;
  final String step;
  final String title;
  final IconData icon;
  final Color iconColor;
  final String status;
  final String? fileName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: active ? const Color(0xFF0D715C) : const Color(0xFFE1E6E3),
          width: active ? 1.6 : 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFFEAF4E9)
                      : const Color(0xFFF1F3F2),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: iconColor, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step,
                      style: TextStyle(
                        color: active
                            ? const Color(0xFF0D715C)
                            : const Color(0xFF68716D),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF17202D),
                        fontSize: 16,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusPill(status: status, uploaded: active),
            ],
          ),
          const SizedBox(height: 12),
          if (fileName != null)
            GestureDetector(
              onTap: onTap,
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F2),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.description_outlined,
                      size: 17,
                      color: Color(0xFF0D715C),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        fileName!,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF17202D),
                          fontSize: 13,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Replace',
                      style: TextStyle(
                        color: Color(0xFF0D715C),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            GestureDetector(
              onTap: onTap,
              child: Container(
                width: double.infinity,
                height: 108,
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFCFA),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFBFCFC4),
                    style: BorderStyle.solid,
                  ),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cloud_upload_outlined,
                      size: 22,
                      color: Color(0xFF0D715C),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Tap to upload',
                      style: TextStyle(
                        color: Color(0xFF17202D),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'JPG or PNG, clear edges visible',
                      style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SelfieCard extends StatelessWidget {
  const _SelfieCard({required this.captured, required this.onCapture});

  final bool captured;
  final VoidCallback onCapture;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEE4),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.face_outlined,
                  color: Color(0xFF984508),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Step 3 of 3',
                      style: TextStyle(
                        color: Color(0xFF68716D),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Live Selfie Capture',
                      style: TextStyle(
                        color: Color(0xFF17202D),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F7F2),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              children: [
                Icon(
                  captured
                      ? Icons.check_circle_outline
                      : Icons.videocam_outlined,
                  size: 17,
                  color: const Color(0xFF0D715C),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    captured ? 'Selfie captured' : 'No selfie yet',
                    style: const TextStyle(
                      color: Color(0xFF0D715C),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(Icons.circle, size: 9, color: Color(0xFF0D715C)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: onCapture,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF17202D),
                side: const BorderSide(color: Color(0xFFE1E6E3)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.camera_alt_outlined,
                    size: 17,
                    color: Color(0xFF0D715C),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    captured ? 'Retake Live Selfie' : 'Take Live Selfie',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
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
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status, required this.uploaded});

  final String status;
  final bool uploaded;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: uploaded ? const Color(0xFFEAF4E9) : const Color(0xFFF1F3F2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (uploaded) ...[
            const Icon(
              Icons.check_circle_outline,
              size: 13,
              color: Color(0xFF0D715C),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            status,
            style: TextStyle(
              color: uploaded
                  ? const Color(0xFF0D715C)
                  : const Color(0xFF68716D),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
