import 'dart:typed_data';

class Conta {
  const Conta(this.id, this.nome, this.email, this.role);
  final int id;
  final String nome, email, role;

  factory Conta.fromJson(Map<String, dynamic> json) => Conta(
    (json['sub'] ?? json['id']) as int,
    (json['name'] ?? json['nome']) as String,
    json['email'] as String,
    json['role'] as String,
  );

  String get inicial => nome.isEmpty ? 'U' : nome.substring(0, 1).toUpperCase();
}

class Anuncio {
  const Anuncio({
    required this.id,
    required this.nome,
    this.idVendedor,
    this.preco,
    this.vendido = false,
    this.descricao,
    this.condicao,
    this.ano,
    this.imagemUrl,
    this.nomeVendedor,
  });

  final int id;
  final int? idVendedor, ano;
  final num? preco;
  final bool vendido;
  final String nome;
  final String? descricao, condicao, imagemUrl, nomeVendedor;

  factory Anuncio.fromJson(Map<String, dynamic> json) => Anuncio(
    id: json['id'] as int,
    nome: json['nomeConsole'] as String,
    idVendedor: json['idVendedor'] as int?,
    preco: json['preco'] as num?,
    condicao: json['condicao'] as String?,
    ano: json['ano'] as int?,
    descricao: json['descricao'] as String?,
    imagemUrl: json['imagemUrl'] as String?,
    nomeVendedor: json['vendedor']?['nome'] as String?,
    vendido: (json['transacoes'] as List<dynamic>? ?? []).any(
      (venda) => venda['idComprador'] != null,
    ),
  );

  String get precoFormatado => preco == null
      ? 'Preço a consultar'
      : 'R\$ ${preco!.toStringAsFixed(2).replaceAll('.', ',')}';
}

class RascunhoAnuncio {
  const RascunhoAnuncio({
    required this.nome,
    required this.preco,
    required this.condicao,
    required this.ano,
    required this.descricao,
    this.foto,
  });

  final String nome, preco, condicao, ano, descricao;
  final Uint8List? foto;
}
