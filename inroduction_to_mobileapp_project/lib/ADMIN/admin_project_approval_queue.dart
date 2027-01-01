import 'package:material_ui/material_ui.dart';

import '../api_service.dart';
import 'admin_console_sidebar.dart';
import 'admin_harvest_settlement_calculator.dart';
import 'admin_kyc_review_queue.dart';
import 'admin_payout_distribution_receipts.dart';

class AdminProjectApprovalQueueScreen extends StatefulWidget {
  const AdminProjectApprovalQueueScreen({super.key});

  @override
  State<AdminProjectApprovalQueueScreen> createState() =>
      _AdminProjectApprovalQueueScreenState();
}

class _AdminProjectApprovalQueueScreenState
    extends State<AdminProjectApprovalQueueScreen> {
  final List<_ProjectPitch> _projects = [];
  String _selectedId = '';
  bool _showApproved = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await Api.get('/admin/projects') as List;
      if (!mounted) return;
      setState(() {
        _projects
          ..clear()
          ..addAll(data.map((j) => _ProjectPitch.fromJson(j)));
        if (!_visibleProjects.any((p) => p.id == _selectedId)) {
          _selectedId = _visibleProjects.isEmpty
              ? ''
              : _visibleProjects.first.id;
        }
      });
    } on ApiException catch (e) {
      _message(e.message);
    }
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  _ProjectPitch? get _selectedProject {
    for (final project in _projects) {
      if (project.id == _selectedId) return project;
    }
    return null;
  }

  int get _approvedCount =>
      _projects.where((project) => project.status == 'Approved').length;

  Widget _detailsOrEmpty() {
    final project = _selectedProject;
    if (project == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('No project selected.'),
      );
    }
    return _buildProjectDetails(project);
  }

  int get _pendingCount =>
      _projects.where((project) => project.status == 'Pending').length;

  List<_ProjectPitch> get _visibleProjects => _showApproved
      ? _projects.where((project) => project.status == 'Approved').toList()
      : _projects.where((project) => project.status == 'Pending').toList();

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
                selectedSection: AdminConsoleSection.projectApprovals,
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
          const SizedBox(height: 18),
          if (narrow)
            Column(
              children: [
                _buildProjectTable(),
                const SizedBox(height: 20),
                _detailsOrEmpty(),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 60, child: _buildProjectTable()),
                const SizedBox(width: 24),
                Expanded(flex: 42, child: _detailsOrEmpty()),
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
          'Admin Project Approval Queue',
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
          'Inspect submitted agricultural pitches, yield projections, and farm media before opening to investors.',
          style: TextStyle(color: Color(0xFF5F6862), fontSize: 12, height: 1.5),
        ),
      ],
    );

    final filters = Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDCE3E8)),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ApprovalFilterButton(
            label: 'Pending Review ($_pendingCount)',
            selected: !_showApproved,
            onTap: () => _setFilter(false),
          ),
          _ApprovalFilterButton(
            label: 'Approved ($_approvedCount)',
            selected: _showApproved,
            onTap: () => _setFilter(true),
          ),
        ],
      ),
    );

    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [heading, const SizedBox(height: 16), filters],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(child: heading),
        const SizedBox(width: 20),
        filters,
      ],
    );
  }

  Widget _buildProjectTable() {
    final projects = _visibleProjects;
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
                    'Submitted Agricultural Pitches',
                    style: TextStyle(
                      color: Color(0xFF17201D),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  'Click a pitch to open details',
                  style: TextStyle(color: Color(0xFF5F6862), fontSize: 11),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFDCE3E8)),
          const _ProjectTableHeader(),
          const Divider(height: 1, color: Color(0xFFDCE3E8)),
          if (projects.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No pitches to display.',
                style: TextStyle(color: Color(0xFF5F6862), fontSize: 13),
              ),
            )
          else
            for (var i = 0; i < projects.length; i++) ...[
              _ProjectPitchRow(
                project: projects[i],
                selected: projects[i].id == _selectedId,
                onTap: () => setState(() => _selectedId = projects[i].id),
              ),
              if (i != projects.length - 1)
                const Divider(height: 1, color: Color(0xFFDCE3E8)),
            ],
        ],
      ),
    );
  }

  Widget _buildProjectDetails(_ProjectPitch project) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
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
              Expanded(
                child: _CropCategoryBadge(
                  label: '${project.category} · ${project.region}',
                ),
              ),
              const SizedBox(width: 8),
              _ProjectStatusBadge(status: project.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            project.title,
            style: const TextStyle(
              color: Color(0xFF17201D),
              fontSize: 20,
              height: 1.25,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 17),
          _FarmerSummaryCard(project: project),
          const SizedBox(height: 16),
          _ProjectMetricsGrid(project: project),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _ApprovalActionButton(
                  label: 'Reject Pitch',
                  icon: Icons.close,
                  backgroundColor: const Color(0xFFBF1719),
                  onPressed: () => _updateProjectStatus(project, 'Rejected'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ApprovalActionButton(
                  label: 'Approve & List',
                  icon: Icons.check,
                  backgroundColor: const Color(0xFF155B35),
                  onPressed: () => _updateProjectStatus(project, 'Approved'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _setFilter(bool showApproved) {
    setState(() {
      _showApproved = showApproved;
      final matchingProject = _projects.where(
        (project) => showApproved
            ? project.status == 'Approved'
            : project.status == 'Pending',
      );
      if (matchingProject.isNotEmpty) {
        _selectedId = matchingProject.first.id;
      }
    });
  }

  Future<void> _updateProjectStatus(
    _ProjectPitch project,
    String status,
  ) async {
    try {
      await Api.patch('/admin/projects/${project.id}', {
        'decision': status.toLowerCase(),
      });
      _message('${project.title} marked $status.');
      await _load();
    } on ApiException catch (e) {
      _message(e.message);
    }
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
    if (section == AdminConsoleSection.kycQueue) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const AdminKycReviewQueueScreen(),
        ),
      );
      return;
    }
    if (section != AdminConsoleSection.projectApprovals) {
      final label = switch (section) {
        AdminConsoleSection.harvestSettlements => 'Harvest Settlements',
        AdminConsoleSection.payouts => 'Payouts',
        _ => 'Project Approvals',
      };
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$label is not available yet.')));
    }
  }
}

class _ApprovalFilterButton extends StatelessWidget {
  const _ApprovalFilterButton({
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

class _ProjectTableHeader extends StatelessWidget {
  const _ProjectTableHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 49,
      color: const Color(0xFFF4F7F5),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: const Row(
        children: [
          Expanded(flex: 37, child: _ProjectColumnLabel('PROJECT & FARMER')),
          Expanded(flex: 19, child: _ProjectColumnLabel('CATEGORY')),
          Expanded(flex: 16, child: _ProjectColumnLabel('TARGET')),
          Expanded(flex: 15, child: _ProjectColumnLabel('EST. ROI')),
          Expanded(flex: 16, child: _ProjectColumnLabel('STATUS')),
        ],
      ),
    );
  }
}

class _ProjectColumnLabel extends StatelessWidget {
  const _ProjectColumnLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: Color(0xFF59645D),
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    );
  }
}

class _ProjectPitchRow extends StatelessWidget {
  const _ProjectPitchRow({
    required this.project,
    required this.selected,
    required this.onTap,
  });

  final _ProjectPitch project;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFF4F8F3) : Colors.white,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 120,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  flex: 37,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.agriculture_outlined,
                        size: 40,
                        color: Color(0xFF155B35),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project.title,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF17201D),
                                fontSize: 13,
                                height: 1.25,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${project.farmerName} · ${project.cycleDuration}',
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
                  flex: 19,
                  child: Text(
                    project.category,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF17201D),
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ),
                Expanded(
                  flex: 16,
                  child: Text(
                    project.targetCapital,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF17201D),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  flex: 15,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEEE4),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Text(
                        project.roi,
                        style: const TextStyle(
                          color: Color(0xFF8B430A),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 16,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _ProjectStatusBadge(status: project.status),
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

class _ProjectStatusBadge extends StatelessWidget {
  const _ProjectStatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final isApproved = status == 'Approved';
    final background = isApproved
        ? const Color(0xFFEAF4E9)
        : status == 'Rejected'
        ? const Color(0xFFFDECEC)
        : const Color(0xFFFFEEE4);
    final foreground = isApproved
        ? const Color(0xFF155B35)
        : status == 'Rejected'
        ? const Color(0xFFB61618)
        : const Color(0xFF8B430A);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        status,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: foreground,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CropCategoryBadge extends StatelessWidget {
  const _CropCategoryBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF4E9),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF155B35),
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _FarmerSummaryCard extends StatelessWidget {
  const _FarmerSummaryCard({required this.project});

  final _ProjectPitch project;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 78,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF8),
        border: Border.all(color: const Color(0xFFDCE3E8)),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          const Icon(Icons.person_outline, size: 40, color: Color(0xFF155B35)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project.farmerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF17201D),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Farmer',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF5F6862),
                    fontSize: 11,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 96,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4E9),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.verified_outlined,
                  size: 14,
                  color: Color(0xFF155B35),
                ),
                SizedBox(width: 5),
                Flexible(
                  child: Text(
                    'KYC Verified',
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
        ],
      ),
    );
  }
}

class _ProjectMetricsGrid extends StatelessWidget {
  const _ProjectMetricsGrid({required this.project});

  final _ProjectPitch project;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _ProjectMetricCard(
                label: 'Required Capital',
                value: project.targetCapital,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ProjectMetricCard(
                label: 'Projected ROI',
                value: '${project.roi} / cycle',
                highlighted: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ProjectMetricCard(
                label: 'Cycle Duration',
                value: project.cycleDuration,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ProjectMetricCard(
                label: 'Estimated Yield',
                value: project.estimatedYield,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProjectMetricCard extends StatelessWidget {
  const _ProjectMetricCard({
    required this.label,
    required this.value,
    this.highlighted = false,
  });

  final String label;
  final String value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 66,
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 9),
      decoration: BoxDecoration(
        color: highlighted ? const Color(0xFFFFF4EF) : const Color(0xFFF8FAF8),
        border: Border.all(color: const Color(0xFFDCE3E8)),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: highlighted
                  ? const Color(0xFF8B430A)
                  : const Color(0xFF5F6862),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: highlighted
                  ? const Color(0xFF8B430A)
                  : const Color(0xFF17201D),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ApprovalActionButton extends StatelessWidget {
  const _ApprovalActionButton({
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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

class _ProjectPitch {
  const _ProjectPitch({
    required this.id,
    required this.title,
    required this.category,
    required this.region,
    required this.farmerName,
    required this.targetCapital,
    required this.roi,
    required this.cycleDuration,
    required this.estimatedYield,
    required this.status,
  });

  factory _ProjectPitch.fromJson(dynamic j) {
    final status = '${j['status']}';
    return _ProjectPitch(
      id: '${j['id']}',
      title: '${j['title']}',
      category: '${j['category']}',
      region: '${j['location']}',
      farmerName: '${j['farmer_name']}',
      targetCapital: '\$${j['funding_goal']}',
      roi: j['projected_roi'] == null ? 'n/a' : '${j['projected_roi']}%',
      cycleDuration: '${j['cycle_months']} Months',
      estimatedYield: '${j['estimated_yield'] ?? 'n/a'}',
      status: status == 'pending_review'
          ? 'Pending'
          : status == 'rejected'
          ? 'Rejected'
          : 'Approved',
    );
  }

  final String id;
  final String title;
  final String category;
  final String region;
  final String farmerName;
  final String targetCapital;
  final String roi;
  final String cycleDuration;
  final String estimatedYield;
  final String status;
}
