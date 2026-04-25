import 'dart:io';
import 'package:flutter_exif_rotation/flutter_exif_rotation.dart';
import 'package:image_picker/image_picker.dart';

final class CameraService {
  const CameraService();

  Future<File?> takePicture() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? picture = await picker.pickImage(source: ImageSource.camera);
      if (picture != null) {
        return await FlutterExifRotation.rotateImage(path: picture.path);
      }
      return null;
    } catch (error) {
      return null;
    }
  }

  Future<File?> getPictureFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? picture = await picker.pickImage(source: ImageSource.gallery);
      if (picture != null) {
        return await FlutterExifRotation.rotateImage(path: picture.path);
      }
      return null;
    } catch (error) {
      return null;
    }
  }
}
