import 'package:material_ui/material_ui.dart';

import '../api_service.dart';
import 'admin_console_sidebar.dart';
import 'admin_harvest_settlement_calculator.dart';
import 'admin_kyc_review_queue.dart';
import 'admin_project_approval_queue.dart';

class AdminPayoutDistributionReceiptsScreen extends StatefulWidget {
  const AdminPayoutDistributionReceiptsScreen({super.key});

  @override
  State<AdminPayoutDistributionReceiptsScreen> createState() =>
      _AdminPayoutDistributionReceiptsScreenState();
}

class _AdminPayoutDistributionReceiptsScreenState
    extends State<AdminPayoutDistributionReceiptsScreen> {
  List<_PayoutRecipient> _recipients = [];
  dynamic _batch;
  String _selectedId = '';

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
      final batches = await Api.get('/admin/settlements') as List;
      if (batches.isEmpty) return;
      final batch = batches.first; // newest settlement
      final rows =
          await Api.get('/admin/settlements/${batch['id']}/payouts') as List;
      if (!mounted) return;
      setState(() {
        _batch = batch;
        _recipients = rows.map((r) {
          final name = '${r['full_name']}';
          final status = '${r['status']}';
          return _PayoutRecipient(
            id: '${r['id']}',
            name: name,
            initials: name
                .split(' ')
                .where((w) => w.isNotEmpty)
                .take(2)
                .map((w) => w[0].toUpperCase())
                .join(),
            principal: double.parse('${r['principal']}'),
            profit: double.parse('${r['profit']}'),
            channel: switch ('${r['channel']}') {
              'mtn_momo' => 'MTN MoMo',
              'orange_money' => 'Orange Money',
              _ => 'In-App Wallet',
            },
            status: status == 'credited' ? 'Credited' : 'Pending',
            receiptId: '${r['receipt_no']}',
            creditedAt: '${r['credited_at'] ?? 'Not yet paid'}',
          );
        }).toList();
        if (!_recipients.any((r) => r.id == _selectedId) &&
            _recipients.isNotEmpty) {
          _selectedId = _recipients.first.id;
        }
      });
    } on ApiException catch (e) {
      _message(e.message);
    }
  }

  Widget _receiptOrEmpty() {
    final recipient = _selectedRecipient;
    if (recipient == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('No settlement yet.'),
      );
    }
    return _buildReceiptPanel(recipient);
  }

  _PayoutFilter _filter = _PayoutFilter.all;

  _PayoutRecipient? get _selectedRecipient {
    for (final recipient in _recipients) {
      if (recipient.id == _selectedId) return recipient;
    }
    return null;
  }

  List<_PayoutRecipient> get _visibleRecipients => _recipients.where((item) {
    return switch (_filter) {
      _PayoutFilter.all => true,
      _PayoutFilter.credited => item.status == 'Credited',
      _PayoutFilter.pending => item.status == 'Pending',
    };
  }).toList();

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
                selectedSection: AdminConsoleSection.payouts,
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
          _buildMetrics(narrow),
          const SizedBox(height: 24),
          if (narrow)
            Column(
              children: [
                _buildLedger(),
                const SizedBox(height: 20),
                _receiptOrEmpty(),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 66, child: _buildLedger()),
                const SizedBox(width: 24),
                Expanded(flex: 32, child: _receiptOrEmpty()),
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
          'Payout Distribution & Receipts',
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
          'Execute batch settlement payouts to investor wallets and download verifiable disbursement receipts.',
          style: TextStyle(color: Color(0xFF5F6862), fontSize: 13, height: 1.5),
        ),
      ],
    );

    final actions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          key: const ValueKey('download-batch-audit'),
          onPressed: _downloadAuditCsv,
          icon: const Icon(Icons.download, size: 16),
          label: const Text('Batch Audit CSV'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF17201D),
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFFDCE3E8)),
            minimumSize: const Size(180, 42),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          key: const ValueKey('execute-batch-payout'),
          onPressed: _executeBatchPayout,
          icon: const Icon(Icons.send_outlined, size: 16),
          label: const Text('Execute Batch Payout'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF155B35),
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(220, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );

    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [heading, const SizedBox(height: 16), actions],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: heading),
        const SizedBox(width: 24),
        SizedBox(width: 226, child: actions),
      ],
    );
  }

  Widget _buildMetrics(bool narrow) {
    final principal = _recipients.fold(0.0, (sum, r) => sum + r.principal);
    final profit = _recipients.fold(0.0, (sum, r) => sum + r.profit);
    final paid = _recipients.where((r) => r.status == 'Credited').length;
    final metrics = [
      _PayoutMetric(
        title: 'Batch #${_batch?['batch_no'] ?? '-'}',
        value: _currency(principal + profit),
        footer: '${_batch?['title'] ?? 'No settlement'}',
      ),
      _PayoutMetric(
        title: 'Principal Returned',
        value: _currency(principal),
        footer: 'Escrow',
        footerColor: const Color(0xFF155B35),
      ),
      _PayoutMetric(
        title: 'Net Investor Profit',
        value: _currency(profit),
        footer: principal == 0
            ? '-'
            : '${(profit / principal * 100).toStringAsFixed(1)}% Realized ROI',
        valueColor: const Color(0xFF8B430A),
        footerColor: const Color(0xFF8B430A),
      ),
      _PayoutMetric(
        title: 'Disbursement Status',
        value: '$paid / ${_recipients.length}',
        footer: '${_recipients.length - paid} Pending Payouts',
        footerColor: const Color(0xFF8B430A),
      ),
    ];

    if (narrow) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < metrics.length; i++) ...[
              SizedBox(
                width: 220,
                child: _PayoutMetricCard(metric: metrics[i]),
              ),
              if (i != metrics.length - 1) const SizedBox(width: 14),
            ],
          ],
        ),
      );
    }
    return Row(
      children: [
        for (var i = 0; i < metrics.length; i++) ...[
          Expanded(child: _PayoutMetricCard(metric: metrics[i])),
          if (i != metrics.length - 1) const SizedBox(width: 16),
        ],
      ],
    );
  }

  Widget _buildLedger() {
    final recipients = _visibleRecipients;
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
            padding: const EdgeInsets.fromLTRB(20, 15, 18, 14),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Investor Disbursement Ledger',
                    style: TextStyle(
                      color: Color(0xFF17201D),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _PayoutFilterControl(selected: _filter, onSelected: _setFilter),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFDCE3E8)),
          const _PayoutLedgerHeader(),
          const Divider(height: 1, color: Color(0xFFDCE3E8)),
          if (recipients.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No payouts in this status.',
                style: TextStyle(color: Color(0xFF5F6862), fontSize: 13),
              ),
            )
          else
            for (var i = 0; i < recipients.length; i++) ...[
              _PayoutLedgerRow(
                recipient: recipients[i],
                selected: recipients[i].id == _selectedId,
                onSelect: () => setState(() => _selectedId = recipients[i].id),
              ),
              if (i != recipients.length - 1)
                const Divider(height: 1, color: Color(0xFFDCE3E8)),
            ],
        ],
      ),
    );
  }

  Widget _buildReceiptPanel(_PayoutRecipient recipient) {
    final credited = recipient.status == 'Credited';
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDCE3E8)),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F4F1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.monetization_on,
                  size: 18,
                  color: Color(0xFFE18400),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Payout Receipt',
                      style: TextStyle(
                        color: Color(0xFF17201D),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      recipient.receiptId,
                      style: const TextStyle(
                        color: Color(0xFF5F6862),
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              _PayoutStatusBadge(status: recipient.status),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 15),
            child: Divider(height: 1, color: Color(0xFFDCE3E8)),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 15, 15, 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAF8),
              border: Border.all(color: const Color(0xFFDCE3E8)),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              children: [
                _ReceiptDetailRow(label: 'Recipient', value: recipient.name),
                const SizedBox(height: 13),
                _ReceiptDetailRow(
                  label: 'Settlement Cycle',
                  value: '${_batch?['title'] ?? '-'}',
                ),
                const SizedBox(height: 13),
                _ReceiptDetailRow(
                  label: 'Payout Channel',
                  value: recipient.channel,
                ),
                const SizedBox(height: 13),
                _ReceiptDetailRow(
                  label: 'Timestamp',
                  value: recipient.creditedAt,
                  monospace: true,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 11),
                  child: Divider(height: 1, color: Color(0xFFDCE3E8)),
                ),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Total Disbursed',
                        style: TextStyle(
                          color: Color(0xFF17201D),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      _currency(recipient.totalPayout),
                      style: const TextStyle(
                        color: Color(0xFF155B35),
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              key: const ValueKey('download-payout-receipt'),
              onPressed: credited ? _downloadReceipt : null,
              icon: const Icon(Icons.download, size: 16),
              label: const Text(
                'Download Receipt PDF',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF155B35),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFCBD3CE),
                disabledForegroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          if (!credited) ...[
            const SizedBox(height: 9),
            const Text(
              'A receipt will be available after this payout is credited.',
              style: TextStyle(
                color: Color(0xFF8B430A),
                fontSize: 10,
                height: 1.3,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _setFilter(_PayoutFilter filter) {
    setState(() {
      _filter = filter;
      final matches = _visibleRecipients;
      if (matches.isNotEmpty) _selectedId = matches.first.id;
    });
  }

  void _downloadAuditCsv() {
    _showDemoMessage('Batch audit CSV export is not connected yet.');
  }

  void _downloadReceipt() {
    _showDemoMessage('Receipt PDF export is not connected yet.');
  }

  Future<void> _executeBatchPayout() async {
    if (_batch == null) {
      _message('There is no settlement to pay out.');
      return;
    }
    try {
      final data = await Api.post('/admin/settlements/${_batch['id']}/execute');
      _message('${data['message']} (simulated)');
      await _load();
    } on ApiException catch (e) {
      _message(e.message);
    }
  }

  void _showDemoMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
    if (section == AdminConsoleSection.harvestSettlements) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const AdminHarvestSettlementCalculatorScreen(),
        ),
      );
    }
  }
}

class _PayoutMetric {
  const _PayoutMetric({
    required this.title,
    required this.value,
    required this.footer,
    this.valueColor = const Color(0xFF17201D),
    this.footerColor = const Color(0xFF5F6862),
  });

  final String title;
  final String value;
  final String footer;
  final Color valueColor;
  final Color footerColor;
}

class _PayoutMetricCard extends StatelessWidget {
  const _PayoutMetricCard({required this.metric});

  final _PayoutMetric metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      padding: const EdgeInsets.fromLTRB(16, 15, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDCE3E8)),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            metric.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF5F6862),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              metric.value,
              style: TextStyle(
                color: metric.valueColor,
                fontSize: 29,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            metric.footer,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: metric.footerColor,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

enum _PayoutFilter { all, credited, pending }

class _PayoutFilterControl extends StatelessWidget {
  const _PayoutFilterControl({
    required this.selected,
    required this.onSelected,
  });

  final _PayoutFilter selected;
  final ValueChanged<_PayoutFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF8),
        border: Border.all(color: const Color(0xFFDCE3E8)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PayoutFilterButton(
            label: 'All (24)',
            selected: selected == _PayoutFilter.all,
            onTap: () => onSelected(_PayoutFilter.all),
          ),
          _PayoutFilterButton(
            label: 'Credited',
            selected: selected == _PayoutFilter.credited,
            onTap: () => onSelected(_PayoutFilter.credited),
          ),
          _PayoutFilterButton(
            label: 'Pending',
            selected: selected == _PayoutFilter.pending,
            onTap: () => onSelected(_PayoutFilter.pending),
          ),
        ],
      ),
    );
  }
}

class _PayoutFilterButton extends StatelessWidget {
  const _PayoutFilterButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 32),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        backgroundColor: selected
            ? const Color(0xFF155B35)
            : Colors.transparent,
        foregroundColor: selected ? Colors.white : const Color(0xFF4E5B53),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _PayoutLedgerHeader extends StatelessWidget {
  const _PayoutLedgerHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      color: const Color(0xFFF4F7F5),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: const Row(
        children: [
          Expanded(flex: 30, child: _PayoutColumnLabel('INVESTOR')),
          Expanded(flex: 22, child: _PayoutColumnLabel('CHANNEL')),
          Expanded(
            flex: 20,
            child: _PayoutColumnLabel('TOTAL\nPAYOUT', alignRight: true),
          ),
          Expanded(flex: 17, child: _PayoutColumnLabel('STATUS')),
          Expanded(
            flex: 19,
            child: _PayoutColumnLabel('RECEIPT', alignRight: true),
          ),
        ],
      ),
    );
  }
}

class _PayoutColumnLabel extends StatelessWidget {
  const _PayoutColumnLabel(this.label, {this.alignRight = false});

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

class _PayoutLedgerRow extends StatelessWidget {
  const _PayoutLedgerRow({
    required this.recipient,
    required this.selected,
    required this.onSelect,
  });

  final _PayoutRecipient recipient;
  final bool selected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final credited = recipient.status == 'Credited';
    return Material(
      color: selected ? const Color(0xFFF8FAF8) : Colors.white,
      child: InkWell(
        onTap: onSelect,
        child: SizedBox(
          height: 116,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  flex: 30,
                  child: Row(
                    children: [
                      _RecipientAvatar(recipient: recipient),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              recipient.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF17201D),
                                fontSize: 12,
                                height: 1.25,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${_currency(recipient.principal)}\nprincipal +\n${_currency(recipient.profit)} profit',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF5F6862),
                                fontSize: 10,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 22,
                  child: Text(
                    recipient.channel,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF17201D),
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ),
                Expanded(
                  flex: 20,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _currency(recipient.totalPayout),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: Color(0xFF17201D),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 17,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _PayoutStatusBadge(status: recipient.status),
                  ),
                ),
                Expanded(
                  flex: 19,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: onSelect,
                      icon: Icon(
                        credited ? Icons.receipt_long_outlined : Icons.schedule,
                        size: 13,
                      ),
                      label: Text(credited ? 'Receipt' : 'Queued'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: credited
                            ? const Color(0xFF155B35)
                            : const Color(0xFF5F6862),
                        side: const BorderSide(color: Color(0xFFDCE3E8)),
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PayoutStatusBadge extends StatelessWidget {
  const _PayoutStatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final credited = status == 'Credited';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: credited ? const Color(0xFFEAF4E9) : const Color(0xFFFFEEE4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: credited ? const Color(0xFF155B35) : const Color(0xFF8B430A),
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _RecipientAvatar extends StatelessWidget {
  const _RecipientAvatar({required this.recipient});

  final _PayoutRecipient recipient;

  @override
  Widget build(BuildContext context) {
    if (recipient.useReferencePhoto) {
      return ClipOval(
        child: _PayoutScreenshotCrop(
          x: 306,
          y: 480,
          cropWidth: 36,
          cropHeight: 36,
          width: 36,
          height: 36,
        ),
      );
    }
    return CircleAvatar(
      radius: 18,
      backgroundColor: recipient.status == 'Pending'
          ? const Color(0xFFFFEEE4)
          : const Color(0xFFEAF4E9),
      child: Text(
        recipient.initials,
        style: TextStyle(
          color: recipient.status == 'Pending'
              ? const Color(0xFF8B430A)
              : const Color(0xFF155B35),
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ReceiptDetailRow extends StatelessWidget {
  const _ReceiptDetailRow({
    required this.label,
    required this.value,
    this.monospace = false,
  });

  final String label;
  final String value;
  final bool monospace;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF5F6862), fontSize: 11),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 6,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: const Color(0xFF17201D),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              fontFamily: monospace ? 'monospace' : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _PayoutRecipient {
  const _PayoutRecipient({
    required this.id,
    required this.name,
    required this.initials,
    required this.principal,
    required this.profit,
    required this.channel,
    required this.status,
    required this.receiptId,
    this.creditedAt = '',
    this.useReferencePhoto = false,
  });

  final String id;
  final String name;
  final String initials;
  final double principal;
  final double profit;
  final String channel;
  final String status;
  final String receiptId;
  final String creditedAt;
  final bool useReferencePhoto;

  double get totalPayout => principal + profit;
}

class _PayoutScreenshotCrop extends StatelessWidget {
  const _PayoutScreenshotCrop({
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

  static const _source = 'lib/assets/payout distribution receipts screen.png';
  static const _sourceWidth = 1280.0;
  static const _sourceHeight = 1024.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final displayWidth = width.isFinite ? width : constraints.maxWidth;
        final displayHeight = height.isFinite ? height : constraints.maxHeight;
        final scale = displayWidth / cropWidth;
        return ClipRect(
          child: SizedBox(
            width: displayWidth,
            height: displayHeight,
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

String _currency(double amount) {
  final parts = amount.toStringAsFixed(2).split('.');
  final integer = parts.first;
  final groups = <String>[];
  for (var end = integer.length; end > 0;) {
    final start = end > 3 ? end - 3 : 0;
    groups.insert(0, integer.substring(start, end));
    end = start;
  }
  return '\$${groups.join(',')}.${parts.last}';
}
