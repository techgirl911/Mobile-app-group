import 'package:material_ui/material_ui.dart';

import 'farmer_kyc.dart';

class KycVerificationRejectedScreen extends StatelessWidget {
  const KycVerificationRejectedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: SingleChildScrollView(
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
                  const Text(
                    'Application #FB-4092',
                    style: TextStyle(
                      color: Color(0xFF5F6570),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const _RejectionSummary(),
              const SizedBox(height: 20),
              const _CorrectionCard(),
              const SizedBox(height: 20),
              const _RejectedTimeline(),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 49,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const FarmerKycScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF075E4D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.upload_file_outlined, size: 19),
                      SizedBox(width: 9),
                      Text(
                        'Re-upload Documents',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Support contact is not configured yet.'),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF17202D),
                    side: const BorderSide(color: Color(0xFFE1E6E3)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.support_agent_outlined,
                        size: 18,
                        color: Color(0xFF68716D),
                      ),
                      SizedBox(width: 9),
                      Text(
                        'Contact Support',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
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

class _RejectionSummary extends StatelessWidget {
  const _RejectionSummary();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEEEE),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cancel_outlined, size: 15, color: Color(0xFFB42318)),
                SizedBox(width: 7),
                Text(
                  'Verification Rejected',
                  style: TextStyle(
                    color: Color(0xFFB42318),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 13),
          const Text(
            'We couldn\'t verify\nyour documents',
            style: TextStyle(
              color: Color(0xFF17202D),
              fontSize: 25,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Your KYC submission was declined. Fix the\n'
            'issues below and re-upload clear photos to\n'
            'unlock project publishing and investments.',
            style: TextStyle(
              color: Color(0xFF5F6570),
              fontSize: 14,
              height: 1.42,
            ),
          ),
        ],
      ),
    );
  }
}

class _CorrectionCard extends StatelessWidget {
  const _CorrectionCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(17, 16, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6F3),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFFFAAA1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.report_gmailerrorred_outlined,
                color: Color(0xFFB42318),
                size: 19,
              ),
              SizedBox(width: 8),
              Text(
                'What needs to be fixed',
                style: TextStyle(
                  color: Color(0xFFB42318),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _CorrectionItem(
            icon: Icons.badge_outlined,
            title: 'National ID back is blurry',
            detail:
                'The barcode and issue date could not be\n'
                'read. Place the card on a dark, flat surface in\n'
                'bright daylight.',
          ),
          const SizedBox(height: 11),
          const _CorrectionItem(
            icon: Icons.face_outlined,
            title: 'Glare on live selfie',
            detail:
                'Remove glasses or step away from direct\n'
                'overhead lighting so your face matches your\n'
                'ID clearly.',
          ),
        ],
      ),
    );
  }
}

class _CorrectionItem extends StatelessWidget {
  const _CorrectionItem({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 17, color: const Color(0xFFB42318)),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF17202D),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                detail,
                style: const TextStyle(
                  color: Color(0xFF5F6570),
                  fontSize: 12,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RejectedTimeline extends StatelessWidget {
  const _RejectedTimeline();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 17, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Review timeline',
            style: TextStyle(
              color: Color(0xFF17202D),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          const _ReviewStep(
            icon: Icons.check,
            title: 'Submitted',
            detail: 'National ID & selfie received • Today, 2:15 PM',
            color: Color(0xFF0D5E3C),
            iconColor: Colors.white,
          ),
          const _TimelineLine(color: Color(0xFF0D5E3C)),
          const _ReviewStep(
            icon: Icons.check,
            title: 'Under Review',
            detail: 'Reviewed by compliance • Today, 4:40 PM',
            color: Color(0xFF0D5E3C),
            iconColor: Colors.white,
          ),
          const _TimelineLine(color: Color(0xFFE87882)),
          const _ReviewStep(
            icon: Icons.close,
            title: 'Rejected',
            detail: 'Re-upload required before publishing or\ninvesting',
            color: Color(0xFFFFEEEE),
            iconColor: Color(0xFFB42318),
            rejected: true,
          ),
        ],
      ),
    );
  }
}

class _ReviewStep extends StatelessWidget {
  const _ReviewStep({
    required this.icon,
    required this.title,
    required this.detail,
    required this.color,
    required this.iconColor,
    this.rejected = false,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Color color;
  final Color iconColor;
  final bool rejected;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: rejected
                ? Border.all(color: const Color(0xFFB42318), width: 1.5)
                : null,
          ),
          child: Icon(icon, size: 17, color: iconColor),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: rejected
                        ? const Color(0xFFB42318)
                        : const Color(0xFF17202D),
                    fontSize: 16,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: const TextStyle(
                    color: Color(0xFF5F6570),
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TimelineLine extends StatelessWidget {
  const _TimelineLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 51,
      child: Row(
        children: [
          const SizedBox(width: 15),
          Container(width: 2, height: 32, color: color),
        ],
      ),
    );
  }
}
