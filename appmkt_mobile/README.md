# JOGADA.

Protótipo Flutter de um marketplace de consoles, jogos e acessórios.

## Executar

Use Flutter 3.32.8 ou mais recente com Dart 3.8 ou mais recente. Após extrair o ZIP, abra um terminal na pasta `appmkt_mobile` e execute:

```sh
flutter pub get
flutter run -d chrome
```

Também foram incluídos os projetos de plataforma para Android, iOS e Windows. Para outro dispositivo já configurado no Flutter, use `flutter devices` e `flutter run -d ID_DO_DISPOSITIVO`.

## Telas

| Referência | Arquivo |
| --- | --- |
| 1p | `lib/telas/login.dart` |
| 2p | `lib/telas/cadastro.dart` |
| 3p | `lib/telas/home.dart` |
| 4p | `lib/telas/criar-anuncio.dart` |
| 5p | `lib/telas/perfil.dart` |
| drawer | `lib/widgets/menu_lateral.dart` |

## Barra inferior

A barra flutuante mostra Menu, Busca, Home (J), Criar anúncio (+) e Conta.
A lupa abre o campo e filtra o catálogo à medida que você digita.
O botão de conta mostra **Entrar** para visitantes e o nome da conta após o acesso.
Visitantes podem ver o catálogo e preencher um anúncio. A publicação pede acesso à conta.

O aplicativo abre no login. **Entrar** e **Criar conta** abrem a Home diretamente. O catálogo inicial contém quatro anúncios de exemplo. Perfil, anúncios novos e favoritos ficam em memória durante a sessão de demonstração. Login, cadastro, mensagens e alteração de senha ainda dependem de integração com um backend para uso real.

## Verificação

```sh
flutter analyze
flutter test
```
