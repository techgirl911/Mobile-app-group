import 'package:material_ui/material_ui.dart';

import 'investor_bottom_nav.dart';
import 'investor_portfolio_dashboard.dart';
import 'project_discovery_feed.dart';
import 'profile_payout_settings.dart';
import 'wallet_deposit_screen.dart';
import 'wallet_withdrawal_screen.dart';

class WalletTransactionScreen extends StatelessWidget {
  const WalletTransactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),
      body: SafeArea(
        child: SingleChildScrollView(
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
                    child: const Text(
                      'MTN MoMo Linked',
                      style: TextStyle(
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
                onDeposit: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const WalletDepositScreen(),
                    ),
                  );
                },
                onWithdraw: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const WalletWithdrawalScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              const _TransactionHistoryCard(),
            ],
          ),
        ),
      ),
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
}

class _WalletBalanceCard extends StatelessWidget {
  const _WalletBalanceCard({required this.onDeposit, required this.onWithdraw});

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
          const Text(
            '\$1,240.00',
            style: TextStyle(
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
          const Row(
            children: [
              Icon(Icons.lock_outline, color: Colors.white, size: 17),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Escrow Locked Funds',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
              Text(
                '\$750.00',
                style: TextStyle(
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
  const _TransactionHistoryCard();

  static const _transactions = [
    _WalletTransaction(
      icon: Icons.trending_up,
      title: 'Profit Payout • Cassava #12',
      date: 'Dec 20, 2026',
      amount: '+\$142.50',
      iconColor: Color(0xFF155B35),
      iconBackground: Color(0xFFEAF4E9),
      amountColor: Color(0xFF155B35),
    ),
    _WalletTransaction(
      icon: Icons.agriculture_outlined,
      title: 'Invested • Mbalmayo Cocoa',
      date: 'Dec 18, 2026',
      amount: '-\$250.00',
      iconColor: Color(0xFF303832),
      iconBackground: Color(0xFFF0F2F0),
      amountColor: Color(0xFF17201D),
    ),
    _WalletTransaction(
      icon: Icons.replay,
      title: 'Auto-Refund • Goal Unmet',
      date: 'Dec 12, 2026',
      amount: '+\$100.00',
      iconColor: Color(0xFF8B430A),
      iconBackground: Color(0xFFFFEEE4),
      amountColor: Color(0xFF155B35),
    ),
    _WalletTransaction(
      icon: Icons.arrow_downward,
      title: 'Deposit via MTN MoMo',
      date: 'Dec 10, 2026',
      amount: '+\$500.00',
      iconColor: Color(0xFF155B35),
      iconBackground: Color(0xFFEAF4E9),
      amountColor: Color(0xFF155B35),
    ),
  ];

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
          for (var i = 0; i < _transactions.length; i++) ...[
            _TransactionRow(transaction: _transactions[i]),
            if (i != _transactions.length - 1)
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
    required this.amount,
    required this.iconColor,
    required this.iconBackground,
    required this.amountColor,
  });

  final IconData icon;
  final String title;
  final String date;
  final String amount;
  final Color iconColor;
  final Color iconBackground;
  final Color amountColor;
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
            transaction.amount,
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
