import 'package:material_ui/material_ui.dart';

import 'api_service.dart';
import 'investment_selection.dart';
import 'kyc_verification_status.dart';

class ProjectDetailKycPendingScreen extends StatefulWidget {
  const ProjectDetailKycPendingScreen({super.key, this.projectId});

  final int? projectId;

  @override
  State<ProjectDetailKycPendingScreen> createState() =>
      _ProjectDetailKycPendingScreenState();
}

class _ProjectDetailKycPendingScreenState
    extends State<ProjectDetailKycPendingScreen> {
  _ProjectDetail? _project;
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

      if (!mounted) return;
      setState(() {
        _project = _ProjectDetail.fromJson(rawProject);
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
      body: SafeArea(child: _buildBody(context)),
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
                onPressed: widget.projectId != null
                    ? () => _loadProject(widget.projectId!)
                    : null,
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

    final project = _project ?? _ProjectDetail.fallback();

    return RefreshIndicator(
      onRefresh: widget.projectId != null
          ? () => _loadProject(widget.projectId!)
          : () async {},
      color: const Color(0xFF0D5E3C),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _CircleButton(
                  icon: Icons.arrow_back,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const Expanded(child: Center(child: _PendingPill())),
                _CircleButton(
                  icon: Icons.share_outlined,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Project sharing is not available yet.'),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            const _KycWarning(),
            const SizedBox(height: 20),
            const _ProjectPhoto(),
            const SizedBox(height: 20),
            _FarmerSummary(project: project),
            const SizedBox(height: 20),
            _FundingSummary(project: project),
            const SizedBox(height: 12),
            _InvestmentAction(
              projectId: widget.projectId,
              minShare: project.minShare,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _ProjectMetric(
                    label: 'Cycle Duration',
                    value: project.cycleDuration,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ProjectMetric(
                    label: 'Estimated ROI',
                    value: project.estimatedRoi,
                    emphasized: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectDetail {
  const _ProjectDetail({
    required this.id,
    required this.title,
    required this.farmerName,
    required this.farmerSubtitle,
    required this.raisedAmount,
    required this.fundingGoal,
    required this.progress,
    required this.fundedPercent,
    required this.cycleDuration,
    required this.estimatedRoi,
    required this.minShare,
  });

  final int id;
  final String title;
  final String farmerName;
  final String farmerSubtitle;
  final double raisedAmount;
  final double fundingGoal;
  final double progress;
  final int fundedPercent;
  final String cycleDuration;
  final String estimatedRoi;
  final String minShare;

  factory _ProjectDetail.fallback() => const _ProjectDetail(
    id: 0,
    title: 'Mbalmayo Cocoa Expansion',
    farmerName: 'Samuel Tabi',
    farmerSubtitle: '4 completed cycles •\n98% on-time',
    raisedAmount: 8450,
    fundingGoal: 10000,
    progress: 0.845,
    fundedPercent: 85,
    cycleDuration: '6 Months',
    estimatedRoi: '18.5% / cycle',
    minShare: '\$50',
  );

  factory _ProjectDetail.fromJson(Map<String, dynamic> json) {
    final raisedVal = double.tryParse('${json['raised_amount'] ?? 0}') ?? 0;
    final goalVal = double.tryParse('${json['funding_goal'] ?? 0}') ?? 0;
    final progressVal = goalVal > 0
        ? (raisedVal / goalVal).clamp(0.0, 1.0)
        : 0.0;
    final pct = (progressVal * 100).round();
    final cycleMonths = int.tryParse('${json['cycle_months'] ?? 0}') ?? 0;
    final roiVal = json['expected_roi'] ?? json['estimated_roi'];
    final roiText = roiVal != null ? '$roiVal% / cycle' : '18.5% / cycle';
    final minVal = double.tryParse('${json['min_investment'] ?? 50}') ?? 50;
    final location = '${json['location'] ?? json['farmer_city'] ?? ''}'.trim();
    final status = '${json['status'] ?? ''}'.replaceAll('_', ' ').trim();

    return _ProjectDetail(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      title: '${json['title'] ?? 'Untitled Project'}',
      farmerName: '${json['farmer_name'] ?? 'Farmer'}',
      farmerSubtitle:
          [
            if (location.isNotEmpty) location,
            if (status.isNotEmpty) status,
          ].join(' • ').isNotEmpty
          ? [
              if (location.isNotEmpty) location,
              if (status.isNotEmpty) status,
            ].join(' • ')
          : 'Verified Fambase Farm',
      raisedAmount: raisedVal,
      fundingGoal: goalVal,
      progress: progressVal,
      fundedPercent: pct,
      cycleDuration: cycleMonths > 0 ? '$cycleMonths Months' : '6 Months',
      estimatedRoi: roiText,
      minShare: '\$${minVal.toStringAsFixed(0)}',
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 19, color: const Color(0xFF17202D)),
      ),
    );
  }
}

class _PendingPill extends StatelessWidget {
  const _PendingPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEE4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'KYC Pending',
        style: TextStyle(
          color: Color(0xFF8B430A),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _KycWarning extends StatelessWidget {
  const _KycWarning();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0EF),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFFFAAA1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 21,
                color: Color(0xFFB42318),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'KYC verification required to invest',
                  style: TextStyle(
                    color: Color(0xFFB42318),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          const Padding(
            padding: EdgeInsets.only(left: 31),
            child: Text(
              'You can browse farm details now, but investing is\n'
              'locked until your mandatory identity verification\n'
              'is approved.',
              style: TextStyle(
                color: Color(0xFFB42318),
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 9),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const KycVerificationStatusScreen(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFB42318),
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFFFFAAA1)),
                minimumSize: const Size(158, 36),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.verified_user_outlined, size: 15),
              label: const Text(
                'Check KYC Status',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectPhoto extends StatelessWidget {
  const _ProjectPhoto();

  static const _source =
      'lib/assets/project detail view kyc pending warning screen.png';
  static const _sourceWidth = 390.0;
  static const _sourceHeight = 1105.0;
  static const _sourceLeft = 20.0;
  static const _sourceTop = 259.0;
  static const _sourcePhotoWidth = 350.0;
  static const _sourcePhotoHeight = 209.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = constraints.maxWidth / _sourcePhotoWidth;
        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: double.infinity,
            height: _sourcePhotoHeight * scale,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  left: -_sourceLeft * scale,
                  top: -_sourceTop * scale,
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

class _FarmerSummary extends StatelessWidget {
  const _FarmerSummary({required this.project});

  final _ProjectDetail project;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 17, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFDCE3E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            project.title,
            style: const TextStyle(
              color: Color(0xFF17202D),
              fontSize: 23,
              height: 1.25,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFDCE3E8)),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4E9),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFB9D2BE)),
                ),
                child: const Icon(
                  Icons.person_outline,
                  size: 22,
                  color: Color(0xFF0D5E3C),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.farmerName,
                      style: const TextStyle(
                        color: Color(0xFF17202D),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      project.farmerSubtitle,
                      style: const TextStyle(
                        color: Color(0xFF5F6570),
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4E9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 13,
                      color: Color(0xFF0D5E3C),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'KYC Verified',
                      style: TextStyle(
                        color: Color(0xFF0D5E3C),
                        fontSize: 11,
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

class _FundingSummary extends StatelessWidget {
  const _FundingSummary({required this.project});

  final _ProjectDetail project;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFDCE3E8)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '\$${project.raisedAmount.toStringAsFixed(0)} raised of \$${project.fundingGoal.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 13,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              Text(
                '${project.fundedPercent}%',
                style: const TextStyle(
                  color: Color(0xFF8B430A),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: LinearProgressIndicator(
              value: project.progress,
              minHeight: 10,
              backgroundColor: const Color(0xFFEFF1EF),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFE87900),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F7F2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 16,
                  color: Color(0xFF0D5E3C),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Funds Locked in Escrow until 100% funded',
                    style: TextStyle(
                      color: Color(0xFF0D5E3C),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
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

class _InvestmentAction extends StatelessWidget {
  const _InvestmentAction({this.projectId, required this.minShare});

  final int? projectId;

  final String minShare;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 2),
      decoration: const BoxDecoration(
        color: Color(0xFFFDFDFB),
        border: Border(
          top: BorderSide(color: Color(0xFFDCE3E8)),
          bottom: BorderSide(color: Color(0xFFDCE3E8)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Min. share',
                  style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                ),
                Text(
                  minShare,
                  style: const TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 20,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                key: const ValueKey('project-detail-invest'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          InvestmentSelectionScreen(projectId: projectId),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF075E4D),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFEFF1F2),
                  disabledForegroundColor: const Color(0xFF5F6570),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Invest Now',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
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

class _ProjectMetric extends StatelessWidget {
  const _ProjectMetric({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.fromLTRB(14, 8, 12, 8),
      decoration: BoxDecoration(
        color: emphasized ? const Color(0xFFFFF0E5) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: emphasized ? const Color(0xFFE87900) : const Color(0xFFDCE3E8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              color: emphasized
                  ? const Color(0xFF8B430A)
                  : const Color(0xFF5F6570),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: emphasized
                  ? const Color(0xFF8B430A)
                  : const Color(0xFF17202D),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
