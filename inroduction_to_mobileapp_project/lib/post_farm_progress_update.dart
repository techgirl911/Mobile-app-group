import 'package:material_ui/material_ui.dart';

import 'api_service.dart';

class PostFarmProgressUpdateScreen extends StatefulWidget {
  const PostFarmProgressUpdateScreen({super.key, this.projectId});

  final int? projectId;

  @override
  State<PostFarmProgressUpdateScreen> createState() =>
      _PostFarmProgressUpdateScreenState();
}

class _PostFarmProgressUpdateScreenState
    extends State<PostFarmProgressUpdateScreen> {
  final _captionController = TextEditingController(
    text:
        'Harvesting North Plot B today. Golden maize cobs are drying cleanly '
        'ahead of buyer pickup next Monday.',
  );

  String _selectedStage = 'Harvest';
  bool _photoAttached = true;
  bool _isSubmitting = false;
  late int _captionLength;

  @override
  void initState() {
    super.initState();
    _captionLength = _captionController.text.length;
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFB),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Row(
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
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Post Progress Update',
                        style: TextStyle(
                          color: Color(0xFF17202D),
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  children: [
                    const _OfflineDraftBanner(),
                    const SizedBox(height: 20),
                    _UpdateFormCard(
                      selectedStage: _selectedStage,
                      onStageSelected: (stage) =>
                          setState(() => _selectedStage = stage),
                      photoAttached: _photoAttached,
                      onRemovePhoto: () =>
                          setState(() => _photoAttached = false),
                      onAddPhoto: _showPickerMessage,
                      captionController: _captionController,
                      captionLength: _captionLength,
                      onCaptionChanged: (text) =>
                          setState(() => _captionLength = text.length),
                      enabled: !_isSubmitting,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _publishUpdate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF075E4D),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: const Color(0xFFF0F2F2),
                        disabledForegroundColor: const Color(0xFF5F6570),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Publish Update',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'If signal drops, your update will\n'
                    'sync automatically once online.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF5F6570),
                      fontSize: 12,
                      height: 1.35,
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

  void _showPickerMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Photo picker is not connected yet.')),
    );
  }

  Future<void> _publishUpdate() async {
    if (_isSubmitting) return;

    final description = _captionController.text.trim();
    if (description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an update caption.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final payload = <String, dynamic>{
        if (widget.projectId != null) 'project_id': widget.projectId,
        'stage': _selectedStage,
        'description': description,
        'has_photo': _photoAttached,
      };

      await Api.post('/updates', payload);

      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Progress update published.')),
      );
      Navigator.of(context).maybePop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }
}

class _OfflineDraftBanner extends StatelessWidget {
  const _OfflineDraftBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEE4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.offline_pin_outlined, size: 17, color: Color(0xFF8B430A)),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Offline draft saved locally',
              style: TextStyle(
                color: Color(0xFF8B430A),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            '2m ago',
            style: TextStyle(color: Color(0xFF8B430A), fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _UpdateFormCard extends StatelessWidget {
  const _UpdateFormCard({
    required this.selectedStage,
    required this.onStageSelected,
    required this.photoAttached,
    required this.onRemovePhoto,
    required this.onAddPhoto,
    required this.captionController,
    required this.captionLength,
    required this.onCaptionChanged,
    required this.enabled,
  });

  final String selectedStage;
  final ValueChanged<String> onStageSelected;
  final bool photoAttached;
  final VoidCallback onRemovePhoto;
  final VoidCallback onAddPhoto;
  final TextEditingController captionController;
  final int captionLength;
  final ValueChanged<String> onCaptionChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE1E6E3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Farm cycle stage',
            style: TextStyle(
              color: Color(0xFF17202D),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final stage in const ['Planting', 'Growth', 'Harvest']) ...[
                Expanded(
                  child: _StageButton(
                    label: stage,
                    selected: stage == selectedStage,
                    onTap: enabled ? () => onStageSelected(stage) : () {},
                  ),
                ),
                if (stage != 'Harvest') const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 21),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Field photo',
                  style: TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                photoAttached ? 'Auto-compressed (180 KB)' : '',
                style: const TextStyle(
                  color: Color(0xFF0D5E3C),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (photoAttached)
            Stack(
              children: [
                const _FarmPhotoPreview(),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: enabled ? onRemovePhoto : null,
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 32,
                        height: 32,
                        child: Icon(
                          Icons.close,
                          size: 19,
                          color: Color(0xFF17202D),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            Container(
              width: double.infinity,
              height: 177,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAF8),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: const Color(0xFFDCE3E8)),
              ),
              child: const Center(
                child: Icon(
                  Icons.add_a_photo_outlined,
                  color: Color(0xFF68716D),
                  size: 28,
                ),
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MediaActionButton(
                  icon: Icons.camera_alt_outlined,
                  label: 'Take Photo',
                  onPressed: enabled ? onAddPhoto : () {},
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MediaActionButton(
                  icon: Icons.photo_library_outlined,
                  label: 'Gallery',
                  onPressed: enabled ? onAddPhoto : () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Update caption',
                  style: TextStyle(
                    color: Color(0xFF17202D),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '$captionLength / 240',
                style: const TextStyle(color: Color(0xFF5F6570), fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 7),
          TextField(
            controller: captionController,
            enabled: enabled,
            maxLength: 240,
            maxLines: 3,
            onChanged: onCaptionChanged,
            style: const TextStyle(
              color: Color(0xFF17202D),
              fontSize: 14,
              height: 1.4,
            ),
            decoration: InputDecoration(
              counterText: '',
              contentPadding: const EdgeInsets.all(13),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFDCE3E8)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF0D715C),
                  width: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StageButton extends StatelessWidget {
  const _StageButton({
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
      height: 44,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: selected
              ? const Color(0xFF0D5E3C)
              : const Color(0xFFF0F2F2),
          foregroundColor: selected ? Colors.white : const Color(0xFF17202D),
          side: BorderSide(
            color: selected ? const Color(0xFF0D5E3C) : const Color(0xFFE1E6E3),
          ),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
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

class _MediaActionButton extends StatelessWidget {
  const _MediaActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF17202D),
          side: const BorderSide(color: Color(0xFFDCE3E8)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: const Color(0xFF0D5E3C)),
            const SizedBox(width: 7),
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

class _FarmPhotoPreview extends StatelessWidget {
  const _FarmPhotoPreview();

  static const _source = 'lib/assets/post farm progress update screen.png';
  static const _sourceWidth = 390.0;
  static const _sourceHeight = 884.0;
  static const _sourceLeft = 42.0;
  static const _sourceTop = 282.0;
  static const _sourcePhotoWidth = 306.0;
  static const _sourcePhotoHeight = 176.0;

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
