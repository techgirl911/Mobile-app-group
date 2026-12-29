import 'package:material_ui/material_ui.dart';

import 'investor_bottom_nav.dart';
import 'profile_payout_settings.dart';
import 'project_discovery_feed.dart';
import 'wallet_transaction_screen.dart';

class InvestorPortfolioDashboardScreen extends StatelessWidget {
  const InvestorPortfolioDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Portfolio',
                          style: TextStyle(
                            color: Color(0xFF17202D),
                            fontSize: 24,
                            height: 1.05,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Track active farms & harvest returns',
                          style: TextStyle(
                            color: Color(0xFF5F6570),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF4E9),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFDCE3E8)),
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      color: Color(0xFF0D5E3C),
                      size: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 21),
              const _PortfolioSummaryCard(),
              const SizedBox(height: 21),
              const Text(
                'Active farm investments',
                style: TextStyle(
                  color: Color(0xFF17202D),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              const _FarmInvestmentCard(
                name: 'Bafoussam Maize & Soy',
                investment: '\$500 invested • +19.2%\nest.',
                status: 'Harvest Prep',
                statusColor: Color(0xFF8B430A),
                statusBackground: Color(0xFFFFEEE4),
                updateDate: 'Latest update • Dec 21',
                updateText:
                    'Drying racks filled at 14% moisture.\n'
                    'Payout scheduled Feb 18.',
                photoTop: 612,
                photoLeft: 76,
              ),
              const SizedBox(height: 14),
              const _FarmInvestmentCard(
                name: 'Mbalmayo Cocoa\nExpansion',
                investment: '\$250 invested • +18.5%\nest.',
                status: 'Growth • Wk 8',
                statusColor: Color(0xFF0D5E3C),
                statusBackground: Color(0xFFEAF4E9),
                updateDate: 'Latest update • Dec 16',
                updateText:
                    'Organic fertilizer applied; healthy\n'
                    'flowering across all plots.',
                photoTop: 805,
                photoLeft: 150,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: InvestorBottomNavigationBar(
        selectedTab: InvestorNavTab.portfolio,
        onSelected: (tab) {
          if (tab == InvestorNavTab.discover) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => const ProjectDiscoveryFeedScreen(),
              ),
            );
          } else if (tab != InvestorNavTab.portfolio) {
            if (tab == InvestorNavTab.wallet) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => const WalletTransactionScreen(),
                ),
              );
            } else {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ProfilePayoutSettingsScreen(),
                ),
              );
            }
          }
        },
      ),
    );
  }
}

class _PortfolioSummaryCard extends StatelessWidget {
  const _PortfolioSummaryCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFDCE3E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Invested',
            style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
          ),
          const SizedBox(height: 4),
          const Text(
            '\$1,850.00',
            style: TextStyle(
              color: Color(0xFF17202D),
              fontSize: 29,
              height: 1,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 17),
          const Divider(height: 1, color: Color(0xFFDCE3E8)),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Active Projects',
                      style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '4 Farms',
                      style: TextStyle(
                        color: Color(0xFF17202D),
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Realized Returns',
                      style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '+\$342.50',
                      style: TextStyle(
                        color: Color(0xFF0D5E3C),
                        fontSize: 20,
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

class _FarmInvestmentCard extends StatelessWidget {
  const _FarmInvestmentCard({
    required this.name,
    required this.investment,
    required this.status,
    required this.statusColor,
    required this.statusBackground,
    required this.updateDate,
    required this.updateText,
    required this.photoTop,
    required this.photoLeft,
  });

  final String name;
  final String investment;
  final String status;
  final Color statusColor;
  final Color statusBackground;
  final String updateDate;
  final String updateText;
  final double photoTop;
  final double photoLeft;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFDCE3E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Color(0xFF17202D),
                        fontSize: 15,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      investment,
                      style: const TextStyle(
                        color: Color(0xFF5F6570),
                        fontSize: 12,
                        height: 1.3,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F2F2),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                _FarmUpdatePhoto(top: photoTop, left: photoLeft),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        updateDate,
                        style: const TextStyle(
                          color: Color(0xFF0D5E3C),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        updateText,
                        style: const TextStyle(
                          color: Color(0xFF17202D),
                          fontSize: 11,
                          height: 1.3,
                        ),
                      ),
                    ],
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

class _FarmUpdatePhoto extends StatelessWidget {
  const _FarmUpdatePhoto({required this.top, required this.left});

  final double top;
  final double left;

  static const _source =
      'lib/assets/farmer project detail and timeline screen.png';
  static const _sourceWidth = 390.0;
  static const _sourceHeight = 1030.0;
  static const _cropSize = 94.0;

  @override
  Widget build(BuildContext context) {
    const scale = 56 / _cropSize;
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: SizedBox(
        width: 56,
        height: 56,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: -left * scale,
              top: -top * scale,
              width: _sourceWidth * scale,
              height: _sourceHeight * scale,
              child: Image.asset(
                _source,
                fit: BoxFit.fill,
                errorBuilder: (context, error, stackTrace) => const ColoredBox(
                  color: Color(0xFF4B7543),
                  child: Icon(Icons.grass, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
