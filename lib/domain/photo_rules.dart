/// Rules for place photos, kept in one place and easy to test.
class PhotoRules {
  const PhotoRules._();

  static const maxPhotos = 4;
  static const maxBytes = 8 * 1024 * 1024;
  static const _host = 'https://res.cloudinary.com/';

  static bool canAdd(int count) => count < maxPhotos;

  /// Only secure Cloudinary addresses are accepted.
  static bool isValidUrl(String url) =>
      url.startsWith(_host) && !url.contains(' ') && url.length < 500;

  /// Keeps valid, different addresses only, at most [maxPhotos].
  static List<String> clean(Iterable<dynamic> raw) {
    final out = <String>[];
    for (final v in raw) {
      if (v is String && isValidUrl(v) && !out.contains(v)) out.add(v);
      if (out.length == maxPhotos) break;
    }
    return out;
  }

  static List<String> add(List<String> urls, String url) =>
      urls.contains(url) ? List.of(urls) : [...urls, url];

  static List<String> remove(List<String> urls, String url) =>
      urls.where((u) => u != url).toList();

  /// Moves a photo to the front, so it becomes the main photo.
  static List<String> makeMain(List<String> urls, String url) =>
      urls.contains(url) ? [url, ...urls.where((u) => u != url)] : List.of(urls);

  /// Asks Cloudinary for a smaller, optimized picture (added to the address).
  static String optimize(String url, {int width = 900}) {
    const marker = '/upload/';
    final i = url.indexOf(marker);
    if (!isValidUrl(url) || i < 0) return url;
    final start = i + marker.length;
    final rest = url.substring(start);
    if (rest.startsWith('w_')) return url;
    return '${url.substring(0, start)}w_$width,c_limit,q_auto,f_auto/$rest';
  }
}