import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

Future<Uint8List?> selecionarFoto(BuildContext context) async {
  try {
    final mobile =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    final arquivo = mobile
        ? await ImagePicker().pickImage(
            source: ImageSource.gallery,
            maxWidth: 1600,
          )
        : await openFile(
            acceptedTypeGroups: const [
              XTypeGroup(
                label: 'Imagens',
                extensions: ['jpg', 'jpeg', 'png', 'webp'],
                mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
                uniformTypeIdentifiers: [
                  'public.jpeg',
                  'public.png',
                  'org.webmproject.webp',
                ],
              ),
            ],
          );
    if (arquivo == null) return null;
    if (await arquivo.length() > 10 * 1024 * 1024) {
      if (context.mounted) {
        showAviso(context, 'Selecione uma foto de até 10 MB.');
      }
      return null;
    }
    final bytes = await arquivo.readAsBytes();
    final decoded = await decodeImageFromList(bytes);
    decoded.dispose();
    return bytes;
  } catch (_) {
    if (context.mounted) {
      showAviso(context, 'Não foi possível abrir a foto selecionada.');
    }
    return null;
  }
}

void showAviso(BuildContext context, String mensagem) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(mensagem)));
