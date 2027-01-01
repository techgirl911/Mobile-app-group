import 'package:material_ui/material_ui.dart';

import 'notification_permission.dart';

class KycVerificationStatusScreen extends StatelessWidget {
  const KycVerificationStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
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
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: const [
                      _StatusCard(),
                      SizedBox(height: 24),
                      _TimelineCard(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const _Notice(),
              const SizedBox(height: 13),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: const ValueKey('kyc-status-notifications'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const NotificationPermissionScreen(),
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.notifications_active_outlined, size: 19),
                      const SizedBox(width: 9),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Continue to Notifications',
                            style: const TextStyle(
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
              const SizedBox(height: 21),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard();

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
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEEE4),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.schedule, size: 14, color: Color(0xFF984508)),
                SizedBox(width: 5),
                Text(
                  'Verification Pending',
                  style: TextStyle(
                    color: Color(0xFF8B430A),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'We\'re reviewing\nyour documents',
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
            'Our compliance team is verifying your national\n'
            'ID and live selfie. This usually takes under\n'
            '24 hours.',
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

class _TimelineCard extends StatelessWidget {
  const _TimelineCard();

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
          const _TimelineItem(
            icon: Icons.check,
            state: _TimelineState.completed,
            title: 'Submitted',
            detail: 'National ID & selfie received • Today, 2:15 PM',
          ),
          _TimelineConnector(color: const Color(0xFF0D5E3C), height: 51),
          const _TimelineItem(
            icon: Icons.hourglass_top,
            state: _TimelineState.current,
            title: 'Under Review',
            detail: 'In progress — Identity & farm eligibility check',
          ),
          _TimelineConnector(color: const Color(0xFFDDE3E3), height: 51),
          const _TimelineItem(
            icon: Icons.verified_user_outlined,
            state: _TimelineState.future,
            title: 'Approved / Rejected',
            detail: 'You\'ll get a push alert as soon as a decision is\nmade',
          ),
        ],
      ),
    );
  }
}

enum _TimelineState { completed, current, future }

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.icon,
    required this.state,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final _TimelineState state;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final iconColor = switch (state) {
      _TimelineState.completed => const Color(0xFFFFFFFF),
      _TimelineState.current => const Color(0xFF984508),
      _TimelineState.future => const Color(0xFF68716D),
    };
    final backgroundColor = switch (state) {
      _TimelineState.completed => const Color(0xFF0D5E3C),
      _TimelineState.current => const Color(0xFFFFF1E7),
      _TimelineState.future => const Color(0xFFF1F3F2),
    };
    final titleColor = state == _TimelineState.future
        ? const Color(0xFF68716D)
        : const Color(0xFF17202D);
    final detailColor = state == _TimelineState.current
        ? const Color(0xFF8B430A)
        : const Color(0xFF5F6570);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
            border: state == _TimelineState.current
                ? Border.all(color: const Color(0xFFE07810), width: 1.5)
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
                    color: titleColor,
                    fontSize: 16,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: TextStyle(
                    color: detailColor,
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

class _TimelineConnector extends StatelessWidget {
  const _TimelineConnector({required this.color, required this.height});

  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        children: [
          const SizedBox(width: 15),
          Container(width: 2, height: height, color: color),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.info_outline, size: 17, color: Color(0xFF984508)),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Project publishing stays locked until KYC is\n'
              'approved, but you can finish setting up alerts now.',
              style: TextStyle(
                color: Color(0xFF5F6570),
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
