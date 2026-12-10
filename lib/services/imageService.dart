import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImagePickerWidget extends StatefulWidget {
  final Function(dynamic file) onSend;

  const ImagePickerWidget({super.key, required this.onSend});

  @override
  State<ImagePickerWidget> createState() => _ImagePickerWidgetState();
}

class _ImagePickerWidgetState extends State<ImagePickerWidget> {
  final ImagePicker _picker = ImagePicker();
  OverlayEntry? _overlayEntry;
  dynamic _imageFile;

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        _imageFile = kIsWeb ? picked : File(picked.path);
      });
      _showOverlay();
    }
  }

  void _showOverlay() {
    _overlayEntry = OverlayEntry(
      builder: (context) => Material(
        color: Colors.black.withOpacity(0.7),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 250,
                height: 250,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: kIsWeb
                      ? Image.network((_imageFile as XFile).path, fit: BoxFit.cover)
                      : Image.file(_imageFile as File, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.orange, size: 32),
                    onPressed: _pickImage,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red, size: 32),
                    onPressed: () {
                      _removeImage();
                      _overlayEntry?.remove();
                      _overlayEntry = null;
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Colors.green, size: 32),
                    onPressed: () {
                      _sendImage();
                      _overlayEntry?.remove();
                      _overlayEntry = null;
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeImage() {
    setState(() {
      _imageFile = null;
    });
  }

  void _sendImage() {
    if (_imageFile != null) {
      widget.onSend(_imageFile!);
      _removeImage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.image, color: Colors.deepPurple),
      onPressed: _pickImage,
    );
  }
}
