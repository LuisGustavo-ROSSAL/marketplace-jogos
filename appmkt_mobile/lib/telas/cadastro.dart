import 'package:flutter/material.dart';
import '../modelos.dart';
import '../widgets/autenticacao.dart';

class CadastroPage extends StatelessWidget {
  const CadastroPage({super.key, required this.onEnter, required this.onLogin});
  final ValueChanged<Conta> onEnter;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) =>
      Autenticacao(cadastro: true, onEnter: onEnter, onSwitch: onLogin);
}
