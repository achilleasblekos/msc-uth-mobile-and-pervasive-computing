import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import './image_card.dart';

class ImagePickerInput extends StatelessWidget {
  final List<String> images;
  final Function(String base64Image) onImageAdded;
  final Function(int index) onImageRemoved;
  final bool allowAddingImages;
  final bool canDeleteImages;

  const ImagePickerInput({
    super.key,
    required this.images,
    required this.onImageAdded,
    required this.onImageRemoved,
    this.allowAddingImages = true,
    this.canDeleteImages = true,
  });

  Future<void> _pickImage(ImageSource source, BuildContext context) async {
    final picker = ImagePicker();
    try {
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        final base64Image = base64Encode(bytes);
        onImageAdded(base64Image);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not pick image: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (images.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(images.length, (index) {
                return Padding(
                  padding: const EdgeInsets.only(
                    right: 8.0,
                    bottom: 4.0,
                    top: 4.0,
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ImageCard(
                        base64: images[index],
                        width: 100,
                        height: 100,
                        borderRadius: 8,
                      ),
                      if (canDeleteImages)
                        Positioned(
                          top: -12,
                          right: -12,
                          child: Material(
                            color: Colors.transparent,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const CircleAvatar(
                                backgroundColor: Colors.black54,
                                radius: 12,
                                child: Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                              onPressed: () => onImageRemoved(index),
                              tooltip: 'Remove Image',
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),
          ),
        if (images.isEmpty && !allowAddingImages)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text('No images available.'),
          ),
        if (allowAddingImages)
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              IconButton(
                icon: const Icon(Icons.photo_library_outlined),
                onPressed: () => _pickImage(ImageSource.gallery, context),
                tooltip: 'Pick from Gallery',
                iconSize: 28,
              ),
              IconButton(
                icon: const Icon(Icons.camera_alt_outlined),
                onPressed: () => _pickImage(ImageSource.camera, context),
                tooltip: 'Take a Photo',
                iconSize: 28,
              ),
            ],
          ),
      ],
    );
  }
}
