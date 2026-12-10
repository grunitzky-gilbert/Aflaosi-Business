enum VideoPlatform { tiktok, instagram, youtube, invalid, empty }

class VideoUrlHelper {
  /// Detects the platform type from a raw string URL
  static VideoPlatform getPlatform(String url) {
    if (url.trim().isEmpty) return VideoPlatform.empty;
    final clean = url.trim().toLowerCase();

    if (clean.contains('tiktok.com')) {
      return VideoPlatform.tiktok;
    } else if (clean.contains('instagram.com')) {
      return VideoPlatform.instagram;
    } else if (clean.contains('youtube.com') || clean.contains('youtu.be')) {
      return VideoPlatform.youtube;
    }
    return VideoPlatform.invalid;
  }

  /// Converts standard URLs into embed-friendly URLs
  static String getEmbedUrl(String url) {
    final clean = url.trim();

    // YouTube Shorts & standard video conversion
    if (clean.contains('youtu.be/')) {
      final videoId = clean.split('youtu.be/').last.split('?').first;
      return 'https://www.youtube.com/embed/$videoId';
    } else if (clean.contains('youtube.com/watch?v=')) {
      final videoId = Uri.parse(clean).queryParameters['v'];
      return 'https://www.youtube.com/embed/$videoId';
    } else if (clean.contains('youtube.com/shorts/')) {
      final videoId = clean.split('youtube.com/shorts/').last.split('?').first;
      return 'https://www.youtube.com/embed/$videoId';
    }

    // TikTok and Instagram links
    return clean;
  }
}