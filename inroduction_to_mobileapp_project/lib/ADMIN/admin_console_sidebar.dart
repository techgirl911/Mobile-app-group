import 'package:material_ui/material_ui.dart';

enum AdminConsoleSection {
  kycQueue,
  projectApprovals,
  harvestSettlements,
  payouts,
}

class AdminConsoleSidebar extends StatelessWidget {
  const AdminConsoleSidebar({
    super.key,
    required this.compact,
    required this.selectedSection,
    required this.onSelected,
  });

  final bool compact;
  final AdminConsoleSection selectedSection;
  final ValueChanged<AdminConsoleSection> onSelected;

  static const _navigationItems = [
    (
      Icons.verified_user_outlined,
      'KYC Queue',
      '4',
      AdminConsoleSection.kycQueue,
    ),
    (
      Icons.agriculture_outlined,
      'Project Approvals',
      '3',
      AdminConsoleSection.projectApprovals,
    ),
    (
      Icons.calculate_outlined,
      'Harvest Settlements',
      '',
      AdminConsoleSection.harvestSettlements,
    ),
    (
      Icons.account_balance_wallet_outlined,
      'Payouts',
      '2',
      AdminConsoleSection.payouts,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: compact ? 72 : 256,
      color: const Color(0xFF155B35),
      child: Column(
        children: [
          Container(
            height: 82,
            padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 20),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFF2A6B48), width: 1),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F8F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.agriculture,
                    size: 21,
                    color: Color(0xFFE18400),
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(width: 12),
                  const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Farmbase',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          height: 1.05,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Admin Console',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          for (final item in _navigationItems)
            Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 10 : 12,
                0,
                compact ? 10 : 12,
                8,
              ),
              child: _SidebarItem(
                icon: item.$1,
                label: item.$2,
                badge: item.$3,
                compact: compact,
                selected: item.$4 == selectedSection,
                onTap: () => onSelected(item.$4),
              ),
            ),
          const Spacer(),
          if (!compact)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF2A6B48),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(0xFFE18400),
                    child: Text(
                      'AO',
                      style: TextStyle(
                        color: Color(0xFF17201D),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Amina Oumarou',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Operations Lead',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.only(bottom: 20),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xFFE18400),
                child: Text('AO'),
              ),
            ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.badge,
    required this.compact,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String badge;
  final bool compact;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: selected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: selected ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Row(
          mainAxisAlignment: compact
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: compact ? 0 : 14),
              child: Icon(
                icon,
                size: 18,
                color: selected ? const Color(0xFF155B35) : Colors.white,
              ),
            ),
            if (!compact) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? const Color(0xFF155B35) : Colors.white,
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (badge.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(right: 13),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFFFFEEE4)
                        : const Color(0xFF367452),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      color: selected ? const Color(0xFF8B430A) : Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
