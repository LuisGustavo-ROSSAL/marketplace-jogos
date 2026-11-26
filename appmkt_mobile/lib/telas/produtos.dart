import 'package:flutter/material.dart';

import '../api.dart';
import '../modelos.dart';
import '../widgets/imagem_anuncio.dart';
import '../widgets/visual.dart';

class ProdutosPage extends StatefulWidget {
  const ProdutosPage({
    super.key,
    required this.carregar,
    this.favorito = false,
    this.onFavorite,
  });

  final Future<Anuncio> Function() carregar;
  final bool favorito;
  final VoidCallback? onFavorite;

  @override
  State<ProdutosPage> createState() => _ProdutosPageState();
}

class _ProdutosPageState extends State<ProdutosPage> {
  late Future<Anuncio> detalhe = widget.carregar();
  late bool favorito = widget.favorito;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Detalhes do anúncio'),
      backgroundColor: deep,
      foregroundColor: Colors.white,
    ),
    body: BlueBackdrop(
      child: FutureBuilder<Anuncio>(
        future: detalhe,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final erro = snapshot.error;
            final removido = erro is ErroApi && erro.status == 404;
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    removido
                        ? 'Este anúncio não está mais disponível.'
                        : 'Não foi possível carregar o anúncio.',
                  ),
                  if (!removido)
                    TextButton(
                      onPressed: () => setState(() {
                        detalhe = widget.carregar();
                      }),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Tentar novamente'),
                    ),
                ],
              ),
            );
          }

          final anuncio = snapshot.requireData;
          final foto = AspectRatio(
            aspectRatio: 1.1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ColoredBox(
                color: const Color(0xfff7f9ff),
                child: ImagemAnuncio(
                  url: anuncio.imagemUrl,
                  fit: BoxFit.contain,
                  tamanhoIcone: 112,
                ),
              ),
            ),
          );
          final dados = _DadosProduto(
            anuncio: anuncio,
            favorito: favorito,
            onFavorite: widget.onFavorite == null
                ? null
                : () {
                    widget.onFavorite!();
                    setState(() => favorito = !favorito);
                  },
          );
          return SingleChildScrollView(
            child: PageWidth(
              top: 24,
              child: LayoutBuilder(
                builder: (context, box) => box.maxWidth >= 760
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: foto),
                          const SizedBox(width: 36),
                          Expanded(flex: 5, child: dados),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [foto, const SizedBox(height: 20), dados],
                      ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _DadosProduto extends StatelessWidget {
  const _DadosProduto({
    required this.anuncio,
    required this.favorito,
    this.onFavorite,
  });

  final Anuncio anuncio;
  final bool favorito;
  final VoidCallback? onFavorite;

  @override
  Widget build(BuildContext context) {
    final descricao = anuncio.descricao?.trim() ?? '';
    final condicao = anuncio.condicao?.trim() ?? '';
    final vendedor = anuncio.nomeVendedor?.trim() ?? '';
    return Container(
      decoration: panel(color: const Color(0xff0925b7)),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (anuncio.ano case final ano?) ...[
            eyebrow('ANO DE LANÇAMENTO • $ano'),
            const SizedBox(height: 10),
          ],
          heading(anuncio.nome, size: 38),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.circle,
                size: 9,
                color: anuncio.vendido ? Colors.amber : lime,
              ),
              const SizedBox(width: 8),
              Text(anuncio.vendido ? 'Vendido' : 'Disponível'),
            ],
          ),
          if (descricao.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text(descricao),
          ],
          if (condicao.isNotEmpty) ...[
            const Divider(height: 32, color: Color(0x55ffffff)),
            eyebrow('CONDIÇÃO'),
            const SizedBox(height: 6),
            Text(condicao),
          ],
          const Divider(height: 32, color: Color(0x55ffffff)),
          Wrap(
            spacing: 18,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                anuncio.precoFormatado,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (onFavorite != null)
                action(
                  favorito ? 'Remover dos favoritos' : 'Salvar nos favoritos',
                  onFavorite,
                ),
            ],
          ),
          if (vendedor.isNotEmpty) ...[
            const Divider(height: 32, color: Color(0x55ffffff)),
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: deep,
                  foregroundColor: Colors.white,
                  child: Icon(Icons.person_outline),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [eyebrow('VENDEDOR'), Text(vendedor)],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
