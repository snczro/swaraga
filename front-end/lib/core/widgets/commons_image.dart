import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class CommonsImage extends StatelessWidget {
  const CommonsImage({
    super.key,
    required this.url,
    this.height,
    this.width = double.infinity,
    this.fit = BoxFit.cover,
    this.fallback,
  });

  final String url;
  final double? height;
  final double? width;
  final BoxFit fit;
  final Widget? fallback;

  // GANTI dengan kontak lo (kebijakan User-Agent Wikimedia)
  static const Map<String, String> _headers = {
    'User-Agent': 'Swaraga/1.0 (emaillo@gmail.com) flutter-app',
  };

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) {
      return fallback ?? SizedBox(height: height);
    }

    return CachedNetworkImage(
      imageUrl: url,
      height: height,
      width: width,
      fit: fit,
      // Browser melarang set User-Agent, jadi hanya dikirim di Android/iOS
      httpHeaders: kIsWeb ? null : _headers,
      placeholder: (_, __) => SizedBox(
        height: height,
        child: const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      errorWidget: (_, __, ___) => fallback ?? const SizedBox.shrink(),
    );
  }
}