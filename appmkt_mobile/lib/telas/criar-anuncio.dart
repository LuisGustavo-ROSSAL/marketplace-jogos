// Preserve o nome de arquivo solicitado para esta tela.
// ignore_for_file: file_names

import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../api.dart';
import '../modelos.dart';
import '../widgets/seletor_foto.dart';
import '../widgets/visual.dart';

class CriarAnuncioPage extends StatefulWidget {
  const CriarAnuncioPage({super.key, required this.onPublish, this.rascunho});
  final Future<void> Function(RascunhoAnuncio) onPublish;
  final RascunhoAnuncio? rascunho;

  @override
  State<CriarAnuncioPage> createState() => _CriarAnuncioPageState();
}

class _CriarAnuncioPageState extends State<CriarAnuncioPage> {
  final form = GlobalKey<FormState>();
  late final nome = TextEditingController(text: widget.rascunho?.nome);
  late final preco = TextEditingController(text: widget.rascunho?.preco);
  late final ano = TextEditingController(text: widget.rascunho?.ano);
  late final descricao = TextEditingController(
    text: widget.rascunho?.descricao,
  );
  late String condicao = widget.rascunho?.condicao ?? 'Muito bom';
  late Uint8List? foto = widget.rascunho?.foto;
  bool enviando = false;
  String? erro;

  @override
  void dispose() {
    for (final field in [nome, preco, ano, descricao]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> publish() async {
    if (enviando || !form.currentState!.validate()) return;
    setState(() {
      enviando = true;
      erro = null;
    });
    try {
      await widget.onPublish(
        RascunhoAnuncio(
          nome: nome.text.trim(),
          preco: preco.text.trim(),
          condicao: condicao,
          ano: ano.text.trim(),
          descricao: descricao.text.trim(),
          foto: foto,
        ),
      );
    } catch (falha) {
      if (mounted) {
        setState(
          () => erro = falha is ErroApi
              ? falha.mensagem
              : 'Não foi possível publicar o anúncio.',
        );
      }
    } finally {
      if (mounted) setState(() => enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: PageWidth(
      top: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          eyebrow('VENDA PARA QUEM ENTENDE'),
          const SizedBox(height: 8),
          heading('Criar anúncio'),
          const SizedBox(height: 14),
          const Text(
            'Conte a história da peça e deixe o próximo colecionador encontrar você.',
            style: TextStyle(color: muted, fontSize: 16),
          ),
          const SizedBox(height: 26),
          LayoutBuilder(
            builder: (context, box) {
              final wide = box.maxWidth >= 800;
              final formContent = Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabeledField(
                      'Nome do console ou jogo',
                      hint: 'Ex.: Atari 2600 com joystick',
                      controller: nome,
                      validator: (value) => value!.trim().isEmpty
                          ? 'Informe o nome do anúncio.'
                          : null,
                    ),
                    const SizedBox(height: 15),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: LabeledField(
                            'Preço (R\$)',
                            hint: '800',
                            controller: preco,
                            keyboard: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: (value) =>
                                RegExp(
                                  r'^(\d+|\d{1,3}(\.\d{3})+)(,\d{1,2})?$',
                                ).hasMatch(value!.trim())
                                ? null
                                : 'Informe um preço válido.',
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Condição',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 7),
                              DropdownButtonFormField<String>(
                                initialValue: condicao,
                                isExpanded: true,
                                dropdownColor: Colors.white,
                                style: const TextStyle(
                                  color: deep,
                                  fontSize: 14,
                                ),
                                decoration: fieldStyle(),
                                items: ['Novo', 'Muito bom', 'Bom', 'Regular']
                                    .map(
                                      (item) => DropdownMenuItem(
                                        value: item,
                                        child: Text(item),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) =>
                                    setState(() => condicao = value!),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    LabeledField(
                      'Ano de lançamento',
                      hint: '1980',
                      controller: ano,
                      keyboard: TextInputType.number,
                      validator: (value) =>
                          value!.trim().isEmpty ||
                              RegExp(r'^\d{4}$').hasMatch(value.trim())
                          ? null
                          : 'Informe um ano com quatro dígitos.',
                    ),
                    const SizedBox(height: 15),
                    LabeledField(
                      'Descrição',
                      hint:
                          'Estado, funcionamento e detalhes que fazem diferença…',
                      controller: descricao,
                      lines: 4,
                    ),
                    const SizedBox(height: 15),
                    Material(
                      color: const Color(0xff192762),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                        side: const BorderSide(color: Color(0xff566a9d)),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.add_circle_outline,
                          color: muted,
                        ),
                        title: Text(
                          foto == null ? 'Adicionar foto' : 'Alterar foto',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: const Text(
                          'Escolha uma imagem para o anúncio.',
                          style: TextStyle(color: muted),
                        ),
                        onTap: () async {
                          final bytes = await selecionarFoto(context);
                          if (mounted && bytes != null) {
                            setState(() => foto = bytes);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (erro case final mensagem?) Text(mensagem),
                    action(
                      enviando ? 'Publicando…' : 'Publicar anúncio  →',
                      enviando ? null : publish,
                    ),
                  ],
                ),
              );
              final preview = Container(
                constraints: BoxConstraints(minHeight: wide ? 492 : 0),
                decoration: panel(
                  color: const Color(0xff0a1447),
                  border: const Color(0xff28386f),
                ),
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    eyebrow('PRÉVIA DO ANÚNCIO'),
                    const SizedBox(height: 18),
                    Center(
                      child: Container(
                        width: 260,
                        height: 208,
                        clipBehavior: Clip.antiAlias,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Colors.white, Color(0xffccdae9)],
                          ),
                        ),
                        alignment: Alignment.center,
                        child: foto == null
                            ? const Text('🎮', style: TextStyle(fontSize: 72))
                            : Image.memory(
                                foto!,
                                width: 260,
                                height: 208,
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Sua peça vai aparecer assim no catálogo.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              );
              return Container(
                decoration: panel(),
                padding: EdgeInsets.all(wide ? 42 : 19),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: formContent),
                          const SizedBox(width: 24),
                          Expanded(flex: 3, child: preview),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          formContent,
                          const SizedBox(height: 24),
                          preview,
                        ],
                      ),
              );
            },
          ),
        ],
      ),
    ),
  );
}
