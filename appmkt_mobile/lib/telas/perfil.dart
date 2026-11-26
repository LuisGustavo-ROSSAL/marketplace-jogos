import 'package:flutter/material.dart';
import '../modelos.dart';
import '../api.dart';
import '../widgets/visual.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({
    super.key,
    required this.conta,
    required this.totalAnuncios,
    required this.onSave,
    required this.onAnuncios,
  });
  final Conta conta;
  final int? totalAnuncios;
  final Future<void> Function(String nome, String email) onSave;
  final VoidCallback onAnuncios;

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final form = GlobalKey<FormState>();
  late final nome = TextEditingController(text: widget.conta.nome);
  late final email = TextEditingController(text: widget.conta.email);
  bool salvando = false;
  String? erro;

  @override
  void dispose() {
    nome.dispose();
    email.dispose();
    super.dispose();
  }

  Future<void> salvar() async {
    if (salvando || !form.currentState!.validate()) return;
    setState(() {
      salvando = true;
      erro = null;
    });
    try {
      await widget.onSave(nome.text.trim(), email.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Alterações salvas.')));
      }
    } catch (falha) {
      if (mounted) {
        setState(
          () => erro = falha is ErroApi
              ? falha.mensagem
              : 'Não foi possível salvar o perfil.',
        );
      }
    } finally {
      if (mounted) setState(() => salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: PageWidth(
      top: 48,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          eyebrow('SUA CONTA NA COMUNIDADE'),
          const SizedBox(height: 8),
          heading('Perfil do usuário'),
          const SizedBox(height: 26),
          LayoutBuilder(
            builder: (context, box) {
              final wide = box.maxWidth >= 820;
              final avatar = CircleAvatar(
                radius: 45,
                backgroundColor: const Color(0xff0c0e15),
                foregroundColor: Colors.white,
                child: Text(
                  widget.conta.inicial,
                  style: const TextStyle(fontSize: 32),
                ),
              );
              final fields = Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LabeledField(
                      'Nome completo',
                      controller: nome,
                      validator: (value) =>
                          value!.trim().isEmpty ? 'Informe seu nome.' : null,
                    ),
                    const SizedBox(height: 12),
                    LabeledField(
                      'Email',
                      controller: email,
                      keyboard: TextInputType.emailAddress,
                      validator: (value) => !value!.contains('@')
                          ? 'Informe um email válido.'
                          : null,
                    ),
                  ],
                ),
              );
              final account = Container(
                decoration: panel(border: const Color(0xff6279ae), radius: 11),
                padding: const EdgeInsets.all(20),
                child: wide
                    ? Row(
                        children: [
                          SizedBox(width: 128, child: avatar),
                          const SizedBox(width: 18),
                          Expanded(child: fields),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [avatar, const SizedBox(height: 14), fields],
                      ),
              );
              final activity = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  eyebrow('ATIVIDADE'),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: widget.onAnuncios,
                    child: const Text(
                      'Meus anúncios',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.totalAnuncios == null
                        ? 'Ver anúncios publicados'
                        : '${widget.totalAnuncios} itens publicados',
                    style: const TextStyle(color: muted),
                  ),
                  const SizedBox(height: 16),
                  if (erro case final mensagem?) Text(mensagem),
                  action(
                    salvando ? 'Salvando…' : 'Salvar alterações',
                    salvando ? null : salvar,
                  ),
                ],
              );
              return Container(
                decoration: panel(),
                padding: EdgeInsets.all(wide ? 48 : 18),
                child: wide
                    ? Row(
                        children: [
                          Expanded(flex: 6, child: account),
                          const SizedBox(width: 64),
                          Expanded(flex: 5, child: activity),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          account,
                          const SizedBox(height: 24),
                          activity,
                        ],
                      ),
              );
            },
          ),
          const SizedBox(height: 32),
          const Divider(color: Color(0x55ffffff)),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'JOGADA.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: widget.onAnuncios,
                child: const Text(
                  'Minha coleção  →',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
