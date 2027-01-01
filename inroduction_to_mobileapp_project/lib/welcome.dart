import 'package:material_ui/material_ui.dart';

import 'registration.dart';
import 'sign_in.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _investorSelected = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 18),
                      const _Brand(),
                      const SizedBox(height: 29),
                      const Text(
                        'Invest in real farms,\nshare the harvest',
                        style: TextStyle(
                          color: Color(0xFF17202D),
                          fontSize: 28,
                          height: 1.12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(height: 11),
                      const Text(
                        'Choose how you want to participate in verified local\n'
                        'agriculture across Cameroon and West Africa.',
                        style: TextStyle(
                          color: Color(0xFF5F6570),
                          fontSize: 16,
                          height: 1.35,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _RoleCard(
                        selected: _investorSelected,
                        iconBackground: const Color(0xFF0D5E4B),
                        iconColor: Colors.white,
                        icon: Icons.trending_up,
                        title: 'Investor',
                        subtitle: 'Grow your capital',
                        description:
                            'Fund vetted cocoa, maize, and poultry farms.\n'
                            'Track field milestones and receive seasonal\n'
                            'harvest payouts.',
                        onTap: () => setState(() => _investorSelected = true),
                      ),
                      const SizedBox(height: 16),
                      _RoleCard(
                        selected: !_investorSelected,
                        iconBackground: const Color(0xFFFBE8DA),
                        iconColor: const Color(0xFFCA5D16),
                        icon: Icons.agriculture_outlined,
                        title: 'Farmer',
                        subtitle: 'Access farm financing',
                        description:
                            'Raise working capital for seeds, inputs,\n'
                            'and harvest logistics with direct mobile\n'
                            'money disbursements.',
                        onTap: () => setState(() => _investorSelected = false),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          key: const ValueKey('welcome-continue'),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => RegistrationScreen(
                                  role: _investorSelected
                                      ? RegistrationRole.investor
                                      : RegistrationRole.farmer,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF075E4D),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            _investorSelected
                                ? 'Continue as Investor'
                                : 'Continue as Farmer',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 13),
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const SignInScreen(),
                              ),
                            );
                          },
                          child: RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                color: Color(0xFF5F6570),
                                fontSize: 15,
                              ),
                              children: [
                                TextSpan(text: 'Already have an account? '),
                                TextSpan(
                                  text: 'Sign in',
                                  style: TextStyle(
                                    color: Color(0xFF075E4D),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFFBE5D1),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Center(
            child: Container(
              width: 21,
              height: 21,
              decoration: const BoxDecoration(
                color: Color(0xFFE87914),
                shape: BoxShape.circle,
              ),
              child: const Align(
                alignment: Alignment(0.15, -0.15),
                child: SizedBox(
                  width: 5,
                  height: 5,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(0xFF17202D),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fambase',
              style: TextStyle(
                color: Color(0xFF17202D),
                fontSize: 20,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'AGRICULTURAL WEALTH',
              style: TextStyle(
                color: Color(0xFF9C3F00),
                fontSize: 12,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.selected,
    required this.iconBackground,
    required this.iconColor,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.onTap,
  });

  final bool selected;
  final Color iconBackground;
  final Color iconColor;
  final IconData icon;
  final String title;
  final String subtitle;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 162),
        padding: const EdgeInsets.fromLTRB(21, 24, 21, 20),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF2FAF6) : const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected ? const Color(0xFF0D715C) : const Color(0xFFE8EBE9),
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 25),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Color(0xFF17202D),
                          fontSize: 17,
                          height: 1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: selected
                              ? const Color(0xFF0D715C)
                              : const Color(0xFF9A4A15),
                          fontSize: 13,
                          height: 1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                _SelectionIndicator(selected: selected),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              description,
              style: const TextStyle(
                color: Color(0xFF656B77),
                fontSize: 15,
                height: 1.48,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectionIndicator extends StatelessWidget {
  const _SelectionIndicator({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? const Color(0xFFEAF7F2) : Colors.transparent,
        border: Border.all(
          color: selected ? const Color(0xFF0D715C) : const Color(0xFF59616C),
          width: 1.8,
        ),
      ),
      child: selected
          ? const Icon(Icons.check, size: 15, color: Color(0xFF0D715C))
          : null,
    );
  }
}
