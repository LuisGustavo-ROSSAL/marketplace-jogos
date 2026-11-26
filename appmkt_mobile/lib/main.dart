import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'api.dart';
import 'modelos.dart';
import 'telas/cadastro.dart';
import 'telas/criar-anuncio.dart';
import 'telas/home.dart';
import 'telas/login.dart';
import 'telas/perfil.dart';
import 'telas/produtos.dart';
import 'widgets/barra_inferior.dart';
import 'widgets/menu_lateral.dart';
import 'widgets/visual.dart';

void main() => runApp(const JogadaApp());

class JogadaApp extends StatelessWidget {
  const JogadaApp({
    super.key,
    this.httpClient,
    this.storage = const SessaoStorage(),
  });
  final http.Client? httpClient;
  final SessaoStorage storage;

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
    home: _JogadaShell(httpClient: httpClient, storage: storage),
  );
}

class _JogadaShell extends StatefulWidget {
  const _JogadaShell({required this.httpClient, required this.storage});
  final http.Client? httpClient;
  final SessaoStorage storage;

  @override
  State<_JogadaShell> createState() => _JogadaShellState();
}

class _JogadaShellState extends State<_JogadaShell> {
  final scaffold = GlobalKey<ScaffoldState>();
  final busca = TextEditingController();
  final favoritos = <int>{};
  late final client = widget.httpClient ?? http.Client();
  late final api = MarketplaceApi(client);
  late Future<List<Anuncio>> catalogo;
  Future<Conta>? perfil;
  Conta? conta;
  String? token;
  Destino atual = Destino.login;
  bool buscaVisivel = false;
  bool restaurando = true;
  bool autenticando = false;
  bool encerrandoSessao = false;
  String? erroSessao;
  RascunhoAnuncio? anuncioPendente;

  @override
  void initState() {
    super.initState();
    catalogo = Future.value([]);
    restaurarSessao();
  }

  @override
  void dispose() {
    busca.dispose();
    if (widget.httpClient == null) client.close();
    super.dispose();
  }

  Future<void> restaurarSessao() async {
    setState(() {
      restaurando = true;
      erroSessao = null;
    });
    try {
      final salvo = await widget.storage.read();
      if (salvo == null) return;

      late final int id;
      try {
        final payload = salvo.split('.')[1];
        final json = jsonDecode(
          utf8.decode(base64Url.decode(base64Url.normalize(payload))),
        );
        id = json['sub'] as int;
      } catch (_) {
        await widget.storage.clear();
        return;
      }

      try {
        final usuario = await api.perfil(id, salvo);
        if (mounted) abrirSessao(usuario, salvo);
      } on ErroApi catch (erro) {
        if (erro.status != 401 && erro.status != 403 && erro.status != 404) {
          rethrow;
        }
        await widget.storage.clear();
      }
    } catch (_) {
      if (mounted) {
        setState(() => erroSessao = 'Não foi possível restaurar a sessão.');
      }
    } finally {
      if (mounted) setState(() => restaurando = false);
    }
  }

  void abrirSessao(Conta usuario, String credencial) {
    setState(() {
      conta = usuario;
      token = credencial;
      perfil = Future.value(usuario);
      atual = anuncioPendente == null ? Destino.home : Destino.criarAnuncio;
      busca.clear();
      buscaVisivel = false;
      carregarCatalogo();
    });
  }

  Future<void> autenticar(
    bool cadastro,
    String nome,
    String email,
    String senha,
  ) async {
    autenticando = true;
    try {
      final sessao = await api.autenticar(
        cadastro: cadastro,
        nome: nome,
        email: email,
        senha: senha,
      );
      if (!mounted) return;
      await widget.storage.write(sessao.token);
      if (mounted) abrirSessao(sessao.conta, sessao.token);
    } finally {
      autenticando = false;
    }
  }

  Future<void> sair({RascunhoAnuncio? rascunho}) async {
    setState(() {
      token = null;
      conta = null;
      perfil = null;
      favoritos.clear();
      anuncioPendente = rascunho;
      encerrandoSessao = true;
      erroSessao = null;
      busca.clear();
      buscaVisivel = false;
      atual = Destino.login;
      restaurando = true;
    });
    try {
      await widget.storage.clear();
      encerrandoSessao = false;
    } catch (_) {
      if (mounted) {
        setState(() => erroSessao = 'Não foi possível apagar a sessão salva.');
      }
    } finally {
      if (mounted) setState(() => restaurando = false);
    }
  }

  void carregarCatalogo() {
    catalogo = api.catalogo();
    // A consulta também pode começar antes da montagem do FutureBuilder.
    catalogo.ignore();
  }

  Future<T> chamadaProtegida<T>(
    Future<T> Function(String) requisicao, {
    RascunhoAnuncio? rascunho,
  }) async {
    final credencial = token;
    if (credencial == null) throw const ErroApi('Entre para continuar.');
    try {
      return await requisicao(credencial);
    } on ErroApi catch (erro) {
      if (erro.status == 401 && mounted && token == credencial) {
        await sair(rascunho: rascunho);
        if (mounted && !encerrandoSessao) {
          showMessage('Sua sessão expirou. Entre novamente.');
        }
      }
      rethrow;
    }
  }

  void carregarPerfil() {
    final id = conta!.id;
    final credencialAtual = token;
    perfil = chamadaProtegida((credencial) => api.perfil(id, credencial)).then((
      usuario,
    ) {
      if (mounted && token == credencialAtual) {
        setState(() => conta = usuario);
      }
      return usuario;
    });
    perfil!.ignore();
  }

  void navigate(Destino destino) {
    if (restaurando || autenticando) return;
    FocusScope.of(context).unfocus();
    if (destino == Destino.login && conta != null) {
      sair();
      return;
    }
    setState(() {
      atual = switch (destino) {
        Destino.login ||
        Destino.cadastro ||
        Destino.home ||
        Destino.criarAnuncio => destino,
        _ => conta == null ? Destino.login : destino,
      };
      if (atual == Destino.home) anuncioPendente = null;
      if (atual == Destino.home ||
          atual == Destino.anuncios ||
          atual == Destino.favoritos) {
        carregarCatalogo();
      }
      if (atual == Destino.perfil) carregarPerfil();
      busca.clear();
      buscaVisivel = false;
    });
  }

  Future<void> publish(RascunhoAnuncio anuncio) async {
    if (conta == null) {
      anuncioPendente = anuncio;
      navigate(Destino.login);
      showMessage('Entre ou crie uma conta para publicar seu anúncio.');
      return;
    }
    final foto = anuncio.foto;
    final mime = foto == null ? null : lookupMimeType('', headerBytes: foto);
    if (foto != null &&
        mime != 'image/jpeg' &&
        mime != 'image/png' &&
        mime != 'image/webp') {
      throw const ErroApi('Selecione uma foto JPEG, PNG ou WebP.');
    }

    final credencialAtual = token;
    await chamadaProtegida(
      (credencial) => api.publicar({
        'nomeConsole': anuncio.nome,
        'preco': num.parse(
          anuncio.preco.replaceAll('.', '').replaceAll(',', '.'),
        ),
        'condicao': anuncio.condicao,
        'ano': int.tryParse(anuncio.ano),
        'descricao': anuncio.descricao,
        if (foto != null && mime != null)
          'imagemUrl': Uri.dataFromBytes(foto, mimeType: mime).toString(),
      }, credencial),
      rascunho: anuncio,
    );
    if (!mounted || token != credencialAtual) return;
    navigate(Destino.home);
    showMessage('Anúncio publicado.');
  }

  Future<void> salvarPerfil(String nome, String email) async {
    final id = conta!.id;
    final credencialAtual = token;
    final usuario = await chamadaProtegida(
      (credencial) => api.salvarPerfil(id, credencial, nome, email),
    );
    if (!mounted || token != credencialAtual) return;
    setState(() => conta = usuario);
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget estadoErro(String mensagem, VoidCallback retry) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(mensagem),
        TextButton(onPressed: retry, child: const Text('Tentar novamente')),
      ],
    ),
  );

  void toggleSearch() {
    if (restaurando || autenticando) return;
    if (buscaVisivel) FocusScope.of(context).unfocus();
    setState(() {
      buscaVisivel = !buscaVisivel;
      if (atual != Destino.home) carregarCatalogo();
      atual = Destino.home;
      anuncioPendente = null;
      if (!buscaVisivel) busca.clear();
    });
  }

  void toggleFavorite(Anuncio anuncio) {
    if (conta == null) {
      navigate(Destino.login);
      showMessage('Entre para adicionar favoritos.');
      return;
    }
    setState(() {
      if (!favoritos.remove(anuncio.id)) favoritos.add(anuncio.id);
    });
  }

  void abrirProduto(Anuncio item) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => ProdutosPage(
          carregar: () => api.buscarAnuncio(item.id),
          favorito: favoritos.contains(item.id),
          onFavorite: conta == null ? null : () => toggleFavorite(item),
        ),
      ),
    );
  }

  Widget page() {
    if (restaurando) return const Center(child: CircularProgressIndicator());
    if (erroSessao case final mensagem?) {
      return estadoErro(
        mensagem,
        encerrandoSessao
            ? () => sair(rascunho: anuncioPendente)
            : restaurarSessao,
      );
    }
    switch (atual) {
      case Destino.login:
        return LoginPage(
          onEnter: (nome, email, senha) =>
              autenticar(false, nome, email, senha),
          onCadastro: () => navigate(Destino.cadastro),
        );
      case Destino.cadastro:
        return CadastroPage(
          onEnter: (nome, email, senha) => autenticar(true, nome, email, senha),
          onLogin: () => navigate(Destino.login),
        );
      case Destino.criarAnuncio:
        return CriarAnuncioPage(onPublish: publish, rascunho: anuncioPendente);
      case Destino.perfil:
        return FutureBuilder<Conta>(
          future: perfil,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return estadoErro(
                'Não foi possível carregar o perfil.',
                () => setState(carregarPerfil),
              );
            }
            return FutureBuilder<List<Anuncio>>(
              future: catalogo,
              builder: (context, anuncios) => PerfilPage(
                conta: conta ?? snapshot.requireData,
                totalAnuncios:
                    anuncios.hasError ||
                        anuncios.connectionState != ConnectionState.done
                    ? null
                    : anuncios.data
                          ?.where((item) => item.idVendedor == conta?.id)
                          .length,
                onSave: salvarPerfil,
                onAnuncios: () => navigate(Destino.anuncios),
              ),
            );
          },
        );
      case Destino.home:
      case Destino.anuncios:
      case Destino.favoritos:
        final query = busca.text.trim().toLowerCase();
        return FutureBuilder<List<Anuncio>>(
          future: catalogo,
          builder: (context, snapshot) {
            final items = snapshot.data ?? [];
            return HomePage(
              anuncios: items
                  .where(
                    (item) => switch (atual) {
                      Destino.anuncios => item.idVendedor == conta?.id,
                      Destino.favoritos => favoritos.contains(item.id),
                      _ => item.nome.toLowerCase().contains(query),
                    },
                  )
                  .toList(),
              favoritos: favoritos,
              onFavorite: toggleFavorite,
              onOpen: abrirProduto,
              carregando: snapshot.connectionState != ConnectionState.done,
              erro:
                  snapshot.connectionState == ConnectionState.done &&
                  snapshot.hasError,
              onRetry: () => setState(carregarCatalogo),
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
    drawer: restaurando || erroSessao != null
        ? null
        : MenuLateral(conta: conta, onNavigate: navigate),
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
    bottomNavigationBar: restaurando || erroSessao != null
        ? null
        : BarraInferior(
            conta: conta,
            buscaAberta: buscaVisivel,
            onMenu: () => scaffold.currentState!.openDrawer(),
            onBusca: toggleSearch,
            onHome: () => navigate(Destino.home),
            onAnuncio: () => navigate(Destino.criarAnuncio),
            onConta: () =>
                navigate(conta == null ? Destino.login : Destino.perfil),
          ),
  );
}
