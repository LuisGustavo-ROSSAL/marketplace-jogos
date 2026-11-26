import 'package:flutter/material.dart';
import '../api.dart';
import 'visual.dart';

typedef EnviarCredenciais =
    Future<void> Function(String nome, String email, String senha);

class Autenticacao extends StatefulWidget {
  const Autenticacao({
    super.key,
    required this.cadastro,
    required this.onEnter,
    required this.onSwitch,
  });
  final bool cadastro;
  final EnviarCredenciais onEnter;
  final VoidCallback onSwitch;

  @override
  State<Autenticacao> createState() => _AutenticacaoState();
}

class _AutenticacaoState extends State<Autenticacao> {
  final nome = TextEditingController();
  final email = TextEditingController();
  final senha = TextEditingController();
  bool enviando = false;
  String? erro;

  @override
  void dispose() {
    nome.dispose();
    email.dispose();
    senha.dispose();
    super.dispose();
  }

  Future<void> enter() async {
    if (enviando) return;
    final nomeDigitado = nome.text.trim();
    final emailDigitado = email.text.trim();
    final senhaDigitada = senha.text;
    if (!emailDigitado.contains('@') ||
        senhaDigitada.isEmpty ||
        (widget.cadastro &&
            (nomeDigitado.length < 3 || senhaDigitada.length < 6))) {
      setState(
        () => erro = 'Confira o e-mail, a senha e os campos obrigatórios.',
      );
      return;
    }

    setState(() {
      enviando = true;
      erro = null;
    });
    try {
      await widget.onEnter(nomeDigitado, emailDigitado, senhaDigitada);
    } catch (falha) {
      if (mounted) {
        setState(
          () => erro = falha is ErroApi
              ? falha.mensagem
              : 'Não foi possível iniciar a sessão.',
        );
      }
    } finally {
      if (mounted) setState(() => enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: PageWidth(
      top: 38,
      child: Container(
        width: 500,
        decoration: panel(color: deep, border: const Color(0xff8867d4)),
        padding: EdgeInsets.all(
          MediaQuery.sizeOf(context).width < 550 ? 24 : 48,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 90,
                height: 90,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xff0d0f16),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xffaeb5c8), width: 2),
                ),
                child: const Text(
                  'J',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(child: eyebrow('BEM-VINDO À JOGADA')),
            const SizedBox(height: 11),
            Center(
              child: heading(
                widget.cadastro ? 'Crie sua conta' : 'Entre na sua conta',
                size: 34,
              ),
            ),
            const SizedBox(height: 27),
            if (widget.cadastro) ...[
              LabeledField(
                'Nome completo',
                hint: 'Como podemos te chamar?',
                round: true,
                controller: nome,
              ),
              const SizedBox(height: 15),
            ],
            LabeledField(
              'Email',
              hint: 'voce@email.com',
              round: true,
              controller: email,
              keyboard: TextInputType.emailAddress,
            ),
            const SizedBox(height: 15),
            LabeledField(
              'Senha',
              hint: widget.cadastro ? 'Mínimo de 6 caracteres' : 'Sua senha',
              round: true,
              secret: true,
              controller: senha,
              onSubmitted: (_) => enter(),
            ),
            if (erro case final mensagem?) Text(mensagem),
            const SizedBox(height: 22),
            Center(
              child: action(
                enviando
                    ? 'Enviando…'
                    : widget.cadastro
                    ? 'Criar conta  →'
                    : 'Entrar  →',
                enviando ? null : enter,
                auth: true,
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: TextButton(
                onPressed: enviando ? null : widget.onSwitch,
                child: Text(
                  widget.cadastro
                      ? 'Já tenho uma conta'
                      : 'Ainda não tenho uma conta',
                  style: const TextStyle(
                    color: muted,
                    decoration: TextDecoration.underline,
                    decorationColor: muted,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
