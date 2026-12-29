import 'package:material_ui/material_ui.dart';

import 'create_project_pitch.dart';
import 'post_farm_progress_update.dart';

class FarmerProjectDetailScreen extends StatelessWidget {
  const FarmerProjectDetailScreen({super.key, this.kycPending = false});

  final bool kycPending;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: SingleChildScrollView(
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
                  const Expanded(
                    child: Text(
                      'Bafoussam Maize & Soy',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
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
                            builder: (_) =>
                                const PostFarmProgressUpdateScreen(),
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
              const _FundingCard(),
              const SizedBox(height: 20),
              const Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      label: 'Cycle Duration',
                      value: '6 Months (Wk 14)',
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      label: 'Projected ROI',
                      value: '19.2% / cycle',
                      valueColor: Color(0xFF8B430A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      label: 'Est. Harvest Yield',
                      value: '14.2 metric tons',
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      label: 'Payout Date',
                      value: 'Feb 18, 2027',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const _ProgressTimeline(),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: const ValueKey('farmer-project-new-pitch'),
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
                  child: const Text(
                    'New Project Pitch',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FundingCard extends StatelessWidget {
  const _FundingCard();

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
          const Row(
            children: [
              Expanded(
                child: _LabelPill(
                  icon: Icons.check_circle_outline,
                  text: '100% Funded',
                  background: Color(0xFFEAF4E9),
                  foreground: Color(0xFF0D5E3C),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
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
          const Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  '\$10,000',
                  style: TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 25,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Flexible(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 2),
                  child: Text(
                    'Goal \$10,000 • 24 backers',
                    textAlign: TextAlign.right,
                    style: TextStyle(color: Color(0xFF5F6570), fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: const LinearProgressIndicator(
              value: 1,
              minHeight: 10,
              backgroundColor: Color(0xFFEFF1EF),
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE87900)),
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
  const _ProgressTimeline();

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
          const Row(
            children: [
              Expanded(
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
                '3 updates',
                style: TextStyle(
                  color: Color(0xFF5F6570),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          const _ProgressEntry(
            stage: 'Harvest Prep',
            date: 'Dec 21, 2026',
            detail:
                'First drying racks filled. Moisture levels\n'
                'tested at 14% across North Plot B.',
            dotColor: Color(0xFF0D5E3C),
            tagBackground: Color(0xFFFFEEE4),
            tagForeground: Color(0xFF8B430A),
            photoTop: 612,
          ),
          const _TimelineStem(height: 20),
          const _ProgressEntry(
            stage: 'Growth',
            date: 'Nov 12, 2026',
            detail:
                'Organic fertilizer top-dressing completed\n'
                'after steady November rains.',
            dotColor: Color(0xFF0D5E3C),
            tagBackground: Color(0xFFEAF4E9),
            tagForeground: Color(0xFF0D5E3C),
            photoTop: 805,
          ),
          const _TimelineStem(height: 20),
          const _ProgressEntry(
            stage: 'Planting',
            date: 'Sep 18, 2026',
            detail:
                'All 4.5 hectares seeded with certified\n'
                'hybrid maize and soy intercrop.',
            dotColor: Color(0xFFBFC9C0),
            tagBackground: Color(0xFFF0F2F2),
            tagForeground: Color(0xFF68716D),
          ),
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
