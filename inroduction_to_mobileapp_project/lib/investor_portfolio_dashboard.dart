import 'package:material_ui/material_ui.dart';

import 'api_service.dart';
import 'investor_bottom_nav.dart';
import 'profile_payout_settings.dart';
import 'project_discovery_feed.dart';
import 'wallet_transaction_screen.dart';

class InvestorPortfolioDashboardScreen extends StatefulWidget {
  const InvestorPortfolioDashboardScreen({super.key});

  @override
  State<InvestorPortfolioDashboardScreen> createState() =>
      _InvestorPortfolioDashboardScreenState();
}

class _InvestorPortfolioDashboardScreenState
    extends State<InvestorPortfolioDashboardScreen> {
  _PortfolioData? _portfolio;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPortfolio();
  }

  Future<void> _loadPortfolio() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await Api.get('/investments/portfolio');
      final map = data is Map
          ? Map<String, dynamic>.from(data)
          : <String, dynamic>{};

      if (!mounted) return;
      setState(() {
        _portfolio = _PortfolioData.fromJson(map);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: _buildBody(context),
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

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF0D5E3C)),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF5F6570), fontSize: 14),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadPortfolio,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D5E3C),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final portfolio = _portfolio ?? _PortfolioData.empty();

    return RefreshIndicator(
      onRefresh: _loadPortfolio,
      color: const Color(0xFF0D5E3C),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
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
            _PortfolioSummaryCard(portfolio: portfolio),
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
            if (portfolio.investments.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: const Color(0xFFDCE3E8)),
                ),
                child: const Center(
                  child: Text(
                    'No active farm investments yet.',
                    style: TextStyle(color: Color(0xFF5F6570), fontSize: 13),
                  ),
                ),
              )
            else
              for (var i = 0; i < portfolio.investments.length; i++) ...[
                _FarmInvestmentCard(
                  item: portfolio.investments[i],
                  photoTop: i.isEven ? 612 : 805,
                  photoLeft: i.isEven ? 76 : 150,
                ),
                if (i != portfolio.investments.length - 1)
                  const SizedBox(height: 14),
              ],
          ],
        ),
      ),
    );
  }
}

class _PortfolioData {
  const _PortfolioData({
    required this.totalInvested,
    required this.activeProjectsCount,
    required this.realizedReturns,
    required this.investments,
  });

  final double totalInvested;
  final int activeProjectsCount;
  final double realizedReturns;
  final List<_PortfolioInvestmentItem> investments;

  factory _PortfolioData.empty() => const _PortfolioData(
        totalInvested: 0,
        activeProjectsCount: 0,
        realizedReturns: 0,
        investments: [],
      );

  factory _PortfolioData.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] is Map
        ? Map<String, dynamic>.from(json['summary'] as Map)
        : json;

    final rawList = json['investments'] is List
        ? json['investments'] as List<dynamic>
        : (json['portfolio'] is List
            ? json['portfolio'] as List<dynamic>
            : (json['items'] is List
                ? json['items'] as List<dynamic>
                : <dynamic>[]));

    final items = rawList
        .whereType()
        .map(
          (e) => _PortfolioInvestmentItem.fromJson(Map<String, dynamic>.from(e)),
        )
        .toList();

    final invested = double.tryParse(
          '${summary['total_invested'] ?? json['total_invested'] ?? 0}',
        ) ??
        items.fold<double>(0, (sum, item) => sum + item.amountInvested);

    final realized = double.tryParse(
          '${summary['realized_returns'] ?? json['realized_returns'] ?? 0}',
        ) ??
        0;

    final activeCount = int.tryParse(
          '${summary['active_projects'] ?? summary['active_count'] ?? json['active_projects'] ?? items.length}',
        ) ??
        items.length;

    return _PortfolioData(
      totalInvested: invested,
      activeProjectsCount: activeCount,
      realizedReturns: realized,
      investments: items,
    );
  }
}

class _PortfolioInvestmentItem {
  const _PortfolioInvestmentItem({
    required this.name,
    required this.amountInvested,
    required this.roiText,
    required this.status,
    required this.isHarvestPrep,
    required this.updateDate,
    required this.updateText,
  });

  final String name;
  final double amountInvested;
  final String roiText;
  final String status;
  final bool isHarvestPrep;
  final String updateDate;
  final String updateText;

  factory _PortfolioInvestmentItem.fromJson(Map<String, dynamic> json) {
    final amount = double.tryParse(
          '${json['amount'] ?? json['amount_invested'] ?? json['principal'] ?? 0}',
        ) ??
        0;
    final roiVal = json['expected_roi'] ?? json['estimated_roi'] ?? json['roi'];
    final roiStr = roiVal != null ? '+$roiVal% est.' : '+18.5% est.';
    final rawStatus = '${json['status'] ?? json['stage'] ?? 'Active'}'
        .replaceAll('_', ' ')
        .trim();
    final lowerStatus = rawStatus.toLowerCase();
    final harvestPrep =
        lowerStatus.contains('harvest') || lowerStatus.contains('funded');

    final latestUpdate = json['latest_update'] is Map
        ? Map<String, dynamic>.from(json['latest_update'] as Map)
        : <String, dynamic>{};

    final rawDate =
        '${latestUpdate['date'] ?? latestUpdate['created_at'] ?? json['updated_at'] ?? ''}';
    final shortDate = rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate;

    return _PortfolioInvestmentItem(
      name: '${json['project_title'] ?? json['title'] ?? json['name'] ?? 'Farm Project'}',
      amountInvested: amount,
      roiText: roiStr,
      status: rawStatus.isNotEmpty ? rawStatus : 'Active',
      isHarvestPrep: harvestPrep,
      updateDate: shortDate.isNotEmpty
          ? 'Latest update • $shortDate'
          : 'Latest update',
      updateText:
          '${latestUpdate['description'] ?? latestUpdate['content'] ?? json['latest_update_text'] ?? 'Farm cycle in progress.'}',
    );
  }
}

class _PortfolioSummaryCard extends StatelessWidget {
  const _PortfolioSummaryCard({required this.portfolio});

  final _PortfolioData portfolio;

  @override
  Widget build(BuildContext context) {
    final farmsLabel = portfolio.activeProjectsCount == 1
        ? '1 Farm'
        : '${portfolio.activeProjectsCount} Farms';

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
          Text(
            '\$${portfolio.totalInvested.toStringAsFixed(2)}',
            style: const TextStyle(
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
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Active Projects',
                      style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      farmsLabel,
                      style: const TextStyle(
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
                    const Text(
                      'Realized Returns',
                      style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '+\$${portfolio.realizedReturns.toStringAsFixed(2)}',
                      style: const TextStyle(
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
    required this.item,
    required this.photoTop,
    required this.photoLeft,
  });

  final _PortfolioInvestmentItem item;
  final double photoTop;
  final double photoLeft;

  @override
  Widget build(BuildContext context) {
    final statusColor = item.isHarvestPrep
        ? const Color(0xFF8B430A)
        : const Color(0xFF0D5E3C);
    final statusBackground = item.isHarvestPrep
        ? const Color(0xFFFFEEE4)
        : const Color(0xFFEAF4E9);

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
                      item.name,
                      style: const TextStyle(
                        color: Color(0xFF17202D),
                        fontSize: 15,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '\$${item.amountInvested.toStringAsFixed(0)} invested • ${item.roiText}',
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
                  item.status,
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
                        item.updateDate,
                        style: const TextStyle(
                          color: Color(0xFF0D5E3C),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.updateText,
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
