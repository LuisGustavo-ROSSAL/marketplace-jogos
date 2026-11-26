import 'package:flutter/material.dart';
import '../modelos.dart';
import '../widgets/visual.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.anuncios,
    required this.favoritos,
    required this.onFavorite,
    this.titulo = 'Achados para sua coleção',
    this.showHero = true,
  });
  final List<Anuncio> anuncios;
  final Set<Anuncio> favoritos;
  final ValueChanged<Anuncio> onFavorite;
  final String titulo;
  final bool showHero;

  @override
  Widget build(BuildContext context) {
    final catalogo = GlobalKey();
    void explore() => Scrollable.ensureVisible(
      catalogo.currentContext!,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
    return SingleChildScrollView(
      child: PageWidth(
        top: 5,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showHero) ...[
              _HeroBanner(onExplore: explore),
              const SizedBox(height: 50),
              eyebrow('SELEÇÃO DA COMUNIDADE'),
            ] else
              const SizedBox(height: 32),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, box) => Row(
                key: catalogo,
                children: [
                  Expanded(
                    child: heading(titulo, size: box.maxWidth < 500 ? 30 : 36),
                  ),
                  if (showHero && box.maxWidth > 650)
                    TextButton(
                      onPressed: explore,
                      child: const Text(
                        'Ver coleção completa  →',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (anuncios.isEmpty) const Text('Nenhum anúncio encontrado.'),
            LayoutBuilder(
              builder: (context, box) {
                final columns = box.maxWidth >= 950
                    ? 4
                    : (box.maxWidth >= 430 ? 2 : 1);
                final itemWidth = (box.maxWidth - (columns - 1) * 18) / columns;
                return Wrap(
                  spacing: 18,
                  runSpacing: 18,
                  children: [
                    for (final anuncio in anuncios)
                      SizedBox(
                        width: itemWidth,
                        child: _CatalogCard(
                          anuncio: anuncio,
                          favorite: favoritos.contains(anuncio),
                          onFavorite: () => onFavorite(anuncio),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.onExplore});
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final compact = box.maxWidth < 720;
      final copy = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          eyebrow('PARA QUEM JOGA E COLECIONA'),
          const SizedBox(height: 14),
          heading(
            'Clássicos que\nmerecem outra\nvida.',
            size: compact ? 42 : 58,
          ),
          const SizedBox(height: 16),
          const Text(
            'Encontre seu próximo pedaço da história dos games.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 22),
          action('Explorar catálogo  ↓', onExplore),
        ],
      );
      const art = _ControllerArt();
      return Container(
        decoration: panel(color: const Color(0xff090a12), radius: 18),
        clipBehavior: Clip.antiAlias,
        child: compact
            ? Padding(
                padding: const EdgeInsets.fromLTRB(24, 30, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [copy, art],
                ),
              )
            : Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(58, 35, 12, 35),
                      child: copy,
                    ),
                  ),
                  const Expanded(child: art),
                ],
              ),
      );
    },
  );
}

class _ControllerArt extends StatelessWidget {
  const _ControllerArt();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = box.maxWidth > 440;
      return SizedBox(
        height: wide ? 390 : 255,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              top: 22,
              bottom: 16,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(220),
                  gradient: const RadialGradient(
                    colors: [Color(0xff283d88), Color(0xff101a4b)],
                  ),
                ),
              ),
            ),
            for (final diameter
                in (wide ? [310.0, 274.0, 238.0] : [216.0, 188.0]))
              Container(
                width: diameter,
                height: diameter,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0x44a6bdf0)),
                ),
              ),
            Transform.rotate(
              angle: -.16,
              child: Container(
                width: wide ? 225 : 155,
                height: wide ? 177 : 119,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(38),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xff71d2e2),
                      Color(0xff07548c),
                      Color(0xff143b65),
                    ],
                  ),
                  border: Border.all(color: const Color(0xffa7d2e1), width: 3),
                  boxShadow: const [
                    BoxShadow(color: Color(0xff0a1430), offset: Offset(14, 15)),
                  ],
                ),
                child: Text('🎮', style: TextStyle(fontSize: wide ? 82 : 58)),
              ),
            ),
            Positioned(
              top: 46,
              left: 18,
              child: Icon(
                Icons.auto_awesome,
                color: lime,
                size: wide ? 34 : 24,
              ),
            ),
            if (box.maxWidth > 280)
              Positioned(
                top: 52,
                right: 20,
                child: Transform.rotate(
                  angle: .14,
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    color: lime,
                    child: const Text(
                      'GARIMPO\nDA SEMANA',
                      style: TextStyle(
                        color: deep,
                        fontWeight: FontWeight.w900,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _CatalogCard extends StatelessWidget {
  const _CatalogCard({
    required this.anuncio,
    required this.favorite,
    required this.onFavorite,
  });
  final Anuncio anuncio;
  final bool favorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    color: Colors.white,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(anuncio.nome),
          content: Text(
            [
              'R\$ ${anuncio.preco}',
              if (anuncio.condicao.isNotEmpty) anuncio.condicao,
              if (anuncio.ano.isNotEmpty) anuncio.ano,
              if (anuncio.descricao.isNotEmpty) anuncio.descricao,
            ].join('\n'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fechar'),
            ),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1.33,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, Color(0xfff7f6f3), Color(0xffd5e7ef)],
                ),
              ),
              child: anuncio.foto == null
                  ? Center(
                      child: Text(
                        anuncio.icone,
                        style: const TextStyle(fontSize: 72),
                      ),
                    )
                  : Image.memory(anuncio.foto!, fit: BoxFit.cover),
            ),
          ),
          const Divider(height: 2, thickness: 2, color: deep),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: panel(
                    color: Colors.white,
                    border: anuncio.vendido ? Colors.red.shade300 : blue,
                    radius: 18,
                  ),
                  child: Text(
                    anuncio.vendido ? 'Vendido' : 'Disponível',
                    style: TextStyle(
                      color: anuncio.vendido ? Colors.red.shade800 : deep,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  anuncio.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: deep,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Divider(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'R\$ ${anuncio.preco}',
                        style: const TextStyle(
                          color: deep,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: favorite
                          ? 'Remover dos favoritos'
                          : 'Adicionar aos favoritos',
                      onPressed: onFavorite,
                      color: favorite ? Colors.red.shade600 : blue,
                      icon: Icon(
                        favorite ? Icons.favorite : Icons.favorite_border,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
