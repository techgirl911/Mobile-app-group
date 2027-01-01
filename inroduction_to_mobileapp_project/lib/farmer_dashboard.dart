import 'package:material_ui/material_ui.dart';

import 'api_service.dart';
import 'create_project_pitch.dart';
import 'farmer_project_detail.dart';
import 'profile_payout_settings.dart';

class FarmerDashboardScreen extends StatefulWidget {
  const FarmerDashboardScreen({super.key, this.kycPending = true});

  final bool kycPending;

  @override
  State<FarmerDashboardScreen> createState() => _FarmerDashboardScreenState();
}

class _FarmerDashboardScreenState extends State<FarmerDashboardScreen> {
  List<dynamic> _projects = [];
  bool _loading = true;

  bool get kycPending => widget.kycPending;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await Api.get('/projects');
      if (!mounted) return;
      setState(
        () => _projects = (data['projects'] as List)
            .where((p) => '${p['farmer_id']}' == '${Api.user?['id']}')
            .toList(),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  double _number(dynamic value) => double.tryParse('$value') ?? 0;

  _Project _toCard(dynamic p) {
    final raised = _number(p['raised_amount']);
    final target = _number(p['funding_goal']);
    final part = target == 0 ? 0.0 : (raised / target).clamp(0.0, 1.0);
    final review = p['status'] == 'pending_review';
    return _Project(
      name: '${p['title']}',
      stage: '${p['category']} • ${p['location']}',
      status: switch ('${p['status']}') {
        'pending_review' => 'Under Review',
        'funding' => 'Approved',
        'funded' => 'Funded',
        'harvested' => 'Harvested',
        'settled' => 'Settled',
        _ => '${p['status']}',
      },
      raised: '\$${raised.toStringAsFixed(0)}',
      target: '\$${target.toStringAsFixed(0)}',
      percentage: part,
      percentageLabel: '${(part * 100).round()}% funded',
      progressColor: const Color(0xFFE87900),
      statusBackground: review
          ? const Color(0xFFFFEEE4)
          : const Color(0xFFEAF4E9),
      statusColor: review ? const Color(0xFF8B430A) : const Color(0xFF0D5E3C),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DashboardHeader(kycPending: kycPending),
              const SizedBox(height: 21),
              _DashboardStats(
                raised:
                    '\$${_projects.fold<double>(0, (sum, p) => sum + _number(p['raised_amount'])).toStringAsFixed(0)}',
                count: '${_projects.length}',
                detail:
                    '${_projects.where((p) => p['status'] == 'funded').length} funded • '
                    '${_projects.where((p) => p['status'] == 'pending_review').length} in review',
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 49,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute<void>(
                            builder: (_) => CreateProjectPitchScreen(
                              kycPending: kycPending,
                            ),
                          ),
                        )
                        .then((_) => _load());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF075E4D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, size: 21),
                      SizedBox(width: 8),
                      Text(
                        'New Project Pitch',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 21),
              const Row(
                children: [
                  Expanded(
                    child: Text(
                      'Your projects',
                      style: TextStyle(
                        color: Color(0xFF17202D),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    'All cycles',
                    style: TextStyle(
                      color: Color(0xFF5F6570),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else if (_projects.isEmpty)
                const Text('No projects yet.'),
              for (final p in _projects) ...[
                _ProjectCard(
                  project: _toCard(p),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FarmerProjectDetailScreen(
                          kycPending: kycPending,
                          projectId: int.parse('${p['id']}'),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.kycPending});

  final bool kycPending;

  @override
  Widget build(BuildContext context) {
    void openProfile() {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const ProfilePayoutSettingsScreen(),
        ),
      );
    }

    return Row(
      children: [
        GestureDetector(
          onTap: openProfile,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4E9),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE1E6E3)),
            ),
            child: const Icon(
              Icons.agriculture_outlined,
              color: Color(0xFF0D5E3C),
              size: 23,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: openProfile,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Good morning,',
                  style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  '${Api.user?['full_name'] ?? 'Farmer'}',
                  style: const TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 19,
                    height: 1.05,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: kycPending
                ? const Color(0xFFFFEEE4)
                : const Color(0xFFEAF4E9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                kycPending ? Icons.schedule_outlined : Icons.verified_outlined,
                size: 14,
                color: kycPending
                    ? const Color(0xFF8B430A)
                    : const Color(0xFF0D715C),
              ),
              const SizedBox(width: 5),
              Text(
                kycPending ? 'KYC Pending' : 'KYC Verified',
                style: TextStyle(
                  color: kycPending
                      ? const Color(0xFF8B430A)
                      : const Color(0xFF0D715C),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashboardStats extends StatelessWidget {
  const _DashboardStats({
    required this.raised,
    required this.count,
    required this.detail,
  });

  final String raised;
  final String count;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Capital Raised',
                  style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                ),
                const SizedBox(height: 5),
                Text(
                  raised,
                  style: const TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 25,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 70,
            color: const Color(0xFFE1E6E3),
            margin: const EdgeInsets.symmetric(horizontal: 18),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Active Projects',
                  style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                ),
                const SizedBox(height: 5),
                Text(
                  count,
                  style: const TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 25,
                    height: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  detail,
                  style: const TextStyle(
                    color: Color(0xFF5F6570),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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

class _Project {
  const _Project({
    required this.name,
    required this.stage,
    required this.status,
    required this.raised,
    required this.target,
    required this.percentage,
    required this.percentageLabel,
    required this.progressColor,
    required this.statusBackground,
    required this.statusColor,
  });

  final String name;
  final String stage;
  final String status;
  final String raised;
  final String target;
  final double percentage;
  final String percentageLabel;
  final Color progressColor;
  final Color statusBackground;
  final Color statusColor;
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project, this.onTap});

  final _Project project;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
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
                  child: Text(
                    project.name,
                    style: const TextStyle(
                      color: Color(0xFF17202D),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: project.statusBackground,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    project.status,
                    style: TextStyle(
                      color: project.statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                project.stage,
                style: const TextStyle(color: Color(0xFF5F6570), fontSize: 12),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${project.raised} / ${project.target}',
                    style: const TextStyle(
                      color: Color(0xFF17202D),
                      fontSize: 13,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                Text(
                  project.percentageLabel,
                  style: TextStyle(
                    color: project.percentage == 0
                        ? const Color(0xFF5F6570)
                        : const Color(0xFF8B430A),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: project.percentage,
                minHeight: 10,
                backgroundColor: const Color(0xFFEFF1EF),
                valueColor: AlwaysStoppedAnimation<Color>(
                  project.progressColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
