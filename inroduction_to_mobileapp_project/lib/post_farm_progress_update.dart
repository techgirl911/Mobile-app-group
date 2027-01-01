import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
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
  final _captionController = TextEditingController();
  final _picker = ImagePicker();

  String _selectedStage = 'Planting';
  Uint8List? _photoBytes;
  String? _photoName;
  bool _isSubmitting = false;
  int _captionLength = 0;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;

      final bytes = await picked.readAsBytes();
      if (!mounted) return;

      final rawName = picked.name.trim();
      final fileName = rawName.isNotEmpty
          ? rawName
          : 'update_${DateTime.now().millisecondsSinceEpoch}.jpg';

      setState(() {
        _photoBytes = bytes;
        _photoName = fileName;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not pick photo: $e')),
      );
    }
  }

  void _removePhoto() {
    setState(() {
      _photoBytes = null;
      _photoName = null;
    });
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
      if (_photoBytes != null && _photoName != null) {
        final fields = <String, String>{
          if (widget.projectId != null) 'project_id': '${widget.projectId}',
          'stage': _selectedStage.toLowerCase(),
          'caption': description,
        };
        await Api.upload(
          '/updates',
          fields: fields,
          files: <String, (Uint8List, String)>{
            'photo': (_photoBytes!, _photoName!),
          },
        );
      } else {
        final payload = <String, dynamic>{
          if (widget.projectId != null) 'project_id': widget.projectId,
          'stage': _selectedStage.toLowerCase(),
          'caption': description,
        };
        await Api.post('/updates', payload);
      }

      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Progress update published.')),
      );
      Navigator.of(context).maybePop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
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
                child: _UpdateFormCard(
                  selectedStage: _selectedStage,
                  onStageSelected: (stage) =>
                      setState(() => _selectedStage = stage),
                  photoBytes: _photoBytes,
                  photoName: _photoName,
                  onRemovePhoto: _removePhoto,
                  onTakePhoto: () => _pickPhoto(ImageSource.camera),
                  onPickGallery: () => _pickPhoto(ImageSource.gallery),
                  captionController: _captionController,
                  captionLength: _captionLength,
                  onCaptionChanged: (text) =>
                      setState(() => _captionLength = text.length),
                  enabled: !_isSubmitting,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: SizedBox(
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
            ),
          ],
        ),
      ),
    );
  }
}

class _UpdateFormCard extends StatelessWidget {
  const _UpdateFormCard({
    required this.selectedStage,
    required this.onStageSelected,
    required this.photoBytes,
    required this.photoName,
    required this.onRemovePhoto,
    required this.onTakePhoto,
    required this.onPickGallery,
    required this.captionController,
    required this.captionLength,
    required this.onCaptionChanged,
    required this.enabled,
  });

  final String selectedStage;
  final ValueChanged<String> onStageSelected;
  final Uint8List? photoBytes;
  final String? photoName;
  final VoidCallback onRemovePhoto;
  final VoidCallback onTakePhoto;
  final VoidCallback onPickGallery;
  final TextEditingController captionController;
  final int captionLength;
  final ValueChanged<String> onCaptionChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoBytes != null;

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
              if (hasPhoto && photoName != null)
                Flexible(
                  child: Text(
                    photoName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF0D5E3C),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (hasPhoto)
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: Image.memory(
                    photoBytes!,
                    width: double.infinity,
                    height: 177,
                    fit: BoxFit.cover,
                  ),
                ),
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
                  onPressed: enabled ? onTakePhoto : () {},
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MediaActionButton(
                  icon: Icons.photo_library_outlined,
                  label: 'Gallery',
                  onPressed: enabled ? onPickGallery : () {},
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
              hintText: 'Describe field progress, crop/flock status, or harvest prep...',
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