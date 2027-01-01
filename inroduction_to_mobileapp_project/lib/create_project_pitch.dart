import 'package:material_ui/material_ui.dart';

import 'api_service.dart';
import 'kyc_verification_status.dart';
import 'project_discovery_feed.dart';

class CreateProjectPitchScreen extends StatefulWidget {
  const CreateProjectPitchScreen({super.key, this.kycPending = false});

  final bool kycPending;

  @override
  State<CreateProjectPitchScreen> createState() =>
      _CreateProjectPitchScreenState();
}

class _CreateProjectPitchScreenState extends State<CreateProjectPitchScreen> {
  static const _categories = [
    'Cocoa',
    'Maize',
    'Poultry',
    'Plantain',
    'Cassava',
  ];

  String _selectedCategory = 'Cocoa';
  bool _isSubmitting = false;
  String? _submittingAction;

  late final TextEditingController _locationController;
  late final TextEditingController _capitalController;
  late final TextEditingController _cycleController;
  late final TextEditingController _yieldController;

  @override
  void initState() {
    super.initState();
    _locationController = TextEditingController(
      text: 'Mbalmayo, Centre Region',
    );
    _capitalController = TextEditingController(text: '10000');
    _cycleController = TextEditingController(text: '6');
    _yieldController = TextEditingController(
      text: '12.5 metric tons (dried beans)',
    );
  }

  @override
  void dispose() {
    _locationController.dispose();
    _capitalController.dispose();
    _cycleController.dispose();
    _yieldController.dispose();
    super.dispose();
  }

  Future<void> _submitProject({required bool isDraft}) async {
    if (_isSubmitting) return;

    final location = _locationController.text.trim();
    final cleanCapital = _capitalController.text
        .replaceAll(',', '')
        .replaceAll('\$', '')
        .trim();
    final fundingGoal = double.tryParse(cleanCapital);
    final cycleMonths = int.tryParse(_cycleController.text.trim());
    final estimatedYield = _yieldController.text.trim();

    if (location.isEmpty) {
      _showSnackBar('Please enter a farm location.');
      return;
    }
    if (fundingGoal == null || fundingGoal <= 0) {
      _showSnackBar('Please enter a valid required capital amount.');
      return;
    }
    if (cycleMonths == null || cycleMonths <= 0) {
      _showSnackBar('Please enter a valid cycle duration in months.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _submittingAction = isDraft ? 'draft' : 'publish';
    });

    try {
      final title = '$_selectedCategory Project - $location';
      final payload = <String, dynamic>{
        'title': title,
        'category': _selectedCategory,
        'location': location,
        'funding_goal': fundingGoal,
        'cycle_months': cycleMonths,
        'estimated_yield': estimatedYield.isNotEmpty ? estimatedYield : 'TBD',
        'status': isDraft ? 'draft' : 'pending_review',
      };

      await Api.post('/projects', payload);

      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submittingAction = null;
      });

      _showSnackBar(
        isDraft
            ? 'Draft saved to server.'
            : 'Project pitch published successfully.',
      );

      if (isDraft) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => const ProjectDiscoveryFeedScreen(),
          ),
        );
      } else {
        Navigator.of(context).maybePop();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submittingAction = null;
      });
      _showSnackBar(e.toString());
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.kycPending
        ? _categories.take(4).toList()
        : _categories;

    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _BackButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'New Project Pitch',
                        style: TextStyle(
                          color: Color(0xFF17202D),
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: widget.kycPending
                          ? const Color(0xFFFFEEE4)
                          : const Color(0xFFEAF4E9),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      widget.kycPending ? 'KYC Pending' : 'Draft',
                      style: TextStyle(
                        color: widget.kycPending
                            ? const Color(0xFF8B430A)
                            : const Color(0xFF0D5E3C),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              if (widget.kycPending) ...[
                const SizedBox(height: 20),
                const _KycPendingWarning(),
              ],
              const SizedBox(height: 20),
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Crop or livestock category',
                      style: TextStyle(
                        color: Color(0xFF17202D),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 11),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((category) {
                        final selected = category == _selectedCategory;
                        return GestureDetector(
                          onTap: _isSubmitting
                              ? null
                              : () => setState(
                                  () => _selectedCategory = category,
                                ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFF0D5E3C)
                                  : const Color(0xFFF0F2F2),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: selected
                                    ? const Color(0xFF0D5E3C)
                                    : const Color(0xFFE1E6E3),
                              ),
                            ),
                            child: Text(
                              category,
                              style: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : const Color(0xFF17202D),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _FieldLabel('Farm location'),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 44,
                      child: TextFormField(
                        controller: _locationController,
                        enabled: !_isSubmitting,
                        style: const TextStyle(
                          color: Color(0xFF17202D),
                          fontSize: 14,
                        ),
                        decoration: _decoration(
                          prefixIcon: const Icon(
                            Icons.location_on_outlined,
                            size: 19,
                            color: Color(0xFF5F6570),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        Expanded(child: _FieldLabel('Required capital')),
                        SizedBox(width: 12),
                        Expanded(child: _FieldLabel('Cycle (months)')),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: TextFormField(
                              controller: _capitalController,
                              enabled: !_isSubmitting,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(
                                color: Color(0xFF17202D),
                                fontSize: 14,
                                fontFamily: 'monospace',
                              ),
                              decoration: _decoration(
                                prefixIcon: const Icon(
                                  Icons.attach_money,
                                  size: 17,
                                  color: Color(0xFF5F6570),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: TextFormField(
                              controller: _cycleController,
                              enabled: !_isSubmitting,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(
                                color: Color(0xFF17202D),
                                fontSize: 14,
                              ),
                              decoration: _decoration(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const _FieldLabel('Estimated yield'),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 44,
                      child: TextFormField(
                        controller: _yieldController,
                        enabled: !_isSubmitting,
                        style: const TextStyle(
                          color: Color(0xFF17202D),
                          fontSize: 14,
                        ),
                        decoration: _decoration(),
                      ),
                    ),
                  ],
                ),
              ),
              if (!widget.kycPending) ...[
                const SizedBox(height: 16),
                const _RoiCard(),
              ],
              const SizedBox(height: 16),
              const _MediaCard(),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        key: const ValueKey('create-pitch-save-draft'),
                        onPressed: _isSubmitting
                            ? null
                            : () => _submitProject(isDraft: true),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF17202D),
                          side: const BorderSide(color: Color(0xFFDCE3E8)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        child: _submittingAction == 'draft'
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF17202D),
                                ),
                              )
                            : const Text(
                                'Save Draft',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        key: const ValueKey('create-pitch-publish'),
                        onPressed: (widget.kycPending || _isSubmitting)
                            ? null
                            : () => _submitProject(isDraft: false),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF075E4D),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: const Color(0xFFF0F2F2),
                          disabledForegroundColor: const Color(0xFF5F6570),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        child: _submittingAction == 'publish'
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (widget.kycPending) ...[
                                    const Icon(Icons.lock_outline, size: 16),
                                    const SizedBox(width: 7),
                                  ],
                                  const Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        'Publish',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KycPendingWarning extends StatelessWidget {
  const _KycPendingWarning();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0EF),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFFFAAA1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 21,
                color: Color(0xFFB42318),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'KYC not yet validated',
                  style: TextStyle(
                    color: Color(0xFFB42318),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          const Padding(
            padding: EdgeInsets.only(left: 31),
            child: Text(
              'You can draft your project details now, but\n'
              'publishing is blocked until your mandatory KYC\n'
              'verification is approved.',
              style: TextStyle(
                color: Color(0xFFB42318),
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 9),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const KycVerificationStatusScreen(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFB42318),
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFFFFAAA1)),
                minimumSize: const Size(158, 36),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.verified_user_outlined, size: 15),
              label: const Text(
                'Check KYC Status',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.arrow_back, size: 19, color: Color(0xFF17202D)),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: child,
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF17202D),
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

InputDecoration _decoration({Widget? prefixIcon}) {
  return InputDecoration(
    prefixIcon: prefixIcon,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFDCE3E8)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF0D715C), width: 1.2),
    ),
  );
}

class _RoiCard extends StatelessWidget {
  const _RoiCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0E5),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE87900)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFE87900),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.payments_outlined,
              color: Color(0xFF17202D),
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Projected Investor ROI',
                  style: TextStyle(
                    color: Color(0xFF7A3C0B),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Based on 6-month cycle',
                  style: TextStyle(color: Color(0xFF8B430A), fontSize: 12),
                ),
              ],
            ),
          ),
          const Text(
            '18.5%',
            style: TextStyle(
              color: Color(0xFF7A3C0B),
              fontSize: 25,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaCard extends StatelessWidget {
  const _MediaCard();

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Farm photos & short video',
                  style: TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '2 of 4 added',
                style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: _FarmMediaThumbnail(scene: _FarmScene.grove),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: _FarmMediaThumbnail(
                  scene: _FarmScene.field,
                  video: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Photo and video upload is not connected yet.',
                        ),
                      ),
                    );
                  },
                  child: Container(
                    height: 98,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAF8),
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
                          Icons.add_a_photo_outlined,
                          size: 21,
                          color: Color(0xFF5F6B62),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Add',
                          style: TextStyle(
                            color: Color(0xFF5F6B62),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _FarmScene { grove, field }

class _FarmMediaThumbnail extends StatelessWidget {
  const _FarmMediaThumbnail({required this.scene, this.video = false});

  final _FarmScene scene;
  final bool video;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 98,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _FarmScenePainter(scene)),
            if (video)
              const Center(
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.play_arrow,
                    color: Color(0xFF17202D),
                    size: 22,
                  ),
                ),
              ),
            Positioned(
              left: 5,
              bottom: 5,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDFDFB),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  video ? '0:18' : 'Photo',
                  style: const TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 10,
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
}

class _FarmScenePainter extends CustomPainter {
  const _FarmScenePainter(this.scene);

  final _FarmScene scene;

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()..color = const Color(0xFFB9D4A3);
    final farLand = Paint()..color = const Color(0xFF71965A);
    final nearLand = Paint()..color = const Color(0xFF315F38);
    final leafPaint = Paint()..color = const Color(0xFF467A3C);
    final trunkPaint = Paint()..color = const Color(0xFF59452B);
    canvas.drawRect(Offset.zero & size, sky);
    canvas.drawCircle(
      Offset(size.width * 0.77, size.height * 0.18),
      size.width * 0.09,
      Paint()..color = const Color(0xFFE5D68E),
    );
    final distantHills = Path()
      ..moveTo(0, size.height * 0.48)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.25,
        size.width * 0.53,
        size.height * 0.49,
      )
      ..quadraticBezierTo(
        size.width * 0.75,
        size.height * 0.31,
        size.width,
        size.height * 0.45,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(distantHills, farLand);

    if (scene == _FarmScene.grove) {
      for (var i = 0; i < 7; i++) {
        final x = size.width * (i / 6);
        canvas.drawRect(
          Rect.fromLTWH(x, size.height * 0.32, size.width * 0.055, size.height),
          trunkPaint,
        );
        canvas.drawCircle(
          Offset(x + size.width * 0.02, size.height * 0.38),
          size.width * 0.18,
          Paint()
            ..color = i.isEven
                ? const Color(0xFF245A31)
                : const Color(0xFF3A7139),
        );
      }
      canvas.drawRect(
        Rect.fromLTWH(0, size.height * 0.69, size.width, size.height * 0.31),
        nearLand,
      );
      for (var i = 0; i < 9; i++) {
        final x = size.width * (0.04 + i * 0.12);
        final y = size.height * (0.72 + (i % 3) * 0.07);
        canvas.drawLine(
          Offset(x, y + size.height * 0.22),
          Offset(x + size.width * 0.02, y),
          Paint()
            ..color = const Color(0xFF96B759)
            ..strokeWidth = 2,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x + size.width * 0.04, y + size.height * 0.05),
            width: size.width * 0.09,
            height: size.height * 0.05,
          ),
          leafPaint,
        );
      }
    } else {
      canvas.drawRect(
        Rect.fromLTWH(0, size.height * 0.53, size.width, size.height * 0.47),
        nearLand,
      );
      final rowsPaint = Paint()
        ..color = const Color(0xFF9A803E)
        ..strokeWidth = 2;
      for (var i = -2; i <= 5; i++) {
        canvas.drawLine(
          Offset(size.width * 0.48, size.height * 0.52),
          Offset(size.width * (i / 4), size.height),
          rowsPaint,
        );
      }
      for (var i = 0; i < 8; i++) {
        final x = size.width * (0.08 + (i % 4) * 0.25);
        final y = size.height * (0.55 + (i ~/ 4) * 0.16);
        canvas.drawLine(
          Offset(x, y + size.height * 0.16),
          Offset(x, y),
          Paint()
            ..color = const Color(0xFFB5C66A)
            ..strokeWidth = 2,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x - size.width * 0.03, y + size.height * 0.03),
            width: size.width * 0.08,
            height: size.height * 0.04,
          ),
          leafPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FarmScenePainter oldDelegate) =>
      oldDelegate.scene != scene;
}
