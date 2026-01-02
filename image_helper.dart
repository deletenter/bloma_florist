import 'package:image_picker/image_picker.dart';

class ImageHelper {
  final ImagePicker _picker = ImagePicker();

  // This single function can be used by Portfolio, Products, or Profile
  Future<String?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70, // Reduces size for faster uploads
      );
      return image?.path; // Returns the file path if selected, otherwise null
    } catch (e) {
      print("Error picking image: $e");
      return null;
    }
  }

  // Optional: Add a function for the Camera
  Future<String?> takePhoto() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
    return photo?.path;
  }
}