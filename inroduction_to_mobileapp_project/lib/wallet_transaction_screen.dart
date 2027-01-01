import 'package:material_ui/material_ui.dart';

import 'api_service.dart';
import 'investor_bottom_nav.dart';
import 'investor_portfolio_dashboard.dart';
import 'project_discovery_feed.dart';
import 'profile_payout_settings.dart';
import 'wallet_deposit_screen.dart';
import 'wallet_withdrawal_screen.dart';

class WalletTransactionScreen extends StatefulWidget {
  const WalletTransactionScreen({super.key});

  @override
  State<WalletTransactionScreen> createState() =>
      _WalletTransactionScreenState();
}

class _WalletTransactionScreenState extends State<WalletTransactionScreen> {
  _WalletHistoryData? _walletData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadWalletHistory();
  }

  Future<void> _loadWalletHistory() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await Api.get('/wallet/history');
      final map = data is Map
          ? Map<String, dynamic>.from(data)
          : <String, dynamic>{};

      if (!mounted) return;
      setState(() {
        _walletData = _WalletHistoryData.fromJson(map);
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

  Future<void> _openDeposit() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const WalletDepositScreen()),
    );
    if (result == true && mounted) {
      await _loadWalletHistory();
    }
  }

  Future<void> _openWithdraw() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const WalletWithdrawalScreen()),
    );
    if (result == true && mounted) {
      await _loadWalletHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),
      body: SafeArea(child: _buildBody(context)),
      bottomNavigationBar: InvestorBottomNavigationBar(
        selectedTab: InvestorNavTab.wallet,
        onSelected: (tab) {
          if (tab == InvestorNavTab.discover) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => const ProjectDiscoveryFeedScreen(),
              ),
            );
          } else if (tab == InvestorNavTab.portfolio) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => const InvestorPortfolioDashboardScreen(),
              ),
            );
          } else if (tab == InvestorNavTab.profile) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ProfilePayoutSettingsScreen(),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF155B35)),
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
                style: const TextStyle(color: Color(0xFF5F6862), fontSize: 14),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadWalletHistory,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF155B35),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final data = _walletData ?? _WalletHistoryData.empty();

    return RefreshIndicator(
      onRefresh: _loadWalletHistory,
      color: const Color(0xFF155B35),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Wallet',
                    style: TextStyle(
                      color: Color(0xFF17201D),
                      fontSize: 24,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF4E9),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    data.linkedBadge,
                    style: const TextStyle(
                      color: Color(0xFF155B35),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 19),
            _WalletBalanceCard(
              availableBalance: data.availableBalance,
              escrowLocked: data.escrowLocked,
              onDeposit: _openDeposit,
              onWithdraw: _openWithdraw,
            ),
            const SizedBox(height: 20),
            _TransactionHistoryCard(transactions: data.transactions),
          ],
        ),
      ),
    );
  }
}

class _WalletHistoryData {
  const _WalletHistoryData({
    required this.availableBalance,
    required this.escrowLocked,
    required this.linkedBadge,
    required this.transactions,
  });

  final double availableBalance;
  final double escrowLocked;
  final String linkedBadge;
  final List<_WalletTransaction> transactions;

  factory _WalletHistoryData.empty() => const _WalletHistoryData(
    availableBalance: 0,
    escrowLocked: 0,
    linkedBadge: 'MTN MoMo Linked',
    transactions: [],
  );

  factory _WalletHistoryData.fromJson(Map<String, dynamic> json) {
    final wallet = json['wallet'] is Map
        ? Map<String, dynamic>.from(json['wallet'] as Map)
        : json;

    final rawList = json['transactions'] is List
        ? json['transactions'] as List<dynamic>
        : (json['history'] is List
              ? json['history'] as List<dynamic>
              : (json['items'] is List
                    ? json['items'] as List<dynamic>
                    : <dynamic>[]));

    final txs = rawList
        .whereType()
        .map((e) => _WalletTransaction.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final available =
        double.tryParse(
          '${wallet['available_balance'] ?? wallet['balance'] ?? json['available_balance'] ?? json['balance'] ?? 0}',
        ) ??
        0;

    final escrow =
        double.tryParse(
          '${wallet['escrow_locked'] ?? wallet['locked_balance'] ?? json['escrow_locked'] ?? 0}',
        ) ??
        0;

    final linkedText =
        '${json['linked_method'] ?? wallet['linked_method'] ?? 'MTN MoMo Linked'}'
            .trim();

    return _WalletHistoryData(
      availableBalance: available,
      escrowLocked: escrow,
      linkedBadge: linkedText.isNotEmpty ? linkedText : 'MTN MoMo Linked',
      transactions: txs,
    );
  }
}

class _WalletBalanceCard extends StatelessWidget {
  const _WalletBalanceCard({
    required this.availableBalance,
    required this.escrowLocked,
    required this.onDeposit,
    required this.onWithdraw,
  });

  final double availableBalance;
  final double escrowLocked;
  final VoidCallback onDeposit;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(
        color: const Color(0xFF155B35),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Available Balance',
            style: TextStyle(color: Color(0xFFD7E6DD), fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            '\$${availableBalance.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              height: 1,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: Color(0xFF4A7A5C)),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.lock_outline, color: Colors.white, size: 17),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Escrow Locked Funds',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
              Text(
                '\$${escrowLocked.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _WalletActionButton(
                  label: 'Deposit',
                  icon: Icons.add,
                  filled: true,
                  onPressed: onDeposit,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _WalletActionButton(
                  label: 'Withdraw',
                  icon: Icons.arrow_upward,
                  filled: false,
                  onPressed: onWithdraw,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WalletActionButton extends StatelessWidget {
  const _WalletActionButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final foreground = filled ? const Color(0xFF155B35) : Colors.white;
    return SizedBox(
      height: 44,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 17),
        label: Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: foreground,
          backgroundColor: filled ? Colors.white : Colors.transparent,
          side: BorderSide(
            color: filled ? Colors.white : const Color(0xFF91AB9A),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }
}

class _TransactionHistoryCard extends StatelessWidget {
  const _TransactionHistoryCard({required this.transactions});

  final List<_WalletTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 19, 20, 7),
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
                  'Transaction history',
                  style: TextStyle(
                    color: Color(0xFF17201D),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                'Recent',
                style: TextStyle(
                  color: Color(0xFF5F6862),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          if (transactions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'No wallet transactions yet.',
                style: TextStyle(color: Color(0xFF5F6862), fontSize: 13),
              ),
            )
          else
            for (var i = 0; i < transactions.length; i++) ...[
              _TransactionRow(transaction: transactions[i]),
              if (i != transactions.length - 1)
                const Divider(height: 1, color: Color(0xFFDCE3E8)),
            ],
        ],
      ),
    );
  }
}

class _WalletTransaction {
  const _WalletTransaction({
    required this.icon,
    required this.title,
    required this.date,
    required this.amountText,
    required this.iconColor,
    required this.iconBackground,
    required this.amountColor,
  });

  final IconData icon;
  final String title;
  final String date;
  final String amountText;
  final Color iconColor;
  final Color iconBackground;
  final Color amountColor;

  factory _WalletTransaction.fromJson(Map<String, dynamic> json) {
    final rawType = '${json['type'] ?? ''}'.toLowerCase().trim();
    final rawAmount = double.tryParse('${json['amount'] ?? 0}') ?? 0;
    final isCredit =
        rawType.contains('deposit') ||
        rawType.contains('payout') ||
        rawType.contains('refund') ||
        rawType.contains('credit');

    final absVal = rawAmount.abs().toStringAsFixed(2);
    final formattedAmount = isCredit ? '+\$$absVal' : '-\$$absVal';

    final rawDate = '${json['created_at'] ?? json['date'] ?? ''}';
    final shortDate = rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate;

    IconData icon = Icons.swap_horiz;
    Color iconColor = const Color(0xFF155B35);
    Color iconBackground = const Color(0xFFEAF4E9);

    if (rawType.contains('payout') || rawType.contains('profit')) {
      icon = Icons.trending_up;
    } else if (rawType.contains('invest')) {
      icon = Icons.agriculture_outlined;
      iconColor = const Color(0xFF303832);
      iconBackground = const Color(0xFFF0F2F0);
    } else if (rawType.contains('refund')) {
      icon = Icons.replay;
      iconColor = const Color(0xFF8B430A);
      iconBackground = const Color(0xFFFFEEE4);
    } else if (rawType.contains('deposit')) {
      icon = Icons.arrow_downward;
    } else if (rawType.contains('withdraw')) {
      icon = Icons.arrow_upward;
      iconColor = const Color(0xFF8B430A);
      iconBackground = const Color(0xFFFFEEE4);
    }

    return _WalletTransaction(
      icon: icon,
      title:
          '${json['title'] ?? json['description'] ?? (rawType.isNotEmpty ? rawType : 'Wallet Transaction')}',
      date: shortDate.isNotEmpty ? shortDate : 'Recent',
      amountText: formattedAmount,
      iconColor: iconColor,
      iconBackground: iconBackground,
      amountColor: isCredit ? const Color(0xFF155B35) : const Color(0xFF17201D),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.transaction});

  final _WalletTransaction transaction;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: transaction.iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(
              transaction.icon,
              size: 18,
              color: transaction.iconColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF17201D),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  transaction.date,
                  style: const TextStyle(
                    color: Color(0xFF5F6862),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            transaction.amountText,
            style: TextStyle(
              color: transaction.amountColor,
              fontSize: 12,
              fontFamily: 'monospace',
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
