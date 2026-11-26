import 'package:flutter/material.dart';
import '../widgets/autenticacao.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key, required this.onEnter, required this.onCadastro});
  final EnviarCredenciais onEnter;
  final VoidCallback onCadastro;

  @override
  Widget build(BuildContext context) =>
      Autenticacao(cadastro: false, onEnter: onEnter, onSwitch: onCadastro);
}
