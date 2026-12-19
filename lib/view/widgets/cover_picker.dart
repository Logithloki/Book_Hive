import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

typedef PickedCover = ({String name, Uint8List bytes});

Future<PickedCover?> pickCover(BuildContext context) async {
  try {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 2400,
      imageQuality: 83,
    );
    if (image == null) return null;
    if (await image.length() <= 5 * 1024 * 1024) {
      return (name: image.name, bytes: await image.readAsBytes());
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a cover smaller than 5 MB.')),
      );
    }
  } on Exception {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the selected image.')),
      );
    }
  }
  return null;
}
