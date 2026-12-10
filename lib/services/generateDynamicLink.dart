class DynamicLinkGenerator {
  static const String _baseUrl = 'https://business.aflaosi.com';
  static const String _vendorPath = '/vendor';
  static const String _productPath = '/product';

  static String generateLink({
    required String vendorId,
    required String productId,
  }) {
    return '$_baseUrl$_vendorPath/$vendorId$_productPath/$productId';
  }

  static Map<String, String> parseLink(String link) {
    final Uri uri = Uri.parse(link);
    final List<String> pathSegments = uri.pathSegments;

    if (pathSegments.length < 4 || pathSegments[1] != 'vendor' || pathSegments[3] != 'product') {
      throw Exception('Invalid link format');
    }

    return {
      'vendorId': pathSegments[2],
      'productId': pathSegments[4],
    };
  }
}