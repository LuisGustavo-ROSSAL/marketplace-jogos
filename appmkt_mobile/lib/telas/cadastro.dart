import 'package:flutter/material.dart';
import '../widgets/autenticacao.dart';

class CadastroPage extends StatelessWidget {
  const CadastroPage({super.key, required this.onEnter, required this.onLogin});
  final EnviarCredenciais onEnter;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) =>
      Autenticacao(cadastro: true, onEnter: onEnter, onSwitch: onLogin);
}
