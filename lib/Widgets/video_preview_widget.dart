import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';
import 'package:business/utils/video_url_helper.dart';
import 'package:business/Widgets/loading_view.dart';

class VideoPreviewWidget extends StatefulWidget {
  final String url;
  const VideoPreviewWidget({super.key, required this.url});

  @override
  State<VideoPreviewWidget> createState() => _VideoPreviewWidgetState();
}

class _VideoPreviewWidgetState extends State<VideoPreviewWidget> {
  WebViewController? _webViewController;
  VideoPlatform _platform = VideoPlatform.empty;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  @override
  void didUpdateWidget(covariant VideoPreviewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _initWebView();
    }
  }

  void _initWebView() {
    _hasError = false;
    _platform = VideoUrlHelper.getPlatform(widget.url);

    if (_platform != VideoPlatform.empty &&
        _platform != VideoPlatform.invalid) {
      final baseUrl = VideoUrlHelper.getEmbedUrl(widget.url);

      late final WebViewController controller;

      if (kIsWeb) {
        final PlatformWebViewControllerCreationParams params =
            const PlatformWebViewControllerCreationParams();
        controller = WebViewController.fromPlatformCreationParams(params);
      } else {
        controller = WebViewController();
      }

      if (!kIsWeb) {
       controller.setJavaScriptMode(JavaScriptMode.unrestricted);
        controller.setNavigationDelegate(
        NavigationDelegate(
          onWebResourceError: (WebResourceError error) {
            if (mounted) {
              setState(() {
                _hasError = true;
              });
            }
          },
        ),
      ); 
      }


      if (_platform == VideoPlatform.youtube) {
        final separator = baseUrl.contains('?') ? '&' : '?';
        final secureYouTubeUrl =
            '$baseUrl${separator}enablejsapi=1&origin=https://business.aflaosi.com';

        controller.loadRequest(
          Uri.parse(secureYouTubeUrl),
          headers: {'Referer': 'https://business.aflaosi.com'},
        );
      } else {
        controller.loadRequest(
          Uri.parse(baseUrl),
          headers: {'Referer': 'https://business.aflaosi.com'},
        );
      }

      _webViewController = controller;
    } else {
      _webViewController = null;
    }

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_platform == VideoPlatform.empty) return const SizedBox.shrink();

    if (_platform == VideoPlatform.invalid || _hasError) {
      return Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.amber.shade300),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.amber),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _hasError
                    ? 'Unable to preview video. The video may be private, removed, or blocking embeds.'
                    : 'Invalid link. Please enter a valid TikTok, Instagram, or YouTube URL.',
                style: TextStyle(color: Colors.amber.shade800, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 18),
            const SizedBox(width: 6),
            Text(
              '${_platform.name.toUpperCase()} Link Verified - Previewing:',
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 240,
            width: double.infinity,
            color: Colors.black12,
            child: _webViewController != null
                ? WebViewWidget(controller: _webViewController!)
                : Center(child: LoadingView()),
          ),
        ),
      ],
    );
  }
}
