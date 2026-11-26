import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:appmkt_mobile/api.dart';
import 'package:appmkt_mobile/main.dart';

const usuario = {
  'id': 7,
  'nome': 'Maria',
  'email': 'maria@exemplo.com',
  'role': 'USER',
};

class TestStorage extends SessaoStorage {
  String? token;

  @override
  Future<void> clear() async => token = null;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String value) async => token = value;
}

class ApiLocal {
  static final token =
      'jwt.${base64Url.encode(utf8.encode('{"sub":7}'))}.signature';
  final storage = TestStorage();
  bool expirada = false;
  bool falhaCatalogo = false;
  bool falhaDetalhe = false;
  final catalogo = <Map<String, Object?>>[
    {'id': 1, 'nomeConsole': 'Atari 2600 + joystick', 'preco': 800},
    {'id': 2, 'nomeConsole': 'Nintendo 3DS Aqua Blue', 'preco': 200},
  ];

  late final client = MockClient((request) async {
    final caminho = request.url.path;
    if (caminho.startsWith('/api/auth/')) {
      final body = jsonDecode(request.body);
      expect(body['email'], 'maria@exemplo.com');
      if (caminho.endsWith('/register')) {
        expect(body, {
          'name': 'Maria',
          'email': 'maria@exemplo.com',
          'passwordHash': 'correta',
        });
      } else if (body['password'] != 'correta') {
        return resposta({'message': 'Credenciais inválidas'}, 401);
      }
      return resposta({
        'access_token': token,
        'user': {
          'sub': 7,
          'name': 'Maria',
          'email': usuario['email'],
          'role': 'USER',
        },
      }, 201);
    }

    if (caminho == '/api/colecoes' && request.method == 'GET') {
      expect(request.headers['Authorization'], isNull);
      return falhaCatalogo ? resposta({}, 500) : resposta(catalogo);
    }

    if (request.method == 'GET' && caminho.startsWith('/api/colecoes/')) {
      expect(request.headers['Authorization'], isNull);
      if (falhaDetalhe) return resposta({}, 500);
      final id = int.parse(request.url.pathSegments.last);
      final anuncio = catalogo.where((item) => item['id'] == id).firstOrNull;
      if (anuncio == null) return resposta({}, 404);
      return resposta({
        ...anuncio,
        'descricao': id == 1 ? 'Incluso joystick original' : 'Tela dupla',
        'vendedor': {'nome': 'Loja do João'},
        'transacoes': id == 2
            ? [
                {'idComprador': 17},
              ]
            : [],
      });
    }

    expect(request.headers['Authorization'], 'Bearer $token');
    if (expirada) {
      return resposta({'message': 'Token inválido ou expirado'}, 401);
    }

    if (caminho == '/api/usuarios/7') {
      if (request.method == 'PATCH') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body, {'nome': 'Maria Silva', 'email': 'maria@exemplo.com'});
        return resposta({...usuario, ...body});
      }
      expect(request.method, 'GET');
      return resposta(usuario);
    }

    expect(caminho, '/api/colecoes');
    expect(request.method, 'POST');
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    expect(body['preco'], 500);
    expect(body.containsKey('idVendedor'), isFalse);
    final anuncio = {'id': 3, ...body, 'idVendedor': 7};
    catalogo.add(anuncio);
    return resposta(anuncio, 201);
  });

  static http.Response resposta(Object value, [int status = 200]) =>
      http.Response(
        jsonEncode(value),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );

  Future<void> abrir(
    WidgetTester tester, [
    Size size = const Size(1280, 900),
  ]) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(JogadaApp(httpClient: client, storage: storage));
    await tester.pumpAndSettle();
  }
}

Future<void> preencher(
  WidgetTester tester, {
  bool cadastro = false,
  String senha = 'correta',
}) async {
  final campos = find.byType(TextFormField);
  if (cadastro) await tester.enterText(campos.at(0), 'Maria');
  await tester.enterText(campos.at(cadastro ? 1 : 0), 'maria@exemplo.com');
  await tester.enterText(campos.at(cadastro ? 2 : 1), senha);
  final botao = find.widgetWithText(
    FilledButton,
    cadastro ? 'Criar conta  →' : 'Entrar  →',
  );
  await tester.ensureVisible(botao);
  await tester.tap(botao);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'O catálogo abre o detalhe de cada anúncio e permite tentar novamente',
    (tester) async {
      final api = ApiLocal()..falhaDetalhe = true;
      await api.abrir(tester, const Size(390, 740));
      await tester.tap(find.byTooltip('Início'));
      await tester.pumpAndSettle();

      final atari = find.text('Atari 2600 + joystick');
      await tester.scrollUntilVisible(atari, 220);
      await tester.tap(atari);
      await tester.pumpAndSettle();
      expect(find.text('Não foi possível carregar o anúncio.'), findsOneWidget);

      api.falhaDetalhe = false;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();
      expect(find.text('Detalhes do anúncio'), findsOneWidget);
      expect(find.text('Incluso joystick original'), findsOneWidget);
      expect(find.text('Loja do João'), findsOneWidget);
      expect(find.text(r'R$ 800,00'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      final nintendo = find.text('Nintendo 3DS Aqua Blue');
      await tester.scrollUntilVisible(nintendo, 220);
      await tester.tap(nintendo);
      await tester.pumpAndSettle();
      expect(find.text('Tela dupla'), findsOneWidget);
      expect(find.text('Vendido'), findsOneWidget);
      expect(find.text(r'R$ 200,00'), findsOneWidget);
    },
  );

  testWidgets(
    'Login inválido mantém a tela e credenciais válidas liberam o perfil',
    (tester) async {
      final api = ApiLocal();
      await api.abrir(tester);
      await preencher(tester, senha: 'errada');
      expect(find.text('Credenciais inválidas'), findsOneWidget);
      expect(api.storage.token, isNull);

      await preencher(tester);
      expect(api.storage.token, ApiLocal.token);
      expect(find.text('Achados para sua coleção'), findsOneWidget);

      await tester.tap(find.byTooltip('Abrir menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver meu perfil'));
      await tester.pumpAndSettle();
      expect(find.text('Perfil do usuário'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, 'Maria Silva');
      final salvar = find.text('Salvar alterações');
      await tester.ensureVisible(salvar);
      await tester.tap(salvar);
      await tester.pumpAndSettle();
      expect(find.text('Alterações salvas.'), findsOneWidget);
      expect(find.text('Maria Silva'), findsWidgets);
    },
  );

  testWidgets('Cadastro abre a Home e o formulário publica no catálogo', (
    tester,
  ) async {
    await ApiLocal().abrir(tester);
    await tester.tap(find.text('Ainda não tenho uma conta'));
    await tester.pumpAndSettle();
    await preencher(tester, cadastro: true);
    expect(find.text('Achados para sua coleção'), findsOneWidget);

    await tester.tap(find.byTooltip('Criar anúncio'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Mega Drive');
    await tester.enterText(find.byType(TextFormField).at(1), '500');
    await tester.ensureVisible(find.text('Publicar anúncio  →'));
    await tester.tap(find.text('Publicar anúncio  →'));
    await tester.pumpAndSettle();
    expect(find.text('Mega Drive'), findsOneWidget);
  });

  testWidgets(
    'Restaura a sessão em tela estreita e remove o token ao receber 401',
    (tester) async {
      final api = ApiLocal();
      api.storage.token = ApiLocal.token;
      await api.abrir(tester, const Size(360, 640));
      expect(find.text('Achados para sua coleção'), findsOneWidget);
      await tester.tap(find.byTooltip('Meu perfil'));
      await tester.pumpAndSettle();
      expect(find.text('Perfil do usuário'), findsOneWidget);
      await tester.tap(find.byTooltip('Início'));
      await tester.pumpAndSettle();

      api.expirada = true;
      await tester.tap(find.byTooltip('Meu perfil'));
      await tester.pumpAndSettle();
      expect(find.text('Entre na sua conta'), findsOneWidget);
      expect(api.storage.token, isNull);
    },
  );

  testWidgets('Visitante abre busca, Home, anúncio e login', (tester) async {
    await ApiLocal().abrir(tester, const Size(360, 740));
    final menu = find.byTooltip('Abrir menu');
    final entrar = find.text('Entrar');
    expect(tester.getCenter(menu).dy, greaterThan(660));
    expect(find.byType(TextFormField), findsNWidgets(2));

    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);
    await tester.tap(find.byTooltip('Fechar menu'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Buscar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'atari');
    await tester.pumpAndSettle();
    expect(find.text(r'Resultados da busca'), findsOneWidget);
    expect(find.text('Atari 2600 + joystick'), findsOneWidget);
    expect(find.text('Nintendo 3DS Aqua Blue'), findsNothing);

    await tester.tap(find.byTooltip('Início'));
    await tester.pumpAndSettle();
    expect(find.text('Achados para sua coleção'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.byTooltip('Criar anúncio'));
    await tester.pumpAndSettle();
    expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    await tester.tap(entrar);
    await tester.pumpAndSettle();
    expect(find.text('Entre na sua conta'), findsOneWidget);
  });

  testWidgets(
    'Erro e catálogo vazio têm estados distintos, e Sair limpa a sessão',
    (tester) async {
      final api = ApiLocal()..falhaCatalogo = true;
      await api.abrir(tester);
      await preencher(tester);
      expect(
        find.text('Não foi possível carregar os anúncios.'),
        findsOneWidget,
      );

      api.falhaCatalogo = false;
      api.catalogo.clear();
      final retry = find.text('Tentar novamente');
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(find.text('Nenhum anúncio encontrado.'), findsOneWidget);

      await tester.tap(find.byTooltip('Abrir menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sair'));
      await tester.pumpAndSettle();
      expect(find.text('Entre na sua conta'), findsOneWidget);
      expect(api.storage.token, isNull);
    },
  );
}
