import 'package:material_ui/material_ui.dart';

import 'admin_console_sidebar.dart';
import 'admin_harvest_settlement_calculator.dart';
import 'admin_payout_distribution_receipts.dart';
import 'admin_project_approval_queue.dart';

class AdminKycReviewQueueScreen extends StatefulWidget {
  const AdminKycReviewQueueScreen({super.key});

  @override
  State<AdminKycReviewQueueScreen> createState() =>
      _AdminKycReviewQueueScreenState();
}

class _AdminKycReviewQueueScreenState extends State<AdminKycReviewQueueScreen> {
  final _searchController = TextEditingController();
  final _noteController = TextEditingController();
  final List<_KycApplicant> _applications = List.of(_initialApplications);
  String _search = '';
  String _selectedId = 'samuel';
  bool _showAll = false;

  List<_KycApplicant> get _visibleApplications {
    final query = _search.trim().toLowerCase();
    return _applications.where((application) {
      final isInQueue =
          _showAll ||
          application.status == 'Pending' ||
          application.status == 'Flagged';
      final matchesQuery =
          query.isEmpty ||
          application.name.toLowerCase().contains(query) ||
          application.documentId.toLowerCase().contains(query) ||
          application.region.toLowerCase().contains(query);
      return isInQueue && matchesQuery;
    }).toList();
  }

  _KycApplicant get _selectedApplication {
    for (final application in _applications) {
      if (application.id == _selectedId) return application;
    }
    return _applications.first;
  }

  int get _pendingCount => _applications
      .where(
        (application) =>
            application.status == 'Pending' || application.status == 'Flagged',
      )
      .length;

  @override
  void dispose() {
    _searchController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compactSidebar = constraints.maxWidth < 700;
          return Row(
            children: [
              AdminConsoleSidebar(
                compact: compactSidebar,
                selectedSection: AdminConsoleSection.kycQueue,
                onSelected: _onAdminSectionSelected,
              ),
              Expanded(
                child: _buildDashboard(
                  constraints.maxWidth - (compactSidebar ? 72 : 256),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _onAdminSectionSelected(AdminConsoleSection section) {
    if (section == AdminConsoleSection.payouts) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const AdminPayoutDistributionReceiptsScreen(),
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
    if (section != AdminConsoleSection.kycQueue) {
      final label = switch (section) {
        AdminConsoleSection.harvestSettlements => 'Harvest Settlements',
        AdminConsoleSection.payouts => 'Payouts',
        _ => 'KYC Queue',
      };
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$label is not available yet.')));
    }
  }

  Widget _buildDashboard(double width) {
    final narrow = width < 850;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(narrow ? 18 : 32, 30, narrow ? 18 : 32, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(narrow),
          const SizedBox(height: 24),
          _buildMetrics(narrow),
          const SizedBox(height: 24),
          if (narrow)
            Column(
              children: [
                _buildQueueTable(),
                const SizedBox(height: 20),
                _buildReviewPanel(_selectedApplication),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 60, child: _buildQueueTable()),
                const SizedBox(width: 24),
                Expanded(
                  flex: 42,
                  child: _buildReviewPanel(_selectedApplication),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPageHeader(bool narrow) {
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'Admin KYC Review Queue',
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
          'Verify farmer government IDs and live selfie liveness before unlocking project creation.',
          style: TextStyle(color: Color(0xFF5F6862), fontSize: 13, height: 1.5),
        ),
      ],
    );

    final tools = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 40,
          child: TextField(
            key: const ValueKey('admin-kyc-search'),
            controller: _searchController,
            onChanged: (value) => setState(() => _search = value),
            style: const TextStyle(fontSize: 13, color: Color(0xFF17201D)),
            decoration: InputDecoration(
              hintText: 'Search farmer or ID...',
              hintStyle: const TextStyle(
                color: Color(0xFF69736D),
                fontSize: 13,
              ),
              prefixIcon: const Icon(
                Icons.search,
                size: 19,
                color: Color(0xFF5F6862),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 9),
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFDCE3E8)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF155B35)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFDCE3E8)),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            children: [
              Expanded(
                child: _QueueFilterButton(
                  label: 'Pending ($_pendingCount)',
                  selected: !_showAll,
                  onTap: () => setState(() => _showAll = false),
                ),
              ),
              Expanded(
                child: _QueueFilterButton(
                  label: 'All (${_applications.length})',
                  selected: _showAll,
                  onTap: () => setState(() => _showAll = true),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [heading, const SizedBox(height: 18), tools],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: heading),
        const SizedBox(width: 24),
        SizedBox(width: 270, child: tools),
      ],
    );
  }

  Widget _buildMetrics(bool narrow) {
    final metrics = [
      _QueueMetric(
        title: 'Pending Verifications',
        value: _pendingCount.toString(),
        badge: 'SLA < 2h',
        badgeColor: Color(0xFFFFEEE4),
        badgeTextColor: Color(0xFF8B430A),
      ),
      _QueueMetric(
        title: 'Avg. Review Time',
        value: '14m',
        badge: '-18% wk',
        badgeColor: Color(0xFFEAF4E9),
        badgeTextColor: Color(0xFF155B35),
      ),
      _QueueMetric(
        title: 'Approval Rate (30d)',
        value: '91.4%',
        sideText: '128 / 140',
      ),
      _QueueMetric(
        title: 'Flagged Mismatches',
        value: '1',
        badge: 'Needs Eye',
        badgeColor: Color(0xFFFDECEC),
        badgeTextColor: Color(0xFFB61618),
      ),
    ];

    if (narrow) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < metrics.length; i++) ...[
              SizedBox(width: 220, child: _MetricCard(metric: metrics[i])),
              if (i != metrics.length - 1) const SizedBox(width: 14),
            ],
          ],
        ),
      );
    }
    return Row(
      children: [
        for (var i = 0; i < metrics.length; i++) ...[
          Expanded(child: _MetricCard(metric: metrics[i])),
          if (i != metrics.length - 1) const SizedBox(width: 16),
        ],
      ],
    );
  }

  Widget _buildQueueTable() {
    final applications = _visibleApplications;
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
            padding: const EdgeInsets.fromLTRB(20, 17, 18, 16),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Pending Farmer Queue',
                    style: TextStyle(
                      color: Color(0xFF17201D),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  'Select a row to inspect documents',
                  style: TextStyle(
                    color: const Color(0xFF5F6862),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFDCE3E8)),
          _QueueTableHeader(),
          const Divider(height: 1, color: Color(0xFFDCE3E8)),
          if (applications.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No applications match your search.',
                style: TextStyle(color: Color(0xFF5F6862), fontSize: 13),
              ),
            )
          else
            for (var i = 0; i < applications.length; i++) ...[
              _QueueApplicantRow(
                application: applications[i],
                selected: applications[i].id == _selectedId,
                onTap: () => setState(() => _selectedId = applications[i].id),
              ),
              if (i != applications.length - 1)
                const Divider(height: 1, color: Color(0xFFDCE3E8)),
            ],
        ],
      ),
    );
  }

  Widget _buildReviewPanel(_KycApplicant application) {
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
              _ApplicantAvatar(
                initials: application.initials,
                size: 46,
                useReferencePhoto: application.id == 'samuel',
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF17201D),
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      application.phone,
                      style: const TextStyle(
                        color: Color(0xFF5F6862),
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      'Submitted ${application.submitted}',
                      style: const TextStyle(
                        color: Color(0xFF5F6862),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _StatusBadge(status: application.status, compact: true),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFDCE3E8)),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _GovernmentIdPreview(application: application)),
              const SizedBox(width: 16),
              Expanded(child: _SelfiePreview(application: application)),
            ],
          ),
          const SizedBox(height: 20),
          const _AutomatedChecksPanel(),
          const SizedBox(height: 20),
          const Text(
            'Reviewer Note (Optional)',
            style: TextStyle(
              color: Color(0xFF17201D),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 7),
          TextField(
            controller: _noteController,
            minLines: 2,
            maxLines: 2,
            style: const TextStyle(color: Color(0xFF17201D), fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Add internal audit note or rejection reason...',
              hintStyle: const TextStyle(
                color: Color(0xFF69736D),
                fontSize: 12,
              ),
              contentPadding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFDCE3E8)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF155B35)),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _ReviewActionButton(
                  label: 'Reject',
                  icon: Icons.close,
                  backgroundColor: const Color(0xFFBF1719),
                  onPressed: () =>
                      _setApplicationStatus(application, 'Rejected'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ReviewActionButton(
                  label: 'Approve',
                  icon: Icons.check,
                  backgroundColor: const Color(0xFF155B35),
                  onPressed: () =>
                      _setApplicationStatus(application, 'Approved'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _setApplicationStatus(_KycApplicant application, String status) {
    final index = _applications.indexWhere((item) => item.id == application.id);
    if (index == -1) return;
    setState(() {
      _applications[index] = application.copyWith(status: status);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${application.name} marked $status.')),
    );
  }
}

class _QueueFilterButton extends StatelessWidget {
  const _QueueFilterButton({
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
        padding: const EdgeInsets.symmetric(horizontal: 12),
        backgroundColor: selected ? const Color(0xFF155B35) : Colors.white,
        foregroundColor: selected ? Colors.white : const Color(0xFF4E5B53),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _QueueMetric {
  const _QueueMetric({
    required this.title,
    required this.value,
    this.badge,
    this.badgeColor,
    this.badgeTextColor,
    this.sideText,
  });

  final String title;
  final String value;
  final String? badge;
  final Color? badgeColor;
  final Color? badgeTextColor;
  final String? sideText;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});

  final _QueueMetric metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 94,
      padding: const EdgeInsets.fromLTRB(16, 15, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFDCE3E8)),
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
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    metric.value,
                    style: const TextStyle(
                      color: Color(0xFF17201D),
                      fontSize: 28,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (metric.badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: metric.badgeColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    metric.badge!,
                    style: TextStyle(
                      color: metric.badgeTextColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (metric.sideText != null)
                Text(
                  metric.sideText!,
                  style: const TextStyle(
                    color: Color(0xFF5F6862),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QueueTableHeader extends StatelessWidget {
  const _QueueTableHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      color: const Color(0xFFF4F7F5),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: const Row(
        children: [
          Expanded(flex: 30, child: _ColumnLabel('FARMER')),
          Expanded(flex: 22, child: _ColumnLabel('DOCUMENT')),
          Expanded(flex: 17, child: _ColumnLabel('FACE\nMATCH')),
          Expanded(flex: 19, child: _ColumnLabel('STATUS')),
          Expanded(
            flex: 16,
            child: Align(
              alignment: Alignment.centerRight,
              child: _ColumnLabel('ACTION'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColumnLabel extends StatelessWidget {
  const _ColumnLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF59645D),
        fontSize: 10,
        height: 1.7,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    );
  }
}

class _QueueApplicantRow extends StatelessWidget {
  const _QueueApplicantRow({
    required this.application,
    required this.selected,
    required this.onTap,
  });

  final _KycApplicant application;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final faceScore = double.tryParse(application.faceMatch) ?? 0;
    return Material(
      color: selected ? const Color(0xFFF4F8F3) : Colors.white,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 100,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  flex: 30,
                  child: Row(
                    children: [
                      _ApplicantAvatar(
                        initials: application.initials,
                        size: 36,
                        useReferencePhoto: application.id == 'samuel',
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              application.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF17201D),
                                fontSize: 13,
                                height: 1.25,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              application.region,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF5F6862),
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
                Expanded(
                  flex: 22,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          application.documentType,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF17201D),
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          application.documentId,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF5F6862),
                            fontSize: 11,
                            height: 1.35,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 17,
                  child: Text(
                    '${application.faceMatch}%',
                    style: TextStyle(
                      color: faceScore < 75
                          ? const Color(0xFFB61618)
                          : const Color(0xFF155B35),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  flex: 19,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _StatusBadge(status: application.status),
                  ),
                ),
                Expanded(
                  flex: 16,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      selected ? 'Inspecting' : 'Inspect',
                      style: TextStyle(
                        color: selected
                            ? const Color(0xFF155B35)
                            : const Color(0xFF4E5B53),
                        fontSize: 11,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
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

class _ApplicantAvatar extends StatelessWidget {
  const _ApplicantAvatar({
    required this.initials,
    required this.size,
    this.useReferencePhoto = false,
  });

  final String initials;
  final double size;
  final bool useReferencePhoto;

  @override
  Widget build(BuildContext context) {
    if (useReferencePhoto) {
      return ClipOval(
        child: _AdminScreenshotCrop(
          x: 884,
          y: 294,
          cropWidth: 42,
          cropHeight: 44,
          width: size,
          height: size,
        ),
      );
    }
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: initials == 'CM'
          ? const Color(0xFFFDECEC)
          : const Color(0xFFEAF4E9),
      child: Text(
        initials,
        style: TextStyle(
          color: initials == 'CM'
              ? const Color(0xFFB61618)
              : const Color(0xFF155B35),
          fontSize: size * 0.32,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, this.compact = false});

  final String status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      'Approved' => (const Color(0xFFEAF4E9), const Color(0xFF155B35)),
      'Rejected' ||
      'Flagged' => (const Color(0xFFFDECEC), const Color(0xFFB61618)),
      _ => (const Color(0xFFFFEEE4), const Color(0xFF8B430A)),
    };
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 11 : 10,
        vertical: compact ? 6 : 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        status == 'Pending Review' ? 'Pending' : status,
        style: TextStyle(
          color: foreground,
          fontSize: compact ? 11 : 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _GovernmentIdPreview extends StatelessWidget {
  const _GovernmentIdPreview({required this.application});

  final _KycApplicant application;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 294,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF8),
        border: Border.all(color: const Color(0xFFDCE3E8)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Text(
                  'GOVERNMENT\nID',
                  style: TextStyle(
                    color: Color(0xFF5F6862),
                    fontSize: 10,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Text(
                'Front &\nBack',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Color(0xFF155B35),
                  fontSize: 10,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFDCE3E8)),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          'REPUBLIQUE\nDU CAMEROUN',
                          style: TextStyle(
                            color: Color(0xFF155B35),
                            fontSize: 9,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.badge_outlined,
                        color: Color(0xFF155B35),
                        size: 15,
                      ),
                    ],
                  ),
                  const Divider(height: 12, color: Color(0xFFDCE3E8)),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (application.id == 'samuel')
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: _AdminScreenshotCrop(
                              x: 909,
                              y: 526,
                              cropWidth: 50,
                              cropHeight: 56,
                              width: 39,
                              height: 48,
                            ),
                          )
                        else
                          Container(
                            width: 39,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF4E9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              application.initials,
                              style: const TextStyle(
                                color: Color(0xFF155B35),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                application.idName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF17201D),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'DOB:\n${application.dateOfBirth}',
                                style: const TextStyle(
                                  color: Color(0xFF5F6862),
                                  fontSize: 9,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                application.documentId,
                                style: const TextStyle(
                                  color: Color(0xFF17201D),
                                  fontSize: 9,
                                  height: 1.25,
                                  fontFamily: 'monospace',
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
            ),
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              style: const TextStyle(color: Color(0xFF5F6862), fontSize: 10),
              children: [
                const TextSpan(text: 'OCR Confidence: '),
                TextSpan(
                  text: application.ocrConfidence,
                  style: const TextStyle(
                    color: Color(0xFF17201D),
                    fontWeight: FontWeight.w700,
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

class _SelfiePreview extends StatelessWidget {
  const _SelfiePreview({required this.application});

  final _KycApplicant application;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 294,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF8),
        border: Border.all(color: const Color(0xFFDCE3E8)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'LIVE\nSELFIE',
                  style: TextStyle(
                    color: Color(0xFF5F6862),
                    fontSize: 10,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4E9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${application.faceMatch}% Match',
                  style: const TextStyle(
                    color: Color(0xFF155B35),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: application.id == 'samuel'
                  ? const _AdminScreenshotCrop(
                      x: 1076,
                      y: 443,
                      cropWidth: 144,
                      cropHeight: 103,
                      width: double.infinity,
                      height: double.infinity,
                    )
                  : Container(
                      width: double.infinity,
                      color: const Color(0xFFEAF4E9),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.person,
                        size: 52,
                        color: const Color(0x8C155B35),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Liveness Check:',
            style: TextStyle(color: Color(0xFF5F6862), fontSize: 10),
          ),
          Text(
            application.liveness,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF155B35),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AutomatedChecksPanel extends StatelessWidget {
  const _AutomatedChecksPanel();

  static const _checks = [
    'ID Expiry Valid (2031)',
    'No Duplicate Accounts',
    'Phone OTP Verified',
    'MoMo Name Match',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF8),
        border: Border.all(color: const Color(0xFFDCE3E8)),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Automated Checks',
            style: TextStyle(
              color: Color(0xFF17201D),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          for (var row = 0; row < 2; row++) ...[
            if (row > 0) const SizedBox(height: 9),
            Row(
              children: [
                Expanded(child: _AutomatedCheck(label: _checks[row * 2])),
                Expanded(child: _AutomatedCheck(label: _checks[row * 2 + 1])),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _AutomatedCheck extends StatelessWidget {
  const _AutomatedCheck({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.check_circle_outline,
          size: 16,
          color: Color(0xFF155B35),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF17201D), fontSize: 10),
          ),
        ),
      ],
    );
  }
}

class _ReviewActionButton extends StatelessWidget {
  const _ReviewActionButton({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 17),
        label: Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

class _AdminScreenshotCrop extends StatelessWidget {
  const _AdminScreenshotCrop({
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

  static const _source = 'lib/assets/Admin KYC Review Queue screen.png';
  static const _sourceWidth = 1280.0;
  static const _sourceHeight = 1040.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cropWidth = width.isFinite ? width : constraints.maxWidth;
        final cropHeight = height.isFinite ? height : constraints.maxHeight;
        final scale = cropWidth / this.cropWidth;
        return ClipRect(
          child: SizedBox(
            width: cropWidth,
            height: cropHeight,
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

class _KycApplicant {
  const _KycApplicant({
    required this.id,
    required this.name,
    required this.initials,
    required this.region,
    required this.phone,
    required this.submitted,
    required this.documentType,
    required this.documentId,
    required this.faceMatch,
    required this.status,
    required this.idName,
    required this.dateOfBirth,
    required this.ocrConfidence,
    required this.liveness,
  });

  final String id;
  final String name;
  final String initials;
  final String region;
  final String phone;
  final String submitted;
  final String documentType;
  final String documentId;
  final String faceMatch;
  final String status;
  final String idName;
  final String dateOfBirth;
  final String ocrConfidence;
  final String liveness;

  _KycApplicant copyWith({String? status}) => _KycApplicant(
    id: id,
    name: name,
    initials: initials,
    region: region,
    phone: phone,
    submitted: submitted,
    documentType: documentType,
    documentId: documentId,
    faceMatch: faceMatch,
    status: status ?? this.status,
    idName: idName,
    dateOfBirth: dateOfBirth,
    ocrConfidence: ocrConfidence,
    liveness: liveness,
  );
}

final _initialApplications = <_KycApplicant>[
  const _KycApplicant(
    id: 'samuel',
    name: 'Samuel Tabi',
    initials: 'ST',
    region: 'Mbalmayo, Centre',
    phone: '+237 677 412 890',
    submitted: '24m ago',
    documentType: 'National ID',
    documentId: 'CM-2024-88412',
    faceMatch: '96.2',
    status: 'Pending',
    idName: 'TABI S...',
    dateOfBirth: '14/05/1986',
    ocrConfidence: '99.1%',
    liveness: 'Passed (Blink + Turn)',
  ),
  const _KycApplicant(
    id: 'beatrice',
    name: "Beatrice N'Gozi",
    initials: 'BN',
    region: 'Bafoussam, West',
    phone: '+237 675 210 438',
    submitted: '38m ago',
    documentType: 'National ID',
    documentId: 'CM-2023-41905',
    faceMatch: '94.8',
    status: 'Pending',
    idName: "N'GOZI B...",
    dateOfBirth: '08/11/1991',
    ocrConfidence: '97.8%',
    liveness: 'Passed (Blink + Turn)',
  ),
  const _KycApplicant(
    id: 'ibrahim',
    name: 'Ibrahim Musa',
    initials: 'IM',
    region: 'Garoua, North',
    phone: '+237 699 801 256',
    submitted: '51m ago',
    documentType: 'Voter Card',
    documentId: 'CM-2022-77310',
    faceMatch: '91.5',
    status: 'Pending',
    idName: 'MUSA I...',
    dateOfBirth: '21/03/1982',
    ocrConfidence: '95.7%',
    liveness: 'Passed (Blink + Turn)',
  ),
  const _KycApplicant(
    id: 'chantal',
    name: 'Chantal Mbarga',
    initials: 'CM',
    region: 'Douala, Littoral',
    phone: '+237 690 114 053',
    submitted: '1h ago',
    documentType: 'Passport',
    documentId: 'P-8840129',
    faceMatch: '68.4',
    status: 'Flagged',
    idName: 'MBARGA C...',
    dateOfBirth: '02/09/1990',
    ocrConfidence: '88.2%',
    liveness: 'Review Required',
  ),
  const _KycApplicant(
    id: 'emmanuel',
    name: 'Emmanuel Nfor',
    initials: 'EN',
    region: 'Bamenda, North-West',
    phone: '+237 678 442 190',
    submitted: '2h ago',
    documentType: 'National ID',
    documentId: 'CM-2024-12087',
    faceMatch: '97.1',
    status: 'Approved',
    idName: 'NFOR E...',
    dateOfBirth: '18/06/1984',
    ocrConfidence: '98.9%',
    liveness: 'Passed (Blink + Turn)',
  ),
  const _KycApplicant(
    id: 'grace',
    name: 'Grace Ewane',
    initials: 'GE',
    region: 'Limbe, South-West',
    phone: '+237 676 221 501',
    submitted: '3h ago',
    documentType: 'National ID',
    documentId: 'CM-2021-69014',
    faceMatch: '95.7',
    status: 'Approved',
    idName: 'EWANE G...',
    dateOfBirth: '11/12/1988',
    ocrConfidence: '98.4%',
    liveness: 'Passed (Blink + Turn)',
  ),
  const _KycApplicant(
    id: 'paul',
    name: 'Paul Atangana',
    initials: 'PA',
    region: 'Ebolowa, South',
    phone: '+237 671 802 177',
    submitted: '4h ago',
    documentType: 'National ID',
    documentId: 'CM-2020-55731',
    faceMatch: '93.8',
    status: 'Approved',
    idName: 'ATANGANA P...',
    dateOfBirth: '09/01/1980',
    ocrConfidence: '96.4%',
    liveness: 'Passed (Blink + Turn)',
  ),
  const _KycApplicant(
    id: 'esther',
    name: 'Esther Manka',
    initials: 'EM',
    region: 'Buea, South-West',
    phone: '+237 680 345 102',
    submitted: '5h ago',
    documentType: 'Passport',
    documentId: 'P-7716438',
    faceMatch: '92.6',
    status: 'Rejected',
    idName: 'MANKA E...',
    dateOfBirth: '26/07/1994',
    ocrConfidence: '91.8%',
    liveness: 'Review Required',
  ),
  const _KycApplicant(
    id: 'joseph',
    name: 'Josephine Fomukong',
    initials: 'JF',
    region: 'Bamenda, North-West',
    phone: '+237 677 480 311',
    submitted: 'Yesterday',
    documentType: 'National ID',
    documentId: 'CM-2021-10367',
    faceMatch: '96.8',
    status: 'Approved',
    idName: 'FOMUKONG J...',
    dateOfBirth: '03/04/1987',
    ocrConfidence: '99.0%',
    liveness: 'Passed (Blink + Turn)',
  ),
  const _KycApplicant(
    id: 'daniel',
    name: 'Daniel Ngu',
    initials: 'DN',
    region: 'Kribi, South',
    phone: '+237 691 084 212',
    submitted: 'Yesterday',
    documentType: 'Voter Card',
    documentId: 'CM-2022-86002',
    faceMatch: '94.1',
    status: 'Approved',
    idName: 'NGU D...',
    dateOfBirth: '12/02/1985',
    ocrConfidence: '97.3%',
    liveness: 'Passed (Blink + Turn)',
  ),
  const _KycApplicant(
    id: 'miriam',
    name: 'Miriam Tchoumi',
    initials: 'MT',
    region: 'Bafoussam, West',
    phone: '+237 677 772 104',
    submitted: 'Yesterday',
    documentType: 'National ID',
    documentId: 'CM-2023-39012',
    faceMatch: '95.4',
    status: 'Approved',
    idName: 'TCHOUMI M...',
    dateOfBirth: '30/10/1992',
    ocrConfidence: '98.2%',
    liveness: 'Passed (Blink + Turn)',
  ),
  const _KycApplicant(
    id: 'francis',
    name: 'Francis Ekane',
    initials: 'FE',
    region: 'Edéa, Littoral',
    phone: '+237 690 553 220',
    submitted: '2 days ago',
    documentType: 'National ID',
    documentId: 'CM-2020-11948',
    faceMatch: '92.9',
    status: 'Approved',
    idName: 'EKANE F...',
    dateOfBirth: '17/08/1981',
    ocrConfidence: '96.8%',
    liveness: 'Passed (Blink + Turn)',
  ),
];
