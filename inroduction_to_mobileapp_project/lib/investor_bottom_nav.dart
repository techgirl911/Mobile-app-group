import 'package:material_ui/material_ui.dart';

enum InvestorNavTab { discover, portfolio, wallet, profile }

class InvestorBottomNavigationBar extends StatelessWidget {
  const InvestorBottomNavigationBar({
    super.key,
    required this.selectedTab,
    required this.onSelected,
  });

  final InvestorNavTab selectedTab;
  final ValueChanged<InvestorNavTab> onSelected;

  static const _items = [
    (Icons.explore_outlined, 'Discover', InvestorNavTab.discover),
    (Icons.donut_large_outlined, 'Portfolio', InvestorNavTab.portfolio),
    (Icons.account_balance_wallet_outlined, 'Wallet', InvestorNavTab.wallet),
    (Icons.person_outline, 'Profile', InvestorNavTab.profile),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFDCE3E8))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (final item in _items)
                Expanded(
                  child: InkWell(
                    onTap: () => onSelected(item.$3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item.$1,
                          size: 20,
                          color: item.$3 == selectedTab
                              ? const Color(0xFF0D5E3C)
                              : const Color(0xFF68716D),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.$2,
                          style: TextStyle(
                            color: item.$3 == selectedTab
                                ? const Color(0xFF0D5E3C)
                                : const Color(0xFF68716D),
                            fontSize: 11,
                            fontWeight: item.$3 == selectedTab
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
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
