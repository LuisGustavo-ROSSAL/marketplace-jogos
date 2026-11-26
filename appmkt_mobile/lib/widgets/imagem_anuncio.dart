import 'package:flutter/material.dart';

class ImagemAnuncio extends StatelessWidget {
  const ImagemAnuncio({
    super.key,
    this.url,
    this.fit = BoxFit.cover,
    this.tamanhoIcone = 72,
  });
  final String? url;
  final BoxFit fit;
  final double tamanhoIcone;

  @override
  Widget build(BuildContext context) {
    final placeholder = Center(
      child: Text('🎮', style: TextStyle(fontSize: tamanhoIcone)),
    );
    final uri = Uri.tryParse(url ?? '');
    if (uri == null) return placeholder;
    if (uri.scheme == 'data') {
      try {
        final bytes = uri.data?.contentAsBytes();
        if (bytes == null) return placeholder;
        return Image.memory(
          bytes,
          fit: fit,
          errorBuilder: (_, _, _) => placeholder,
        );
      } on FormatException {
        return placeholder;
      }
    }
    if (uri.scheme == 'https' || uri.scheme == 'http') {
      return Image.network(
        uri.toString(),
        fit: fit,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    return placeholder;
  }
}
