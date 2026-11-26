import 'dart:typed_data';

class Conta {
  const Conta(this.nome, this.email, {this.telefone = '', this.foto});
  final String nome, email, telefone;
  final Uint8List? foto;
  String get inicial => nome.isEmpty ? 'U' : nome.substring(0, 1).toUpperCase();
}

class Anuncio {
  const Anuncio(
    this.nome,
    this.preco,
    this.icone, {
    this.vendido = false,
    this.descricao = '',
    this.condicao = '',
    this.ano = '',
    this.foto,
  });
  final String nome, preco, icone, descricao, condicao, ano;
  final bool vendido;
  final Uint8List? foto;
}

const catalogoInicial = [
  Anuncio('Nintendo 3DS Aqua Blue', '200', '🎮'),
  Anuncio('Super Nintendo completo', '1.000', '🕹️', vendido: true),
  Anuncio('Atari 2600 + joystick', '800', '🎛️'),
  Anuncio('PlayStation 1 Slim', '350', '🎮', vendido: true),
];
