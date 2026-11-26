import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../modelos.dart';
import '../widgets/seletor_foto.dart';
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
  final int totalAnuncios;
  final ValueChanged<Conta> onSave;
  final VoidCallback onAnuncios;

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final form = GlobalKey<FormState>();
  late final nome = TextEditingController(text: widget.conta.nome);
  late final email = TextEditingController(text: widget.conta.email);
  late final telefone = TextEditingController(text: widget.conta.telefone);
  late Uint8List? foto = widget.conta.foto;

  @override
  void dispose() {
    nome.dispose();
    email.dispose();
    telefone.dispose();
    super.dispose();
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
              final avatar = Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 45,
                    backgroundColor: muted,
                    child: CircleAvatar(
                      radius: 43,
                      backgroundColor: const Color(0xff0c0e15),
                      foregroundColor: Colors.white,
                      backgroundImage: foto == null ? null : MemoryImage(foto!),
                      child: foto == null
                          ? Text(
                              widget.conta.inicial,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: () async {
                      final bytes = await selecionarFoto(context);
                      if (mounted && bytes != null) {
                        setState(() => foto = bytes);
                      }
                    },
                    child: const Text(
                      'Alterar foto',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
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
                    const SizedBox(height: 12),
                    LabeledField(
                      'Telefone',
                      controller: telefone,
                      hint: '(00) 00000-0000',
                      keyboard: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    const LabeledField(
                      'Membro desde',
                      hint: 'Hoje',
                      readOnly: true,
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
                    '${widget.totalAnuncios} itens publicados',
                    style: const TextStyle(color: muted),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Estrelas / avaliações',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '★★★★★   4,8 como vendedor',
                    style: TextStyle(color: muted),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Segurança',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => showAviso(
                      context,
                      'A alteração de senha requer integração com o serviço de autenticação.',
                    ),
                    child: const Text('Alterar senha  →'),
                  ),
                  const SizedBox(height: 16),
                  action('Salvar alterações', () {
                    if (!form.currentState!.validate()) return;
                    widget.onSave(
                      Conta(
                        nome.text.trim(),
                        email.text.trim(),
                        telefone: telefone.text.trim(),
                        foto: foto,
                      ),
                    );
                    showAviso(context, 'Alterações salvas nesta sessão.');
                  }),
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
