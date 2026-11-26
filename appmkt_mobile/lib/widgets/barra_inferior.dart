import 'package:flutter/material.dart';

import '../modelos.dart';
import 'visual.dart';

class BarraInferior extends StatelessWidget {
  const BarraInferior({
    super.key,
    required this.conta,
    required this.buscaAberta,
    required this.onMenu,
    required this.onBusca,
    required this.onHome,
    required this.onAnuncio,
    required this.onConta,
  });

  final Conta? conta;
  final bool buscaAberta;
  final VoidCallback onMenu, onBusca, onHome, onAnuncio, onConta;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(10, 0, 10, 10),
    child: Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 510),
        child: Material(
          color: const Color(0xfffafaf8),
          elevation: 6,
          shadowColor: const Color(0x660b1238),
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            child: Row(
              children: [
                Expanded(
                  child: IconButton(
                    tooltip: 'Abrir menu',
                    onPressed: onMenu,
                    icon: const Icon(Icons.menu, color: deep),
                  ),
                ),
                Expanded(
                  child: IconButton(
                    tooltip: buscaAberta ? 'Fechar busca' : 'Buscar',
                    onPressed: onBusca,
                    icon: Icon(
                      buscaAberta ? Icons.close : Icons.search,
                      color: blue,
                      size: 27,
                    ),
                  ),
                ),
                Expanded(
                  child: IconButton(
                    tooltip: 'Início',
                    onPressed: onHome,
                    icon: Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: panel(color: blue, radius: 10),
                      child: const Text(
                        'J',
                        style: TextStyle(
                          fontFamily: 'Jogada Serif',
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: IconButton(
                    tooltip: 'Criar anúncio',
                    onPressed: onAnuncio,
                    icon: const CircleAvatar(
                      radius: 16,
                      backgroundColor: blue,
                      foregroundColor: Colors.white,
                      child: Icon(Icons.add, size: 20),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Tooltip(
                    message: conta == null ? 'Acessar conta' : 'Meu perfil',
                    child: FilledButton(
                      onPressed: onConta,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xff101010),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        minimumSize: const Size(0, 38),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 10,
                            backgroundColor: Colors.white,
                            foregroundColor: deep,
                            backgroundImage: conta?.foto == null
                                ? null
                                : MemoryImage(conta!.foto!),
                            child: conta?.foto == null
                                ? Text(
                                    conta?.inicial ?? 'U',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              conta?.nome ?? 'Entrar',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
