import 'package:flutter/material.dart';
import '../modelos.dart';
import 'visual.dart';

class Autenticacao extends StatefulWidget {
  const Autenticacao({
    super.key,
    required this.cadastro,
    required this.onEnter,
    required this.onSwitch,
  });
  final bool cadastro;
  final ValueChanged<Conta> onEnter;
  final VoidCallback onSwitch;

  @override
  State<Autenticacao> createState() => _AutenticacaoState();
}

class _AutenticacaoState extends State<Autenticacao> {
  final nome = TextEditingController();
  final email = TextEditingController();

  @override
  void dispose() {
    nome.dispose();
    email.dispose();
    super.dispose();
  }

  void enter() {
    final label = nome.text.trim();
    final address = email.text.trim();
    widget.onEnter(
      Conta(
        label.isEmpty ? 'Luis Gustavo' : label,
        address.isEmpty ? 'usuario@email.com' : address,
      ),
    );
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
              hint: 'Mínimo de 6 caracteres',
              round: true,
              secret: true,
              onSubmitted: (_) => enter(),
            ),
            const SizedBox(height: 22),
            Center(
              child: action(
                widget.cadastro ? 'Criar conta  →' : 'Entrar  →',
                enter,
                auth: true,
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: TextButton(
                onPressed: widget.onSwitch,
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
