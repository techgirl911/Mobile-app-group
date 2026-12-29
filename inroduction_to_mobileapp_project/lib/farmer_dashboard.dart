import 'package:material_ui/material_ui.dart';

import 'create_project_pitch.dart';
import 'farmer_project_detail.dart';

class FarmerDashboardScreen extends StatelessWidget {
  const FarmerDashboardScreen({super.key, this.kycPending = true});

  final bool kycPending;

  static const _projects = [
    _Project(
      name: 'Mbalmayo Cocoa Expansion',
      stage: 'Cycle stage: Flowering • Week 8',
      status: 'Approved',
      raised: '\$8,450',
      target: '\$10,000',
      percentage: 0.845,
      percentageLabel: '85% funded',
      progressColor: Color(0xFFE87900),
      statusBackground: Color(0xFFEAF4E9),
      statusColor: Color(0xFF0D5E3C),
    ),
    _Project(
      name: 'Bafoussam Maize & Soy',
      stage: 'Cycle stage: Harvest Prep • Week 14',
      status: 'Funded',
      raised: '\$10,000',
      target: '\$10,000',
      percentage: 1,
      percentageLabel: '100% funded',
      progressColor: Color(0xFFE87900),
      statusBackground: Color(0xFFEAF4E9),
      statusColor: Color(0xFF0D5E3C),
    ),
    _Project(
      name: 'Kribi Plantain Irrigation',
      stage: 'Cycle stage: Pitch Review',
      status: 'Under Review',
      raised: '\$0',
      target: '\$6,500',
      percentage: 0,
      percentageLabel: '0% funded',
      progressColor: Color(0xFFE87900),
      statusBackground: Color(0xFFFFEEE4),
      statusColor: Color(0xFF8B430A),
    ),
  ];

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
              const _DashboardStats(),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 49,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            CreateProjectPitchScreen(kycPending: kycPending),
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
                    '2026 Cycle',
                    style: TextStyle(
                      color: Color(0xFF5F6570),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              for (var i = 0; i < _projects.length; i++) ...[
                _ProjectCard(
                  project: _projects[i],
                  onTap: i == 1
                      ? () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => FarmerProjectDetailScreen(
                                kycPending: kycPending,
                              ),
                            ),
                          );
                        }
                      : null,
                ),
                if (i != _projects.length - 1) const SizedBox(height: 14),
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
    return Row(
      children: [
        Container(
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
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good morning,',
                style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
              ),
              SizedBox(height: 2),
              Text(
                'Samuel Tabi',
                style: TextStyle(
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
  const _DashboardStats();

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
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Capital Raised',
                  style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                ),
                SizedBox(height: 5),
                Text(
                  '\$18,450',
                  style: TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 25,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  '+14% this season',
                  style: TextStyle(
                    color: Color(0xFF0D5E3C),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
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
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active Projects',
                  style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                ),
                SizedBox(height: 5),
                Text(
                  '3',
                  style: TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 25,
                    height: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  '2 funded • 1 in review',
                  style: TextStyle(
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
