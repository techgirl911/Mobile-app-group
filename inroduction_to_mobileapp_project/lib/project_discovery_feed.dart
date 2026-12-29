import 'package:material_ui/material_ui.dart';

import 'investor_bottom_nav.dart';
import 'investor_portfolio_dashboard.dart';
import 'profile_payout_settings.dart';
import 'project_detail_kyc_pending.dart';
import 'wallet_transaction_screen.dart';

class ProjectDiscoveryFeedScreen extends StatefulWidget {
  const ProjectDiscoveryFeedScreen({super.key});

  @override
  State<ProjectDiscoveryFeedScreen> createState() =>
      _ProjectDiscoveryFeedScreenState();
}

class _ProjectDiscoveryFeedScreenState
    extends State<ProjectDiscoveryFeedScreen> {
  static const _categories = [
    'All',
    'Crops',
    'Poultry',
    'Livestock',
    'Dairy',
    'Fisheries',
    'Beekeeping',
  ];
  String _selectedCategory = 'All';
  String _search = '';

  List<_DiscoveryProject> get _visibleProjects {
    return _projects.where((project) {
      final matchesCategory =
          _selectedCategory == 'All' || project.category == _selectedCategory;
      final query = _search.trim().toLowerCase();
      final matchesSearch =
          query.isEmpty ||
          project.name.toLowerCase().contains(query) ||
          project.region.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  static const _projects = [
    _DiscoveryProject(
      name: 'Mbalmayo Cocoa Expansion',
      farmer: 'Samuel Tabi',
      region: 'Centre Region',
      cycle: '6 mos cycle',
      raised: '\$8,450',
      goal: '\$10,000',
      funded: '85% • 9 days left',
      progress: 0.85,
      category: 'Crops',
      imageTop: 213,
    ),
    _DiscoveryProject(
      name: 'Douala Free-Range Poultry',
      farmer: 'Clarisse Mbarga',
      region: 'Littoral',
      cycle: '4 mos cycle',
      raised: '\$3,100',
      goal: '\$5,000',
      funded: '62% • 14 days left',
      progress: 0.62,
      category: 'Poultry',
      imageTop: 526,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Column(
                children: [
                  const _DiscoveryHeader(),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 48,
                    child: TextField(
                      onChanged: (value) => setState(() => _search = value),
                      style: const TextStyle(
                        color: Color(0xFF17202D),
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search crops, regions, or farmers...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF89918D),
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          size: 21,
                          color: Color(0xFF5F6B62),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: const BorderSide(
                            color: Color(0xFFDCE3E8),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: const BorderSide(
                            color: Color(0xFF0D715C),
                            width: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 36,
                    width: double.infinity,
                    child: SingleChildScrollView(
                      key: const ValueKey('discovery-categories'),
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          for (var i = 0; i < _categories.length; i++) ...[
                            _CategoryChip(
                              label: _categories[i],
                              selected: _selectedCategory == _categories[i],
                              onTap: () => setState(
                                () => _selectedCategory = _categories[i],
                              ),
                            ),
                            if (i != _categories.length - 1)
                              const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            Expanded(
              child: _visibleProjects.isEmpty
                  ? const Center(
                      child: Text(
                        'No matching projects found.',
                        style: TextStyle(
                          color: Color(0xFF5F6570),
                          fontSize: 14,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      itemCount: _visibleProjects.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final project = _visibleProjects[index];
                        return _DiscoveryProjectCard(
                          project: project,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    const ProjectDetailKycPendingScreen(),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: InvestorBottomNavigationBar(
        selectedTab: InvestorNavTab.discover,
        onSelected: _onNavigationSelected,
      ),
    );
  }

  void _onNavigationSelected(InvestorNavTab tab) {
    if (tab == InvestorNavTab.portfolio) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => const InvestorPortfolioDashboardScreen(),
        ),
      );
      return;
    }
    if (tab == InvestorNavTab.wallet) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => const WalletTransactionScreen(),
        ),
      );
      return;
    }
    if (tab == InvestorNavTab.profile) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const ProfilePayoutSettingsScreen(),
        ),
      );
      return;
    }
    if (tab != InvestorNavTab.discover) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${tab.name} is not available yet.')),
      );
    }
  }
}

class _DiscoveryHeader extends StatelessWidget {
  const _DiscoveryHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0E0),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: const Color(0xFFE1E6E3)),
          ),
          child: const Center(
            child: Icon(Icons.spa, size: 19, color: Color(0xFFE87900)),
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Discover Farms',
                style: TextStyle(
                  color: Color(0xFF17202D),
                  fontSize: 20,
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Vetted seasonal opportunities',
                style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF4E9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 15,
                color: Color(0xFF0D5E3C),
              ),
              SizedBox(width: 6),
              Text(
                '\$1,240',
                style: TextStyle(
                  color: Color(0xFF0D5E3C),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? const Color(0xFF0D5E3C) : Colors.white,
          foregroundColor: selected ? Colors.white : const Color(0xFF17202D),
          side: BorderSide(
            color: selected ? const Color(0xFF0D5E3C) : const Color(0xFFDCE3E8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _DiscoveryProject {
  const _DiscoveryProject({
    required this.name,
    required this.farmer,
    required this.region,
    required this.cycle,
    required this.raised,
    required this.goal,
    required this.funded,
    required this.progress,
    required this.category,
    required this.imageTop,
  });

  final String name;
  final String farmer;
  final String region;
  final String cycle;
  final String raised;
  final String goal;
  final String funded;
  final double progress;
  final String category;
  final double imageTop;
}

class _DiscoveryProjectCard extends StatelessWidget {
  const _DiscoveryProjectCard({required this.project, this.onTap});

  final _DiscoveryProject project;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFDCE3E8)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ReferenceFeedPhoto(imageTop: project.imageTop),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    style: const TextStyle(
                      color: Color(0xFF17202D),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${project.farmer} • ${project.region} • ${project.cycle}',
                    style: const TextStyle(
                      color: Color(0xFF5F6570),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${project.raised} / ${project.goal}',
                          style: const TextStyle(
                            color: Color(0xFF17202D),
                            fontSize: 13,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                      Text(
                        project.funded,
                        style: const TextStyle(
                          color: Color(0xFF8B430A),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: LinearProgressIndicator(
                      value: project.progress,
                      minHeight: 9,
                      backgroundColor: const Color(0xFFEFF1EF),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFFE87900),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReferenceFeedPhoto extends StatelessWidget {
  const _ReferenceFeedPhoto({required this.imageTop});

  final double imageTop;

  static const _source = 'lib/assets/project discovery feed screen.png';
  static const _sourceWidth = 390.0;
  static const _sourceHeight = 916.0;
  static const _sourceLeft = 20.0;
  static const _sourcePhotoWidth = 350.0;
  static const _sourcePhotoHeight = 176.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = constraints.maxWidth / _sourcePhotoWidth;
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: SizedBox(
            height: _sourcePhotoHeight * scale,
            width: double.infinity,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  left: -_sourceLeft * scale,
                  top: -imageTop * scale,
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
