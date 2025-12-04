import 'package:flutter/material.dart';

class CoverThumb extends StatelessWidget {
  final String url;
  final double width;
  final double height;
  const CoverThumb(
      {super.key, required this.url, this.width = 60, this.height = 84});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: url.isNotEmpty
          ? Image.network(url, width: width, height: height, fit: BoxFit.cover)
          : Container(
              width: width,
              height: height,
              color: const Color(0xFFE9ECF5),
              child: const Icon(Icons.menu_book),
            ),
    );
  }
}
