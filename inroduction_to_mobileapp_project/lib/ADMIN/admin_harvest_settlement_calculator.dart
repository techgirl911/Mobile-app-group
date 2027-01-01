import 'package:material_ui/material_ui.dart';

import '../api_service.dart';
import 'admin_console_sidebar.dart';
import 'admin_kyc_review_queue.dart';
import 'admin_payout_distribution_receipts.dart';
import 'admin_project_approval_queue.dart';

class AdminHarvestSettlementCalculatorScreen extends StatefulWidget {
  const AdminHarvestSettlementCalculatorScreen({super.key});

  @override
  State<AdminHarvestSettlementCalculatorScreen> createState() =>
      _AdminHarvestSettlementCalculatorScreenState();
}

class _AdminHarvestSettlementCalculatorScreenState
    extends State<AdminHarvestSettlementCalculatorScreen> {
  List<dynamic> _projects = [];
  List<_SettlementInvestor> _investors = [];
  dynamic _project;

  double get _escrowPrincipal =>
      _investors.fold(0.0, (sum, i) => sum + i.principal);

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _load() async {
    try {
      final data = await Api.get('/admin/projects') as List;
      if (!mounted) return;
      setState(
        () => _projects = data
            .where((p) => p['status'] == 'funded' || p['status'] == 'harvested')
            .toList(),
      );
      if (_projects.isNotEmpty) await _choose(_projects.first);
    } on ApiException catch (e) {
      _message(e.message);
    }
  }

  Future<void> _choose(dynamic project) async {
    try {
      final rows =
          await Api.get('/admin/projects/${project['id']}/investments') as List;
      if (!mounted) return;
      final total = rows.fold<double>(
        0,
        (sum, r) => sum + double.parse('${r['amount']}'),
      );
      setState(() {
        _project = project;
        _investors = rows.map((r) {
          final name = '${r['full_name']}';
          final amount = double.parse('${r['amount']}');
          return _SettlementInvestor(
            name: name,
            initials: name
                .split(' ')
                .where((w) => w.isNotEmpty)
                .take(2)
                .map((w) => w[0].toUpperCase())
                .join(),
            principal: amount,
            share: total == 0 ? 0 : amount / total,
            channel: switch ('${r['payment_method']}') {
              'mtn_momo' => 'MTN MoMo',
              'orange_money' => 'Orange Money',
              _ => 'In-App Wallet',
            },
          );
        }).toList();
      });
    } on ApiException catch (e) {
      _message(e.message);
    }
  }

  final _revenueController = TextEditingController();
  double? _selectedPreset;

  double? get _revenue => double.tryParse(_revenueController.text);
  double get _grossProfit {
    final revenue = _revenue ?? 0;
    return revenue > _escrowPrincipal ? revenue - _escrowPrincipal : 0;
  }

  double get _platformFee => _grossProfit * 0.10;
  double get _farmerBonus => _grossProfit * 0.10;
  double get _investorProfit => _grossProfit - _platformFee - _farmerBonus;
  double get _totalPayout => _escrowPrincipal + _investorProfit;
  double get _roi =>
      _escrowPrincipal == 0 ? 0 : _investorProfit / _escrowPrincipal * 100;

  @override
  void dispose() {
    _revenueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compactSidebar = constraints.maxWidth < 700;
          final contentWidth =
              constraints.maxWidth - (compactSidebar ? 72 : 256);
          return Row(
            children: [
              AdminConsoleSidebar(
                compact: compactSidebar,
                selectedSection: AdminConsoleSection.harvestSettlements,
                onSelected: _onAdminSectionSelected,
              ),
              Expanded(child: _buildDashboard(contentWidth)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDashboard(double width) {
    final narrow = width < 850;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(narrow ? 18 : 32, 30, narrow ? 18 : 32, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(narrow),
          const SizedBox(height: 22),
          if (_projects.isEmpty)
            const Text('No funded project is waiting for settlement.')
          else
            DropdownButton<String>(
              value: _project == null ? null : '${_project['id']}',
              items: [
                for (final p in _projects)
                  DropdownMenuItem(
                    value: '${p['id']}',
                    child: Text('${p['title']}'),
                  ),
              ],
              onChanged: (id) =>
                  _choose(_projects.firstWhere((p) => '${p['id']}' == id)),
            ),
          const SizedBox(height: 12),
          _SettlementSummaryBar(
            farmer: '${_project?['farmer_name'] ?? '-'}',
            principal: _currency(_escrowPrincipal),
            backers: '${_investors.length} Investors',
          ),
          const SizedBox(height: 24),
          if (narrow)
            Column(
              children: [
                _buildRevenueCalculator(),
                const SizedBox(height: 20),
                _buildInvestorTable(),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 40, child: _buildRevenueCalculator()),
                const SizedBox(width: 24),
                Expanded(flex: 57, child: _buildInvestorTable()),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool narrow) {
    const heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Harvest Settlement Calculator',
          style: TextStyle(
            color: Color(0xFF17201D),
            fontSize: 28,
            height: 1.1,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Enter verified post-harvest net revenue to auto-calculate platform fees, principal, and proportional investor shares.',
          style: TextStyle(color: Color(0xFF5F6862), fontSize: 13, height: 1.5),
        ),
      ],
    );

    final cycleSelector = Container(
      width: 274,
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDCE3E8)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Text(
              'Bafoussam Maize & Soy — Cycle #04',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Color(0xFF17201D),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(width: 6),
          Icon(Icons.keyboard_arrow_down, size: 18, color: Color(0xFF59645D)),
        ],
      ),
    );

    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [heading, const SizedBox(height: 16), cycleSelector],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(child: heading),
        const SizedBox(width: 20),
        cycleSelector,
      ],
    );
  }

  Widget _buildRevenueCalculator() {
    final revenue = _revenue ?? 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 19, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDCE3E8)),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Revenue & Fee Breakdown',
            style: TextStyle(
              color: Color(0xFF17201D),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'All figures recalculate proportionally in real time.',
            style: TextStyle(color: Color(0xFF5F6862), fontSize: 11),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFDCE3E8)),
          ),
          const Text(
            'Verified Post-Harvest Net Revenue (USD)',
            style: TextStyle(
              color: Color(0xFF17201D),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 7),
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 13),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAF8),
              border: Border.all(color: const Color(0xFFC8D5CB)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Text(
                  '\$',
                  style: TextStyle(
                    color: Color(0xFF5F6862),
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    key: const ValueKey('settlement-revenue'),
                    controller: _revenueController,
                    onChanged: (_) => setState(() => _selectedPreset = null),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(
                      color: Color(0xFF17201D),
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _RevenuePresetChip(
                amount: 11200,
                label: 'Conservative',
                selected: _selectedPreset == 11200,
                onTap: _selectRevenuePreset,
              ),
              _RevenuePresetChip(
                amount: 12400,
                label: 'Verified',
                selected: _selectedPreset == 12400,
                onTap: _selectRevenuePreset,
              ),
              _RevenuePresetChip(
                amount: 13500,
                label: 'Surplus',
                selected: _selectedPreset == 13500,
                onTap: _selectRevenuePreset,
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SettlementBreakdown(
            principal: _escrowPrincipal,
            grossProfit: _grossProfit,
            platformFee: _platformFee,
            farmerBonus: _farmerBonus,
            netInvestorProfit: _investorProfit,
            roi: _roi,
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 15, 14),
            decoration: BoxDecoration(
              color: const Color(0xFF155B35),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TOTAL INVESTOR\nPAYOUT POOL',
                        style: TextStyle(
                          color: Color(0xFFDCEBE1),
                          fontSize: 10,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Ready for batch disbursement',
                        style: TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _currency(_totalPayout),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              key: const ValueKey('confirm-harvest-settlement'),
              onPressed: () => _confirmSettlement(revenue),
              icon: const Icon(Icons.lock_outline, size: 16),
              label: const Text(
                'Confirm & Lock Settlement',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF155B35),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvestorTable() {
    final allocations = _investors
        .map(
          (investor) => _InvestorAllocation(
            investor: investor,
            profit: _investorProfit * investor.share,
          ),
        )
        .toList();
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDCE3E8)),
        borderRadius: BorderRadius.circular(17),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 17, 18, 15),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Proportional Profit Share Preview',
                        style: TextStyle(
                          color: Color(0xFF17201D),
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        "Weighted by each investor's escrow principal",
                        style: TextStyle(
                          color: Color(0xFF5F6862),
                          fontSize: 11,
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
                    color: const Color(0xFFEAF4E9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    '100.0% Allocated',
                    style: TextStyle(
                      color: Color(0xFF155B35),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFDCE3E8)),
          const _InvestorTableHeader(),
          const Divider(height: 1, color: Color(0xFFDCE3E8)),
          for (var i = 0; i < allocations.length; i++) ...[
            _InvestorAllocationRow(allocation: allocations[i]),
            const Divider(height: 1, color: Color(0xFFDCE3E8)),
          ],
          _SettlementTotalRow(
            count: _investors.length,
            principal: _escrowPrincipal,
            netProfit: _investorProfit,
            totalPayout: _totalPayout,
          ),
        ],
      ),
    );
  }

  void _selectRevenuePreset(double amount) {
    final text = amount.toStringAsFixed(0);
    _revenueController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() => _selectedPreset = amount);
  }

  Future<void> _confirmSettlement(double revenue) async {
    if (_project == null || _revenue == null || revenue <= 0) {
      _message('Choose a project and enter a valid revenue amount.');
      return;
    }
    try {
      await Api.post('/admin/settlements', {
        'projectId': _project['id'],
        'netRevenue': revenue,
      });
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const AdminPayoutDistributionReceiptsScreen(),
        ),
      );
    } on ApiException catch (e) {
      _message(e.message);
    }
  }

  void _onAdminSectionSelected(AdminConsoleSection section) {
    if (section == AdminConsoleSection.kycQueue) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const AdminKycReviewQueueScreen(),
        ),
      );
      return;
    }
    if (section == AdminConsoleSection.projectApprovals) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const AdminProjectApprovalQueueScreen(),
        ),
      );
      return;
    }
    if (section == AdminConsoleSection.payouts) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const AdminPayoutDistributionReceiptsScreen(),
        ),
      );
    }
  }
}

class _SettlementSummaryBar extends StatelessWidget {
  const _SettlementSummaryBar({
    required this.farmer,
    required this.principal,
    required this.backers,
  });

  final String farmer;
  final String principal;
  final String backers;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 86,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDCE3E8)),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 25,
            child: Row(
              children: [
                const Icon(Icons.person_outline, size: 40),
                const SizedBox(width: 12),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Farm Lead',
                      style: TextStyle(
                        color: Color(0xFF5F6862),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      farmer,
                      style: const TextStyle(
                        color: Color(0xFF17201D),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            flex: 23,
            child: _SummaryValue(label: 'Escrow Principal', value: principal),
          ),
          Expanded(
            flex: 24,
            child: _SummaryValue(label: 'Active Backers', value: backers),
          ),
          Expanded(
            flex: 28,
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 220,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4E9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      color: Color(0xFF155B35),
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'Escrow funded',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Color(0xFF155B35),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF5F6862),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF17201D),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _RevenuePresetChip extends StatelessWidget {
  const _RevenuePresetChip({
    required this.amount,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final double amount;
  final String label;
  final bool selected;
  final ValueChanged<double> onTap;

  @override
  Widget build(BuildContext context) {
    final text = '\$${amount.toStringAsFixed(0)} ($label)';
    return InkWell(
      key: ValueKey('revenue-preset-${amount.toStringAsFixed(0)}'),
      onTap: () => onTap(amount),
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEAF4E9) : const Color(0xFFF0F2F0),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? const Color(0xFF155B35) : const Color(0xFF17201D),
            fontSize: 10,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _SettlementBreakdown extends StatelessWidget {
  const _SettlementBreakdown({
    required this.principal,
    required this.grossProfit,
    required this.platformFee,
    required this.farmerBonus,
    required this.netInvestorProfit,
    required this.roi,
  });

  final double principal;
  final double grossProfit;
  final double platformFee;
  final double farmerBonus;
  final double netInvestorProfit;
  final double roi;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 13),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF8),
        border: Border.all(color: const Color(0xFFDCE3E8)),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          _BreakdownRow(
            label: 'Investor Principal Return',
            value: _currency(principal),
          ),
          const SizedBox(height: 8),
          _BreakdownRow(
            label: 'Gross Harvest Profit',
            value: _currency(grossProfit),
          ),
          const SizedBox(height: 8),
          _BreakdownRow(
            label: 'Platform Fee (10% of profit)',
            value: '-${_currency(platformFee)}',
          ),
          const SizedBox(height: 8),
          _BreakdownRow(
            label: 'Farmer Bonus (10% of profit)',
            value: '-${_currency(farmerBonus)}',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: Color(0xFFDCE3E8)),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Net Investor Profit  ${_currency(netInvestorProfit)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF8B430A),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEE4),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  '${roi.toStringAsFixed(1)}% ROI',
                  style: const TextStyle(
                    color: Color(0xFF8B430A),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF5F6862), fontSize: 12),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF17201D),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _InvestorTableHeader extends StatelessWidget {
  const _InvestorTableHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      color: const Color(0xFFF4F7F5),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: const Row(
        children: [
          Expanded(flex: 30, child: _TableLabel('INVESTOR')),
          Expanded(flex: 18, child: _TableLabel('PRINCIPAL')),
          Expanded(flex: 15, child: _TableLabel('SHARE %')),
          Expanded(
            flex: 18,
            child: _TableLabel('PROFIT\nSHARE', alignRight: false),
          ),
          Expanded(
            flex: 21,
            child: _TableLabel('TOTAL\nPAYOUT', alignRight: true),
          ),
        ],
      ),
    );
  }
}

class _TableLabel extends StatelessWidget {
  const _TableLabel(this.label, {this.alignRight = false});

  final String label;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      textAlign: alignRight ? TextAlign.right : TextAlign.left,
      style: const TextStyle(
        color: Color(0xFF59645D),
        fontSize: 10,
        height: 1.7,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.15,
      ),
    );
  }
}

class _SettlementInvestor {
  const _SettlementInvestor({
    required this.name,
    required this.initials,
    required this.principal,
    required this.share,
    required this.channel,
    this.useReferencePhoto = false,
  });

  final String name;
  final String initials;
  final double principal;
  final double share;
  final String channel;
  final bool useReferencePhoto;
}

class _InvestorAllocation {
  const _InvestorAllocation({required this.investor, required this.profit});

  final _SettlementInvestor investor;
  final double profit;

  double get totalPayout => investor.principal + profit;
}

class _InvestorAllocationRow extends StatelessWidget {
  const _InvestorAllocationRow({required this.allocation});

  final _InvestorAllocation allocation;

  @override
  Widget build(BuildContext context) {
    final investor = allocation.investor;
    return SizedBox(
      height: 94,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              flex: 30,
              child: Row(
                children: [
                  _InvestorAvatar(investor: investor),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          investor.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF17201D),
                            fontSize: 11,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          investor.channel,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF5F6862),
                            fontSize: 10,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 18,
              child: Text(
                _currency(investor.principal),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF17201D), fontSize: 11),
              ),
            ),
            Expanded(
              flex: 15,
              child: Text(
                '${(investor.share * 100).toStringAsFixed(1)}%',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF5F6862), fontSize: 11),
              ),
            ),
            Expanded(
              flex: 18,
              child: Text(
                '+${_currency(allocation.profit)}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF8B430A),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              flex: 21,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _currency(allocation.totalPayout),
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: Color(0xFF155B35),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InvestorAvatar extends StatelessWidget {
  const _InvestorAvatar({required this.investor});

  final _SettlementInvestor investor;

  @override
  Widget build(BuildContext context) {
    if (investor.useReferencePhoto) {
      return ClipOval(
        child: _HarvestScreenshotCrop(
          x: 716,
          y: 420,
          cropWidth: 31,
          cropHeight: 32,
          width: 30,
          height: 30,
        ),
      );
    }
    return CircleAvatar(
      radius: 15,
      backgroundColor: const Color(0xFFEAF4E9),
      child: Text(
        investor.initials,
        style: const TextStyle(
          color: Color(0xFF155B35),
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SettlementTotalRow extends StatelessWidget {
  const _SettlementTotalRow({
    required this.count,
    required this.principal,
    required this.netProfit,
    required this.totalPayout,
  });

  final int count;
  final double principal;
  final double netProfit;
  final double totalPayout;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      color: const Color(0xFFF4F7F5),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            flex: 30,
            child: Text(
              'Total ($count Investors)',
              style: TextStyle(
                color: Color(0xFF17201D),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            flex: 18,
            child: Text(
              _currency(principal),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF17201D),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Expanded(
            flex: 15,
            child: Text(
              '100.0%',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF17201D),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            flex: 18,
            child: Text(
              _currency(netProfit),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF8B430A),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            flex: 21,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _currency(totalPayout),
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: Color(0xFF155B35),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HarvestScreenshotCrop extends StatelessWidget {
  const _HarvestScreenshotCrop({
    required this.x,
    required this.y,
    required this.cropWidth,
    required this.cropHeight,
    required this.width,
    required this.height,
  });

  final double x;
  final double y;
  final double cropWidth;
  final double cropHeight;
  final double width;
  final double height;

  static const _source = 'lib/assets/harvest settlement calculator screen.png';
  static const _sourceWidth = 1280.0;
  static const _sourceHeight = 1093.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cropDisplayWidth = width.isFinite ? width : constraints.maxWidth;
        final cropDisplayHeight = height.isFinite
            ? height
            : constraints.maxHeight;
        final scale = cropDisplayWidth / cropWidth;
        return ClipRect(
          child: SizedBox(
            width: cropDisplayWidth,
            height: cropDisplayHeight,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  left: -x * scale,
                  top: -y * scale,
                  width: _sourceWidth * scale,
                  height: _sourceHeight * scale,
                  child: Image.asset(
                    _source,
                    fit: BoxFit.fill,
                    errorBuilder: (context, error, stackTrace) =>
                        const ColoredBox(color: Color(0xFF4B7543)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

String _currency(double value) {
  final parts = value.toStringAsFixed(2).split('.');
  final integer = parts.first;
  final groups = <String>[];
  for (var end = integer.length; end > 0;) {
    final start = end > 3 ? end - 3 : 0;
    groups.insert(0, integer.substring(start, end));
    end = start;
  }
  return '\$${groups.join(',')}.${parts.last}';
}
