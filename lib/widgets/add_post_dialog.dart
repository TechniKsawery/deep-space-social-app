import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nav_bars/classses/post_class.dart';
import 'package:nav_bars/l10n/app_localizations.dart';

// Dodajemy informację o obrazku do klasy Post (tymczasowo)
class PostWithImage extends Post {
  final File? imageFile;
  PostWithImage({
    required super.title,
    required super.subtitle,
    required super.icon,
    required super.iconColor,
    this.imageFile,
  });
}

const _presetIcons = [
  Icons.note_outlined,
  Icons.star_border,
  Icons.notifications_outlined,
  Icons.favorite_border,
  Icons.warning_amber_outlined,
  Icons.lightbulb_outline,
];

const _presetColors = [
  Colors.blueAccent,
  Colors.green,
  Colors.orange,
  Colors.red,
  Colors.purple,
  Colors.teal,
];

class AddPostDialog extends StatefulWidget {
  final Function(PostWithImage)? onAdd;
  const AddPostDialog({super.key, this.onAdd});

  @override
  State<AddPostDialog> createState() => _AddPostDialogState();
}

class _AddPostDialogState extends State<AddPostDialog> {
  final _titleCtrl = TextEditingController();
  final _subtitleCtrl = TextEditingController();
  int _selectedIcon = 0;
  int _selectedColor = 0;
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subtitleCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image != null) {
      setState(() => _selectedImage = File(image.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(l10n.newPost),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: InputDecoration(
                labelText: l10n.postTitle,
                border: const OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _subtitleCtrl,
              decoration: InputDecoration(
                labelText: l10n.postDescription,
                border: const OutlineInputBorder(),
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 20),
            Text(l10n.imageOptional, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Theme.of(context).colorScheme.outline),
                ),
                child: _selectedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_selectedImage!, fit: BoxFit.cover),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add_a_photo_outlined, size: 40),
                          const SizedBox(height: 8),
                          Text(l10n.clickToAddImage),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 20),
            Text(l10n.iconLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              spacing: 4,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_presetIcons.length, (i) {
                final selected = _selectedIcon == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedIcon = i),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: selected
                          ? _presetColors[_selectedColor].withValues(alpha: 0.2)
                          : Colors.transparent,
                      border: Border.all(
                        color: selected
                            ? _presetColors[_selectedColor]
                            : Colors.grey.shade300,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _presetIcons[i],
                      color: selected ? _presetColors[_selectedColor] : null,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            Text(l10n.colorLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              spacing: 4,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_presetColors.length, (i) {
                final selected = _selectedColor == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = i),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _presetColors[i],
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(
                              color: Theme.of(context).colorScheme.onSurface,
                              width: 3,
                            )
                          : null,
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            final title = _titleCtrl.text.trim();
            final subtitle = _subtitleCtrl.text.trim();
            if (title.isEmpty) return;

            final newPost = PostWithImage(
              title: title,
              subtitle: subtitle.isEmpty ? '' : subtitle,
              icon: _presetIcons[_selectedIcon],
              iconColor: _presetColors[_selectedColor],
              imageFile: _selectedImage,
            );

            if (widget.onAdd != null) {
              widget.onAdd!(newPost);
            }
            Navigator.pop(context);
          },
          child: Text(l10n.add),
        ),
      ],
    );
  }
}

