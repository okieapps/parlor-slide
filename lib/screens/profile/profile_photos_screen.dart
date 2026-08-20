import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../../services/profile_service.dart';

class ProfilePhotosScreen extends StatefulWidget {
  final List<String?> photoUrls;
  final ValueChanged<List<String?>> onChanged;
  final VoidCallback onNext;
  const ProfilePhotosScreen({super.key, required this.photoUrls, required this.onChanged, required this.onNext});

  @override
  State<ProfilePhotosScreen> createState() => _ProfilePhotosScreenState();
}

class _ProfilePhotosScreenState extends State<ProfilePhotosScreen> {
  final List<File?> _localFiles = List.filled(6, null);
  final List<bool> _uploading   = List.filled(6, false);

  Future<void> _pickPhoto(int index) async {
    final source = await _showSourcePicker();
    if (source == null) return;
    final file = await PSProfileService.pickImage(fromCamera: source == 'camera');
    if (file == null) return;
    setState(() { _localFiles[index] = file; _uploading[index] = true; });
    try {
      final url = await PSProfileService.uploadPhoto(file, index);
      final updated = List<String?>.from(widget.photoUrls);
      updated[index] = url;
      widget.onChanged(updated);
      final photos = updated.whereType<String>().toList();
      await PSProfileService.saveProfileData({'photos': photos, 'mainPhoto': photos.isNotEmpty ? photos[0] : null});
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    } finally {
      if (mounted) setState(() => _uploading[index] = false);
    }
  }

  Future<void> _removePhoto(int index) async {
    setState(() => _localFiles[index] = null);
    await PSProfileService.deletePhoto(index);
    final updated = List<String?>.from(widget.photoUrls);
    updated[index] = null;
    widget.onChanged(updated);
    await PSProfileService.saveProfileData({'photos': updated.whereType<String>().toList()});
  }

  Future<String?> _showSourcePicker() async {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: PSColors.bgElevated,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Column(mainAxisSize: MainAxisSize.min, children: [
        Container(margin: const EdgeInsets.only(top: 12, bottom: 8), width: 36, height: 4,
          decoration: BoxDecoration(color: PSColors.borderDefault, borderRadius: BorderRadius.circular(2))),
        ListTile(
          leading: const Icon(Icons.photo_library_outlined, color: PSColors.ember),
          title: Text('Choose from library', style: GoogleFonts.dmSans(color: PSColors.textPrimary)),
          onTap: () => Navigator.pop(context, 'gallery')),
        ListTile(
          leading: const Icon(Icons.camera_alt_outlined, color: PSColors.ember),
          title: Text('Take a photo', style: GoogleFonts.dmSans(color: PSColors.textPrimary)),
          onTap: () => Navigator.pop(context, 'camera')),
        const SizedBox(height: 16),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Add your best photos', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text('First photo is your main photo. Add up to 6.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 24),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.75),
            itemCount: 6,
            itemBuilder: (_, i) => _PhotoTile(
              index: i,
              localFile: _localFiles[i],
              networkUrl: widget.photoUrls[i],
              isUploading: _uploading[i],
              isMain: i == 0,
              onTap: () => widget.photoUrls[i] != null || _localFiles[i] != null ? _removePhoto(i) : _pickPhoto(i),
              onAdd: () => _pickPhoto(i),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: widget.onNext, child: const Text('Continue')),
        const SizedBox(height: 20),
      ]),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  final int index;
  final File? localFile;
  final String? networkUrl;
  final bool isUploading;
  final bool isMain;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  const _PhotoTile({required this.index, required this.localFile, required this.networkUrl, required this.isUploading, required this.isMain, required this.onTap, required this.onAdd});

  bool get hasPhoto => localFile != null || networkUrl != null;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: hasPhoto ? onTap : onAdd,
      child: Container(
        decoration: BoxDecoration(
          color: PSColors.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isMain && !hasPhoto ? PSColors.ember.withOpacity(0.4) : PSColors.borderSubtle, width: isMain && !hasPhoto ? 1.5 : 1)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Stack(fit: StackFit.expand, children: [
            if (localFile != null)
              Image.file(localFile!, fit: BoxFit.cover)
            else if (networkUrl != null)
              Image.network(networkUrl!, fit: BoxFit.cover)
            else
              Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.add_rounded, color: isMain ? PSColors.ember : PSColors.textMuted, size: 28),
                const SizedBox(height: 4),
                Text(isMain ? 'Main photo' : 'Add photo', textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(fontSize: 11, color: isMain ? PSColors.ember : PSColors.textMuted)),
              ]),
            if (isUploading)
              Container(color: Colors.black54, child: const Center(child: CircularProgressIndicator(color: PSColors.ember, strokeWidth: 2))),
            if (hasPhoto && !isUploading)
              Positioned(top: 6, right: 6,
                child: GestureDetector(onTap: onTap,
                  child: Container(width: 24, height: 24,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black54),
                    child: const Icon(Icons.close_rounded, color: Colors.white, size: 14)))),
            if (isMain && hasPhoto)
              Positioned(bottom: 6, left: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: PSColors.ember, borderRadius: BorderRadius.circular(20)),
                  child: Text('Main', style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w500, color: const Color(0xFF2A1206))))),
          ]),
        ),
      ),
    );
  }
}
