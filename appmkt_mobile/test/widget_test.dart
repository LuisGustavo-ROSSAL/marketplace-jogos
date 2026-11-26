import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appmkt_mobile/main.dart';

void main() {
  testWidgets('Entrar abre a Home e o menu abre o perfil', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const JogadaApp());
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar  →'));
    await tester.pumpAndSettle();
    expect(find.text('Achados para sua coleção'), findsOneWidget);

    await tester.tap(find.byTooltip('Abrir menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver meu perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Perfil do usuário'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Criar conta abre a Home e o formulário publica no catálogo', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const JogadaApp());
    await tester.tap(find.text('Ainda não tenho uma conta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Maria');
    await tester.ensureVisible(find.text('Criar conta  →'));
    await tester.tap(find.text('Criar conta  →'));
    await tester.pumpAndSettle();
    expect(find.text('Maria'), findsOneWidget);
    expect(find.text('Achados para sua coleção'), findsOneWidget);

    await tester.tap(find.byTooltip('Criar anúncio'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Mega Drive');
    await tester.enterText(find.byType(TextFormField).at(1), '500');
    await tester.ensureVisible(find.text('Publicar anúncio  →'));
    await tester.tap(find.text('Publicar anúncio  →'));
    await tester.pumpAndSettle();
    expect(find.text('Mega Drive'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home e perfil cabem em uma tela estreita', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const JogadaApp());
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Entrar  →'));
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar  →'));
    await tester.pumpAndSettle();
    expect(find.text('Achados para sua coleção'), findsOneWidget);
    await tester.tap(find.byTooltip('Abrir menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver meu perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Perfil do usuário'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Rodapé de visitante abre busca, Home, anúncio e login', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const JogadaApp());

    final menu = find.byTooltip('Abrir menu');
    final entrar = find.text('Entrar');
    expect(tester.getCenter(menu).dy, greaterThan(660));
    expect(entrar, findsOneWidget);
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
    expect(find.text('Resultados da busca'), findsOneWidget);
    expect(find.text('Atari 2600 + joystick'), findsOneWidget);
    expect(find.text('Nintendo 3DS Aqua Blue'), findsNothing);

    await tester.tap(find.byTooltip('Início'));
    await tester.pumpAndSettle();
    expect(find.text('Achados para sua coleção'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.byTooltip('Criar anúncio'));
    await tester.pumpAndSettle();
    expect(find.text('Criar anúncio'), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    await tester.tap(entrar);
    await tester.pumpAndSettle();
    expect(find.text('Entre na sua conta'), findsOneWidget);
  });

  testWidgets('Botão preto abre o perfil e J retorna à Home', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const JogadaApp());
    final entrar = find.widgetWithText(FilledButton, 'Entrar  →');
    await tester.ensureVisible(entrar);
    await tester.tap(entrar);
    await tester.pumpAndSettle();
    expect(find.text('Luis Gustavo'), findsOneWidget);

    await tester.tap(find.byTooltip('Meu perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Perfil do usuário'), findsOneWidget);
    await tester.tap(find.byTooltip('Início'));
    await tester.pumpAndSettle();
    expect(find.text('Achados para sua coleção'), findsOneWidget);
  });
}
