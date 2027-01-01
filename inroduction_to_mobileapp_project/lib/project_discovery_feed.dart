import 'package:material_ui/material_ui.dart';

import 'api_service.dart';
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

  List<_DiscoveryProject> _projects = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await Api.get('/projects');
      final rawList = data is Map && data['projects'] is List
          ? data['projects'] as List<dynamic>
          : <dynamic>[];

      final loaded = rawList
          .whereType<Map<String, dynamic>>()
          .map(_DiscoveryProject.fromJson)
          .toList();

      if (!mounted) return;
      setState(() {
        _projects = loaded;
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

  List<_DiscoveryProject> get _visibleProjects {
    return _projects.where((project) {
      final matchesCategory =
          _selectedCategory == 'All' ||
          project.category.toLowerCase() == _selectedCategory.toLowerCase();
      final query = _search.trim().toLowerCase();
      final matchesSearch =
          query.isEmpty ||
          project.name.toLowerCase().contains(query) ||
          project.region.toLowerCase().contains(query) ||
          project.farmer.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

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
            Expanded(child: _buildBody()),
          ],
        ),
      ),
      bottomNavigationBar: InvestorBottomNavigationBar(
        selectedTab: InvestorNavTab.discover,
        onSelected: _onNavigationSelected,
      ),
    );
  }

  Widget _buildBody() {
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
                style: const TextStyle(
                  color: Color(0xFF5F6570),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadProjects,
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

    if (_visibleProjects.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadProjects,
        color: const Color(0xFF0D5E3C),
        child: ListView(
          children: const [
            SizedBox(height: 100),
            Center(
              child: Text(
                'No matching projects found.',
                style: TextStyle(
                  color: Color(0xFF5F6570),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadProjects,
      color: const Color(0xFF0D5E3C),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        itemCount: _visibleProjects.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final project = _visibleProjects[index];
          return _DiscoveryProjectCard(
            project: project,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      ProjectDetailKycPendingScreen(projectId: project.id),
                ),
              );
            },
          );
        },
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
    required this.id,
    required this.name,
    required this.farmer,
    required this.region,
    required this.cycle,
    required this.raised,
    required this.goal,
    required this.funded,
    required this.progress,
    required this.category,
  });

  final int id;
  final String name;
  final String farmer;
  final String region;
  final String cycle;
  final String raised;
  final String goal;
  final String funded;
  final double progress;
  final String category;

  factory _DiscoveryProject.fromJson(Map<String, dynamic> json) {
    final raisedVal = double.tryParse('${json['raised_amount'] ?? 0}') ?? 0;
    final goalVal = double.tryParse('${json['funding_goal'] ?? 0}') ?? 0;
    final progressVal = goalVal > 0 ? (raisedVal / goalVal).clamp(0.0, 1.0) : 0.0;
    final pct = (progressVal * 100).round();
    final cycleMonths = json['cycle_months'] ?? 0;
    final status = '${json['status'] ?? ''}'.replaceAll('_', ' ');

    return _DiscoveryProject(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      name: '${json['title'] ?? 'Untitled Project'}',
      farmer: '${json['farmer_name'] ?? 'Farmer'}',
      region: '${json['location'] ?? json['farmer_city'] ?? 'Unknown'}',
      cycle: '$cycleMonths mos cycle',
      raised: '\$${raisedVal.toStringAsFixed(0)}',
      goal: '\$${goalVal.toStringAsFixed(0)}',
      funded: status.isNotEmpty ? '$pct% • $status' : '$pct%',
      progress: progressVal,
      category: '${json['category'] ?? 'Crops'}',
    );
  }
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
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Container(
                height: 156,
                width: double.infinity,
                color: const Color(0xFFEAF4E9),
                child: const Center(
                  child: Icon(
                    Icons.eco_outlined,
                    size: 48,
                    color: Color(0xFF0D5E3C),
                  ),
                ),
              ),
            ),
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
