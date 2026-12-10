import 'dart:developer';
import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

// Provides methods to manage dynamic links.
class DynamicLinkHandler {
  final _appLinks = AppLinks();

  // Initializes the [DynamicLinkHandler].
  Future<void> initialize() async {
    // * Listens to the dynamic links and manages navigation.
    _appLinks.uriLinkStream.listen(_handleLinkData).onError((error) {
      log('$error', name: 'Dynamic Link Handler');
    });
    _checkInitialLink();
  }

  // Handle navigation if initial link is found on app start.
  Future<void> _checkInitialLink() async {
    final initialLink = await _appLinks.getInitialLink();
    if (initialLink != null) {
      _handleLinkData(initialLink);
    }
  }

  Future<bool> isAppInstalled(String packageName) async {
    final packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.packageName.contains(packageName);
  }

  void checkAppInstallation(Uri data) async {
    final isInstalled = await isAppInstalled('com.aflaosi.business');
    if (isInstalled) {
      final queryParams = data.queryParameters;
      final title = queryParams['title'];
      final id = queryParams['id'];
      log(data.toString(), name: 'Dynamic Link Handler');
      if (queryParams.isNotEmpty) {
        // Perform navigation as needed.
        // Get required data by [queryParams]
        //getPromoUingMerchantUID
        //getProductsWithProductCode
      }
    } else {
      openPlayStore('com.aflaosi.business');
    }
  }

  void openPlayStore(String packageName) async {
    final playStoreUrl =
        'https://play.google.com/store/apps/details?id=$packageName';
    if (await canLaunchUrl(Uri.parse(playStoreUrl))) {
      await launchUrl(Uri.parse(playStoreUrl));
    }
  }

  // Handles the link navigation Dynamic Links.
  void _handleLinkData(Uri data) {
    checkPlatform(data);
  }

  void checkPlatform(Uri data) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      checkAppInstallation(data);
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      final queryParams = data.queryParameters;
      final title = queryParams['title'];
      final id = queryParams['id'];
      log(data.toString(), name: 'Dynamic Link Handler');
      if (queryParams.isNotEmpty) {
        // Perform navigation as needed.
        // Get required data by [queryParams]
      }
      print('URL opened on iOS: $data');
    }
  }

  Future<String> createProductLink({
    required String id,
    required String title,
    required String product_key,
  }) async {
    // Corrected Uri.https usage

    String xurl = "aflaosi.com";
    final uri = Uri.https(xurl, '/api/businessShare', {
      'product_code': id,
      'title': title,
      'product_key': product_key,
    });

    return uri.toString();
  }
}
