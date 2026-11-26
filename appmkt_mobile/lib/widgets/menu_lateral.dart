import 'package:flutter/material.dart';
import '../modelos.dart';
import 'visual.dart';

enum Destino {
  login,
  cadastro,
  home,
  criarAnuncio,
  perfil,
  anuncios,
  favoritos,
  mensagens,
  configuracoes,
}

class MenuLateral extends StatelessWidget {
  const MenuLateral({super.key, required this.conta, required this.onNavigate});
  final Conta? conta;
  final ValueChanged<Destino> onNavigate;

  @override
  Widget build(BuildContext context) {
    void open(Destino destino) {
      Navigator.pop(context);
      onNavigate(destino);
    }

    Widget item(IconData icon, String text, Destino destino) => ListTile(
      leading: Icon(icon, color: Colors.white, size: 20),
      dense: true,
      title: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 15),
      ),
      onTap: () => open(destino),
    );
    return Drawer(
      width: 346,
      backgroundColor: const Color(0xff245d9f),
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'JOGADA.',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fechar menu',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Material(
                color: const Color(0xff194881),
                borderRadius: BorderRadius.circular(11),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: deep,
                    foregroundColor: Colors.white,
                    backgroundImage: conta?.foto == null
                        ? null
                        : MemoryImage(conta!.foto!),
                    child: conta?.foto == null
                        ? Text(conta?.inicial ?? 'U')
                        : null,
                  ),
                  title: Text(
                    conta == null
                        ? 'Bem-vindo à Jogada'
                        : 'Olá, ${conta!.nome}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    conta == null ? 'Entrar' : 'Ver meu perfil',
                    style: const TextStyle(color: muted),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: muted),
                  onTap: () =>
                      open(conta == null ? Destino.login : Destino.perfil),
                ),
              ),
              const SizedBox(height: 15),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    item(Icons.home_outlined, 'Início', Destino.home),
                    item(Icons.add, 'Criar anúncio', Destino.criarAnuncio),
                    item(Icons.list_alt, 'Meus anúncios', Destino.anuncios),
                    item(Icons.favorite_border, 'Favoritos', Destino.favoritos),
                    item(
                      Icons.chat_bubble_outline,
                      'Mensagens',
                      Destino.mensagens,
                    ),
                    item(
                      Icons.settings_outlined,
                      'Configurações',
                      Destino.configuracoes,
                    ),
                  ],
                ),
              ),
              if (conta != null) ...[
                const Divider(color: Color(0x55ffffff)),
                item(Icons.logout, 'Sair', Destino.login),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
