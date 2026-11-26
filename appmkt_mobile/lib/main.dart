import 'package:flutter/material.dart';
import 'modelos.dart';
import 'telas/cadastro.dart';
import 'telas/criar-anuncio.dart';
import 'telas/home.dart';
import 'telas/login.dart';
import 'telas/perfil.dart';
import 'widgets/barra_inferior.dart';
import 'widgets/menu_lateral.dart';
import 'widgets/visual.dart';

void main() => runApp(const JogadaApp());

class JogadaApp extends StatelessWidget {
  const JogadaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'JOGADA.',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorSchemeSeed: blue,
      textTheme: ThemeData.light().textTheme.apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
    ),
    home: const _JogadaShell(),
  );
}

class _JogadaShell extends StatefulWidget {
  const _JogadaShell();

  @override
  State<_JogadaShell> createState() => _JogadaShellState();
}

class _JogadaShellState extends State<_JogadaShell> {
  final scaffold = GlobalKey<ScaffoldState>();
  final busca = TextEditingController();
  final meusAnuncios = <Anuncio>[];
  final favoritos = <Anuncio>{};
  Conta? conta;
  Destino atual = Destino.login;
  bool buscaVisivel = false;
  Anuncio? anuncioPendente;

  @override
  void dispose() {
    busca.dispose();
    super.dispose();
  }

  void navigate(Destino destino) {
    FocusScope.of(context).unfocus();
    setState(() {
      if (destino == Destino.login && conta != null) {
        conta = null;
        meusAnuncios.clear();
        favoritos.clear();
      }
      atual = switch (destino) {
        Destino.login ||
        Destino.cadastro ||
        Destino.home ||
        Destino.criarAnuncio => destino,
        _ => conta == null ? Destino.login : destino,
      };
      if (atual == Destino.home || atual == Destino.criarAnuncio) {
        anuncioPendente = null;
      }
      busca.clear();
      buscaVisivel = false;
    });
  }

  void enter(Conta value) {
    FocusScope.of(context).unfocus();
    final pendente = anuncioPendente;
    setState(() {
      conta = value;
      atual = Destino.home;
      anuncioPendente = null;
      if (pendente != null) meusAnuncios.insert(0, pendente);
      busca.clear();
      buscaVisivel = false;
    });
    if (pendente != null) showMessage('Anúncio publicado.');
  }

  void publish(Anuncio anuncio) {
    if (conta == null) {
      anuncioPendente = anuncio;
      navigate(Destino.login);
      showMessage('Entre ou crie uma conta para publicar seu anúncio.');
      return;
    }
    meusAnuncios.insert(0, anuncio);
    navigate(Destino.home);
    showMessage('Anúncio publicado.');
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void toggleSearch() {
    if (buscaVisivel) FocusScope.of(context).unfocus();
    setState(() {
      buscaVisivel = !buscaVisivel;
      atual = Destino.home;
      anuncioPendente = null;
      if (!buscaVisivel) busca.clear();
    });
  }

  void toggleFavorite(Anuncio anuncio) => setState(() {
    if (!favoritos.remove(anuncio)) favoritos.add(anuncio);
  });

  Widget page() {
    switch (atual) {
      case Destino.login:
        return LoginPage(
          onEnter: enter,
          onCadastro: () => navigate(Destino.cadastro),
        );
      case Destino.cadastro:
        return CadastroPage(
          onEnter: enter,
          onLogin: () => navigate(Destino.login),
        );
      case Destino.criarAnuncio:
        return CriarAnuncioPage(onPublish: publish);
      case Destino.perfil:
        return PerfilPage(
          conta: conta!,
          totalAnuncios: meusAnuncios.length,
          onSave: (value) => setState(() => conta = value),
          onAnuncios: () => navigate(Destino.anuncios),
        );
      case Destino.home:
      case Destino.anuncios:
      case Destino.favoritos:
        final query = busca.text.trim().toLowerCase();
        final List<Anuncio> items = switch (atual) {
          Destino.anuncios => meusAnuncios,
          Destino.favoritos => favoritos.toList(),
          _ => [...meusAnuncios, ...catalogoInicial],
        };
        return HomePage(
          anuncios: items
              .where((item) => item.nome.toLowerCase().contains(query))
              .toList(),
          favoritos: favoritos,
          onFavorite: toggleFavorite,
          showHero: atual == Destino.home && query.isEmpty,
          titulo: switch (atual) {
            Destino.anuncios => 'Meus anúncios',
            Destino.favoritos => 'Favoritos',
            _ =>
              query.isEmpty
                  ? 'Achados para sua coleção'
                  : 'Resultados da busca',
          },
        );
      case Destino.mensagens:
      case Destino.configuracoes:
        final mensagens = atual == Destino.mensagens;
        return SingleChildScrollView(
          child: PageWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                heading(mensagens ? 'Mensagens' : 'Configurações'),
                const SizedBox(height: 20),
                if (mensagens)
                  const Text('Nenhuma mensagem nesta sessão.')
                else
                  action('Editar perfil', () => navigate(Destino.perfil)),
              ],
            ),
          ),
        );
    }
  }

  Widget searchField() => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    child: TextField(
      controller: busca,
      autofocus: true,
      onChanged: (_) => setState(() {}),
      textInputAction: TextInputAction.search,
      style: const TextStyle(color: deep),
      decoration: InputDecoration(
        hintText: 'Buscar consoles, jogos e acessórios',
        hintStyle: const TextStyle(color: Color(0xff687284), fontSize: 14),
        prefixIcon: const Icon(Icons.search, color: blue),
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    key: scaffold,
    backgroundColor: const Color(0xff286bc2),
    drawer: MenuLateral(conta: conta, onNavigate: navigate),
    body: SafeArea(
      bottom: false,
      child: BlueBackdrop(
        child: Column(
          children: [
            Expanded(
              child: KeyedSubtree(
                key: ValueKey(atual),
                child: Material(type: MaterialType.transparency, child: page()),
              ),
            ),
            if (buscaVisivel)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 510),
                  child: searchField(),
                ),
              ),
          ],
        ),
      ),
    ),
    bottomNavigationBar: BarraInferior(
      conta: conta,
      buscaAberta: buscaVisivel,
      onMenu: () => scaffold.currentState!.openDrawer(),
      onBusca: toggleSearch,
      onHome: () => navigate(Destino.home),
      onAnuncio: () => navigate(Destino.criarAnuncio),
      onConta: () => navigate(conta == null ? Destino.login : Destino.perfil),
    ),
  );
}
