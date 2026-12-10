import 'dart:async';
import 'package:flutter/material.dart';
import 'package:business/Widgets/loading_view.dart';
import 'dart:typed_data' as ty;

class ImageAnimation extends StatefulWidget {
  final List<ty.Uint8List> imageUrls;

  const ImageAnimation({super.key, required this.imageUrls});
  @override
  _ImageAnimationState createState() =>
      _ImageAnimationState(imageUrls: this.imageUrls);
}

class _ImageAnimationState extends State<ImageAnimation> {
  final List<ty.Uint8List> imageUrls;
  _ImageAnimationState({required this.imageUrls});

  int currentIndex = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(Duration(seconds: 3), (timer) {
      setState(() {
        currentIndex = (currentIndex + 1) % imageUrls.length;
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: imageUrls.isNotEmpty
          ? AspectRatio(
              aspectRatio: 1,
              child: Image.memory(fit: BoxFit.cover, imageUrls[currentIndex]),
            )
          : LoadingView(),
    );
  }
}
