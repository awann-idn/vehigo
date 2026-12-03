import 'package:image_picker/image_picker.dart';

/// Media picker enforcing camera-only capture for inspections/checks,
/// while allowing gallery or camera for profile documents.
class MediaPickerService {
  MediaPickerService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Strictly captures from camera (gallery disallowed) for vehicle inspection/checks.
  Future<XFile?> pickInspectionPhoto() {
    return _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );
  }

  /// Allows gallery or camera for profile / verification document uploads.
  Future<XFile?> pickProfileDocument({
    ImageSource source = ImageSource.gallery,
  }) {
    return _picker.pickImage(
      source: source,
      imageQuality: 85,
    );
  }
}
