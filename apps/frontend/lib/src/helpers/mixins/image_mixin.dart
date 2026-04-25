import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

mixin ImageMixin {
  ImageProvider getImageProvider(
    String? url, {
    ImageProvider? placeholder,
    bool isNetwork = false,
    bool isBase64 = false,
    bool isFile = false,
    bool isAsset = false,
  }) {
    if (url == null || url.isEmpty) {
      if (placeholder != null) {
        return placeholder;
      } else {
        throw Exception('Image URL is null');
      }
    } else {
      if (isNetwork || url.startsWith('http')) {
        return NetworkImage(url);
      } else if (isBase64 || url.contains('base64,')) {
        final base64Image = url.split('base64,').last;
        return MemoryImage(base64Decode(base64Image));
      } else if (isAsset || url.startsWith('assets')) {
        return AssetImage(url);
      } else if (isFile) {
        return FileImage(File(url));
      } else {
        throw Exception('Invalid image type');
      }
    }
  }
}
