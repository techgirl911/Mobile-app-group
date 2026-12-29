import 'package:material_ui/material_ui.dart';

import 'investment_selection.dart';
import 'kyc_verification_status.dart';

class ProjectDetailKycPendingScreen extends StatelessWidget {
  const ProjectDetailKycPendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _CircleButton(
                    icon: Icons.arrow_back,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Expanded(child: Center(child: _PendingPill())),
                  _CircleButton(
                    icon: Icons.share_outlined,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Project sharing is not available yet.',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const _KycWarning(),
              const SizedBox(height: 20),
              const _ProjectPhoto(),
              const SizedBox(height: 20),
              const _FarmerSummary(),
              const SizedBox(height: 20),
              const _FundingSummary(),
              const SizedBox(height: 12),
              const _InvestmentAction(),
              const SizedBox(height: 20),
              const Row(
                children: [
                  Expanded(
                    child: _ProjectMetric(
                      label: 'Cycle Duration',
                      value: '6 Months',
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _ProjectMetric(
                      label: 'Estimated ROI',
                      value: '18.5% / cycle',
                      emphasized: true,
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

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onPressed});

  final IconData icon;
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
        icon: Icon(icon, size: 19, color: const Color(0xFF17202D)),
      ),
    );
  }
}

class _PendingPill extends StatelessWidget {
  const _PendingPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEE4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'KYC Pending',
        style: TextStyle(
          color: Color(0xFF8B430A),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _KycWarning extends StatelessWidget {
  const _KycWarning();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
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
                  'KYC verification required to invest',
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
              'You can browse farm details now, but investing is\n'
              'locked until your mandatory identity verification\n'
              'is approved.',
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

class _ProjectPhoto extends StatelessWidget {
  const _ProjectPhoto();

  static const _source =
      'lib/assets/project detail view kyc pending warning screen.png';
  static const _sourceWidth = 390.0;
  static const _sourceHeight = 1105.0;
  static const _sourceLeft = 20.0;
  static const _sourceTop = 259.0;
  static const _sourcePhotoWidth = 350.0;
  static const _sourcePhotoHeight = 209.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = constraints.maxWidth / _sourcePhotoWidth;
        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: double.infinity,
            height: _sourcePhotoHeight * scale,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  left: -_sourceLeft * scale,
                  top: -_sourceTop * scale,
                  width: _sourceWidth * scale,
                  height: _sourceHeight * scale,
                  child: Image.asset(
                    _source,
                    fit: BoxFit.fill,
                    errorBuilder: (context, error, stackTrace) =>
                        const ColoredBox(
                          color: Color(0xFF4B7543),
                          child: Center(
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              color: Colors.white,
                            ),
                          ),
                        ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FarmerSummary extends StatelessWidget {
  const _FarmerSummary();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 17, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFDCE3E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mbalmayo\nCocoa Expansion',
            style: TextStyle(
              color: Color(0xFF17202D),
              fontSize: 23,
              height: 1.25,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFDCE3E8)),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4E9),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFB9D2BE)),
                ),
                child: const Icon(
                  Icons.person_outline,
                  size: 22,
                  color: Color(0xFF0D5E3C),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Samuel Tabi',
                      style: TextStyle(
                        color: Color(0xFF17202D),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '4 completed cycles •\n98% on-time',
                      style: TextStyle(
                        color: Color(0xFF5F6570),
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4E9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 13,
                      color: Color(0xFF0D5E3C),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'KYC Verified',
                      style: TextStyle(
                        color: Color(0xFF0D5E3C),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FundingSummary extends StatelessWidget {
  const _FundingSummary();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFDCE3E8)),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  '\$8,450 raised of \$10,000',
                  style: TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 13,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              Text(
                '85%',
                style: TextStyle(
                  color: Color(0xFF8B430A),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: const LinearProgressIndicator(
              value: 0.845,
              minHeight: 10,
              backgroundColor: Color(0xFFEFF1EF),
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE87900)),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F7F2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 16,
                  color: Color(0xFF0D5E3C),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Funds Locked in Escrow until 100% funded',
                    style: TextStyle(
                      color: Color(0xFF0D5E3C),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InvestmentAction extends StatelessWidget {
  const _InvestmentAction();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 2),
      decoration: const BoxDecoration(
        color: Color(0xFFFDFDFB),
        border: Border(
          top: BorderSide(color: Color(0xFFDCE3E8)),
          bottom: BorderSide(color: Color(0xFFDCE3E8)),
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Min. share',
                  style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                ),
                Text(
                  '\$50',
                  style: TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 20,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                key: const ValueKey('project-detail-invest'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const InvestmentSelectionScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF075E4D),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFEFF1F2),
                  disabledForegroundColor: const Color(0xFF5F6570),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Invest Now',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectMetric extends StatelessWidget {
  const _ProjectMetric({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.fromLTRB(14, 8, 12, 8),
      decoration: BoxDecoration(
        color: emphasized ? const Color(0xFFFFF0E5) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: emphasized ? const Color(0xFFE87900) : const Color(0xFFDCE3E8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              color: emphasized
                  ? const Color(0xFF8B430A)
                  : const Color(0xFF5F6570),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: emphasized
                  ? const Color(0xFF8B430A)
                  : const Color(0xFF17202D),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
