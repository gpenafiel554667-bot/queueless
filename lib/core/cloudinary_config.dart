
class CloudinaryConfig {
  const CloudinaryConfig._();

  /// Your Cloudinary Cloud name.
  static const cloudName = 'fmwhuxl7';

  /// Your unsigned upload preset.
  static const uploadPreset = 'queueless_places_unsigned';

  static bool get isConfigured =>
      cloudName.isNotEmpty &&
      uploadPreset.isNotEmpty;

  static String get uploadUrl =>
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload';
}
