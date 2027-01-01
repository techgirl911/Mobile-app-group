import 'package:material_ui/material_ui.dart';

import 'farmer_dashboard.dart';

class NotificationPermissionScreen extends StatelessWidget {
  const NotificationPermissionScreen({super.key});

  void _continueToDashboard(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const FarmerDashboardScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _NotificationIllustration(),
              const SizedBox(height: 24),
              const Text(
                'Never miss a harvest update',
                style: TextStyle(
                  color: Color(0xFF17202D),
                  fontSize: 25,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Turn on alerts to follow your funded farms from\n'
                'planting to payout.',
                style: TextStyle(
                  color: Color(0xFF5F6570),
                  fontSize: 15,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 24),
              const _BenefitsCard(),
              const SizedBox(height: 90),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: const ValueKey('notification-enable'),
                  onPressed: () => _continueToDashboard(context),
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
                      Icon(Icons.notifications_active_outlined, size: 19),
                      SizedBox(width: 9),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Enable Notifications',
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
              const SizedBox(height: 11),
              Center(
                child: TextButton(
                  key: const ValueKey('notification-skip'),
                  onPressed: () => _continueToDashboard(context),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF5F6570),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  child: const Text('Skip for now'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationIllustration extends StatelessWidget {
  const _NotificationIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          color: const Color(0xFFF1F8F3),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                left: 74,
                top: 44,
                child: _Dot(color: const Color(0xFFB9DCC3), size: 6),
              ),
              Positioned(
                left: 84,
                top: 31,
                child: _Dot(color: const Color(0xFFA8D7B8), size: 4),
              ),
              Positioned(
                right: 74,
                top: 85,
                child: _Dot(color: const Color(0xFFB9DCC3), size: 5),
              ),
              Positioned(
                left: 84,
                bottom: 51,
                child: _Dot(color: const Color(0xFFB9DCC3), size: 5),
              ),
              Positioned(
                right: 93,
                bottom: 41,
                child: _Dot(color: const Color(0xFFA8D7B8), size: 4),
              ),
              Positioned(
                left: 97,
                bottom: 42,
                child: Transform.rotate(
                  angle: -0.4,
                  child: const Icon(
                    Icons.eco,
                    size: 55,
                    color: Color(0xFFACD9BB),
                  ),
                ),
              ),
              Positioned(
                right: 67,
                top: 30,
                child: Transform.rotate(
                  angle: 0.25,
                  child: const Icon(
                    Icons.spa_outlined,
                    size: 67,
                    color: Color(0xFF91CDA6),
                  ),
                ),
              ),
              Container(
                width: 83,
                height: 145,
                decoration: BoxDecoration(
                  color: const Color(0xFFFCFFFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFC8E4D1), width: 4),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 39,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFC8E4D1),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(6),
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.notifications_active,
                      color: Color(0xFFE5A020),
                      size: 40,
                    ),
                    const SizedBox(height: 7),
                    Container(
                      width: 43,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD7E8DB),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      width: 28,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4EEE5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
              Positioned(
                left: 85,
                top: 58,
                child: Transform.rotate(
                  angle: -0.28,
                  child: const Icon(
                    Icons.notifications_active,
                    size: 49,
                    color: Color(0xFFE89B13),
                    shadows: [
                      Shadow(
                        color: Color(0x553D3D26),
                        blurRadius: 5,
                        offset: Offset(2, 3),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 91,
                top: 84,
                child: Container(
                  width: 43,
                  height: 51,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4D9),
                    border: Border.all(
                      color: const Color(0xFFE9BD63),
                      width: 2,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x223D3D26),
                        blurRadius: 4,
                        offset: Offset(1, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.eco,
                    size: 27,
                    color: Color(0xFF4B8C48),
                  ),
                ),
              ),
              Positioned(
                right: 64,
                bottom: 64,
                child: Container(
                  width: 61,
                  height: 50,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x333D3D26),
                        blurRadius: 5,
                        offset: Offset(1, 3),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: Container(
                      color: const Color(0xFFB8D9B6),
                      child: const Stack(
                        children: [
                          Align(
                            alignment: Alignment.topCenter,
                            child: Icon(
                              Icons.wb_sunny_outlined,
                              size: 16,
                              color: Color(0xFFEBA62E),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Icon(
                              Icons.grass,
                              size: 43,
                              color: Color(0xFF155B38),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Icon(
                              Icons.grass,
                              size: 30,
                              color: Color(0xFF2A8B43),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _BenefitsCard extends StatelessWidget {
  const _BenefitsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 18, 19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: const Column(
        children: [
          _BenefitRow(
            icon: Icons.flag_outlined,
            iconColor: Color(0xFF0D5E3C),
            iconBackground: Color(0xFFEAF4E9),
            title: 'Funding milestones',
            description:
                'Instant confirmation when your farm\n'
                'reaches 100% funding and planting begins.',
          ),
          SizedBox(height: 15),
          _BenefitRow(
            icon: Icons.camera_alt_outlined,
            iconColor: Color(0xFF984508),
            iconBackground: Color(0xFFFFEEE4),
            title: 'Farm photo updates',
            description:
                'Weekly field photos and agronomist check-\n'
                'ins straight from the farm.',
          ),
          SizedBox(height: 15),
          _BenefitRow(
            icon: Icons.payments_outlined,
            iconColor: Color(0xFF0D5E3C),
            iconBackground: Color(0xFFEAF4E9),
            title: 'Harvest payouts',
            description:
                'Real-time alerts when returns settle into\n'
                'your MTN MoMo, Orange Money, or\n'
                'bank account.',
          ),
        ],
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconBackground,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 19, color: iconColor),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 15,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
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
