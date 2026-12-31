import 'package:material_ui/material_ui.dart';

import 'api_service.dart';
import 'create_project_pitch.dart';
import 'post_farm_progress_update.dart';

class FarmerProjectDetailScreen extends StatefulWidget {
  const FarmerProjectDetailScreen({
    super.key,
    this.kycPending = false,
    this.projectId,
  });

  final bool kycPending;
  final int? projectId;

  @override
  State<FarmerProjectDetailScreen> createState() =>
      _FarmerProjectDetailScreenState();
}

class _FarmerProjectDetailScreenState extends State<FarmerProjectDetailScreen> {
  _FarmerProjectDetail? _project;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.projectId != null) {
      _loadProject(widget.projectId!);
    }
  }

  Future<void> _loadProject(int id) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await Api.get('/projects/$id');
      final rawProject = data is Map && data['project'] is Map
          ? Map<String, dynamic>.from(data['project'] as Map)
          : (data is Map
              ? Map<String, dynamic>.from(data)
              : <String, dynamic>{});

      final rawUpdates = data is Map && data['updates'] is List
          ? data['updates'] as List<dynamic>
          : (rawProject['updates'] is List
              ? rawProject['updates'] as List<dynamic>
              : <dynamic>[]);

      if (!mounted) return;
      setState(() {
        _project = _FarmerProjectDetail.fromJson(rawProject, rawUpdates);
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
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF075E4D)),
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
                onPressed: widget.projectId != null
                    ? () => _loadProject(widget.projectId!)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF075E4D),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final project = _project ?? _FarmerProjectDetail.fallback();

    return RefreshIndicator(
      onRefresh: widget.projectId != null
          ? () => _loadProject(widget.projectId!)
          : () async {},
      color: const Color(0xFF075E4D),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE1E6E3)),
                  ),
                  child: IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(
                      Icons.arrow_back,
                      size: 19,
                      color: Color(0xFF17202D),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    project.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF17202D),
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 34,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PostFarmProgressUpdateScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF075E4D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.add, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Update',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _FundingCard(project: project),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    label: 'Cycle Duration',
                    value: project.cycleDuration,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    label: 'Projected ROI',
                    value: project.projectedRoi,
                    valueColor: const Color(0xFF8B430A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    label: 'Est. Harvest Yield',
                    value: project.estHarvestYield,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    label: 'Payout Date',
                    value: project.payoutDate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _ProgressTimeline(updates: project.updates),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                key: const ValueKey('farmer-project-new-pitch'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CreateProjectPitchScreen(
                        kycPending: widget.kycPending,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF075E4D),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                child: const Text(
                  'New Project Pitch',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FarmerProjectDetail {
  const _FarmerProjectDetail({
    required this.id,
    required this.title,
    required this.raisedAmount,
    required this.fundingGoal,
    required this.progress,
    required this.fundedPercent,
    required this.statusLabel,
    required this.backersCount,
    required this.cycleDuration,
    required this.projectedRoi,
    required this.estHarvestYield,
    required this.payoutDate,
    required this.updates,
  });

  final int id;
  final String title;
  final double raisedAmount;
  final double fundingGoal;
  final double progress;
  final int fundedPercent;
  final String statusLabel;
  final int backersCount;
  final String cycleDuration;
  final String projectedRoi;
  final String estHarvestYield;
  final String payoutDate;
  final List<_ProjectUpdateItem> updates;

  factory _FarmerProjectDetail.fallback() => const _FarmerProjectDetail(
        id: 0,
        title: 'Bafoussam Maize & Soy',
        raisedAmount: 10000,
        fundingGoal: 10000,
        progress: 1,
        fundedPercent: 100,
        statusLabel: '100% Funded',
        backersCount: 24,
        cycleDuration: '6 Months (Wk 14)',
        projectedRoi: '19.2% / cycle',
        estHarvestYield: '14.2 metric tons',
        payoutDate: 'Feb 18, 2027',
        updates: [
          _ProjectUpdateItem(
            stage: 'Harvest Prep',
            date: 'Dec 21, 2026',
            detail:
                'First drying racks filled. Moisture levels\n'
                'tested at 14% across North Plot B.',
            photoTop: 612,
          ),
          _ProjectUpdateItem(
            stage: 'Growth',
            date: 'Nov 12, 2026',
            detail:
                'Organic fertilizer top-dressing completed\n'
                'after steady November rains.',
            photoTop: 805,
          ),
          _ProjectUpdateItem(
            stage: 'Planting',
            date: 'Sep 18, 2026',
            detail:
                'All 4.5 hectares seeded with certified\n'
                'hybrid maize and soy intercrop.',
          ),
        ],
      );

  factory _FarmerProjectDetail.fromJson(
    Map<String, dynamic> json,
    List<dynamic> rawUpdates,
  ) {
    final raisedVal = double.tryParse('${json['raised_amount'] ?? 0}') ?? 0;
    final goalVal = double.tryParse('${json['funding_goal'] ?? 0}') ?? 0;
    final progressVal = goalVal > 0 ? (raisedVal / goalVal).clamp(0.0, 1.0) : 0.0;
    final pct = (progressVal * 100).round();
    final cycleMonths = int.tryParse('${json['cycle_months'] ?? 0}') ?? 0;
    final roiVal = json['expected_roi'] ?? json['estimated_roi'];
    final backers = int.tryParse('${json['backers_count'] ?? json['investor_count'] ?? 0}') ?? 0;
    final rawStatus = '${json['status'] ?? ''}'.replaceAll('_', ' ').trim();

    final updates = rawUpdates
        .whereType()
        .map((u) => _ProjectUpdateItem.fromJson(Map<String, dynamic>.from(u)))
        .toList();

    return _FarmerProjectDetail(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      title: '${json['title'] ?? 'Untitled Project'}',
      raisedAmount: raisedVal,
      fundingGoal: goalVal,
      progress: progressVal,
      fundedPercent: pct,
      statusLabel: rawStatus.isNotEmpty ? '$pct% • $rawStatus' : '$pct% Funded',
      backersCount: backers,
      cycleDuration: cycleMonths > 0 ? '$cycleMonths Months' : '6 Months',
      projectedRoi: roiVal != null ? '$roiVal% / cycle' : '19.2% / cycle',
      estHarvestYield: '${json['estimated_yield'] ?? '14.2 metric tons'}',
      payoutDate: '${json['payout_date'] ?? 'Feb 18, 2027'}',
      updates: updates,
    );
  }
}

class _ProjectUpdateItem {
  const _ProjectUpdateItem({
    required this.stage,
    required this.date,
    required this.detail,
    this.photoTop,
  });

  final String stage;
  final String date;
  final String detail;
  final double? photoTop;

  factory _ProjectUpdateItem.fromJson(Map<String, dynamic> json) {
    final createdAt = '${json['created_at'] ?? json['date'] ?? ''}';
    final dateText = createdAt.length >= 10 ? createdAt.substring(0, 10) : createdAt;
    return _ProjectUpdateItem(
      stage: '${json['stage'] ?? json['title'] ?? 'Update'}',
      date: dateText.isNotEmpty ? dateText : 'Recent',
      detail: '${json['description'] ?? json['content'] ?? json['body'] ?? ''}',
    );
  }
}

class _FundingCard extends StatelessWidget {
  const _FundingCard({required this.project});

  final _FarmerProjectDetail project;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _LabelPill(
                  icon: Icons.check_circle_outline,
                  text: project.statusLabel,
                  background: const Color(0xFFEAF4E9),
                  foreground: const Color(0xFF0D5E3C),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _LabelPill(
                    icon: Icons.lock_outline,
                    text: 'Escrow Active',
                    background: Color(0xFFFFEEE4),
                    foreground: Color(0xFF8B430A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  '\$${project.raisedAmount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 25,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    'Goal \$${project.fundingGoal.toStringAsFixed(0)} • ${project.backersCount} backers',
                    textAlign: TextAlign.right,
                    style: const TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: LinearProgressIndicator(
              value: project.progress,
              minHeight: 10,
              backgroundColor: const Color(0xFFEFF1EF),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE87900)),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F8F4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Expanded(
                  child: Text(
                    'Tranche 2 (\$4,000) released to\nMoMo',
                    style: TextStyle(
                      color: Color(0xFF0D5E3C),
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  '80%\ndisbursed',
                  style: TextStyle(
                    color: Color(0xFF0D5E3C),
                    fontSize: 12,
                    height: 1.35,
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

class _LabelPill extends StatelessWidget {
  const _LabelPill({
    required this.icon,
    required this.text,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 5),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                style: TextStyle(
                  color: foreground,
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

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    this.valueColor = const Color(0xFF17202D),
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF5F6570), fontSize: 12),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressTimeline extends StatelessWidget {
  const _ProgressTimeline({required this.updates});

  final List<_ProjectUpdateItem> updates;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Farm progress timeline',
                  style: TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${updates.length} ${updates.length == 1 ? 'update' : 'updates'}',
                style: const TextStyle(
                  color: Color(0xFF5F6570),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          if (updates.isEmpty)
            const Text(
              'No progress updates posted yet.',
              style: TextStyle(color: Color(0xFF5F6570), fontSize: 13),
            )
          else
            for (var i = 0; i < updates.length; i++) ...[
              _ProgressEntry(
                stage: updates[i].stage,
                date: updates[i].date,
                detail: updates[i].detail,
                dotColor: i == updates.length - 1
                    ? const Color(0xFFBFC9C0)
                    : const Color(0xFF0D5E3C),
                tagBackground: i == 0
                    ? const Color(0xFFFFEEE4)
                    : (i == updates.length - 1
                        ? const Color(0xFFF0F2F2)
                        : const Color(0xFFEAF4E9)),
                tagForeground: i == 0
                    ? const Color(0xFF8B430A)
                    : (i == updates.length - 1
                        ? const Color(0xFF68716D)
                        : const Color(0xFF0D5E3C)),
                photoTop: updates[i].photoTop,
              ),
              if (i != updates.length - 1) const _TimelineStem(height: 20),
            ],
        ],
      ),
    );
  }
}

class _ProgressEntry extends StatelessWidget {
  const _ProgressEntry({
    required this.stage,
    required this.date,
    required this.detail,
    required this.dotColor,
    required this.tagBackground,
    required this.tagForeground,
    this.photoTop,
  });

  final String stage;
  final String date;
  final String detail;
  final Color dotColor;
  final Color tagBackground;
  final Color tagForeground;
  final double? photoTop;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 12,
          child: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: tagBackground,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      stage,
                      style: TextStyle(
                        color: tagForeground,
                        fontSize: 11,
                        height: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    date,
                    style: const TextStyle(
                      color: Color(0xFF5F6570),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                detail,
                style: const TextStyle(
                  color: Color(0xFF17202D),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              if (photoTop != null) ...[
                const SizedBox(height: 8),
                _ReferencePhoto(photoTop: photoTop!),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TimelineStem extends StatelessWidget {
  const _TimelineStem({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        children: [
          SizedBox(
            width: 12,
            child: Center(
              child: Container(
                width: 2,
                height: height,
                color: const Color(0xFFDCE3E8),
              ),
            ),
          ),
          const SizedBox(width: 14),
        ],
      ),
    );
  }
}

class _ReferencePhoto extends StatelessWidget {
  const _ReferencePhoto({required this.photoTop});

  final double photoTop;

  static const _source =
      'lib/assets/farmer project detail and timeline screen.png';
  static const _sourceWidth = 390.0;
  static const _sourceHeight = 1030.0;
  static const _sourceLeft = 68.0;
  static const _sourcePhotoWidth = 280.0;
  static const _sourcePhotoHeight = 94.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = constraints.maxWidth / _sourcePhotoWidth;
        return ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: SizedBox(
            width: double.infinity,
            height: _sourcePhotoHeight * scale,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  left: -_sourceLeft * scale,
                  top: -photoTop * scale,
                  width: _sourceWidth * scale,
                  height: _sourceHeight * scale,
                  child: Image.asset(
                    _source,
                    fit: BoxFit.fill,
                    errorBuilder: (context, error, stackTrace) =>
                        const ColoredBox(
                          color: Color(0xFF4B7543),
                          child: Center(
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              color: Colors.white,
                            ),
                          ),
                        ),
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
