import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:business/services/api_calls.dart';

class ProductImageLoader {
  static final Map<String, List<Uint8List>> _imageCache = {};
  final call_api _api = call_api();

  Future<List<Uint8List>> loadImages(
    String productCode,
    String authToken,
  ) async {
    // Return cached images if available
    if (_imageCache.containsKey(productCode)) {
      return _imageCache[productCode]!;
    }

    try {
      final response = await _api.getProductImage(productCode, authToken);
      if (response['message'] == 'Image retrieved') {
        final images = [
          _api.convertBufferToUint8List(response['produc_front_images']),
          _api.convertBufferToUint8List(response['produc_back_images']),
          _api.convertBufferToUint8List(response['produc_side_images']),
        ];
        _imageCache[productCode] = images;
        return images;
      }
    } catch (e) {
      debugPrint('Image load error: $e');
    }
    return []; // Return empty list on failure
  }
}
