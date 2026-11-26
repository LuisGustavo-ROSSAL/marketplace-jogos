import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'modelos.dart';

class SessaoStorage {
  const SessaoStorage();
  static const _storage = FlutterSecureStorage();
  static const _key = 'jogada_access_token';

  Future<String?> read() => _storage.read(key: _key);
  Future<void> write(String token) => _storage.write(key: _key, value: token);
  Future<void> clear() => _storage.delete(key: _key);
}

class ErroApi implements Exception {
  const ErroApi(this.mensagem, [this.status]);
  final String mensagem;
  final int? status;

  @override
  String toString() => mensagem;
}

class MarketplaceApi {
  MarketplaceApi(this.client);
  final http.Client client;

  static const _config = String.fromEnvironment('API_BASE_URL');

  String get _baseUrl {
    if (_config.isNotEmpty) return _config.replaceFirst(RegExp(r'/+$'), '');
    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : 'localhost';
    return 'http://$host:3001/api';
  }

  Future<({String token, Conta conta})> autenticar({
    required bool cadastro,
    required String nome,
    required String email,
    required String senha,
  }) async {
    final json =
        await _request(
              'POST',
              cadastro ? '/auth/register' : '/auth/login',
              body: cadastro
                  ? {'name': nome, 'email': email, 'passwordHash': senha}
                  : {'email': email, 'password': senha},
            )
            as Map<String, dynamic>;
    final token = json['access_token'] as String;
    if (token.isEmpty) throw const ErroApi('Resposta de login inválida.');
    return (token: token, conta: Conta.fromJson(json['user']));
  }

  Future<List<Anuncio>> catalogo() async {
    final json = await _request('GET', '/colecoes') as List<dynamic>;
    return json.map((item) => Anuncio.fromJson(item)).toList();
  }

  Future<Anuncio> buscarAnuncio(int id) async =>
      Anuncio.fromJson(await _request('GET', '/colecoes/$id'));

  Future<Conta> perfil(int id, String token) async =>
      Conta.fromJson(await _request('GET', '/usuarios/$id', token: token));

  Future<Conta> salvarPerfil(
    int id,
    String token,
    String nome,
    String email,
  ) async => Conta.fromJson(
    await _request(
      'PATCH',
      '/usuarios/$id',
      token: token,
      body: {'nome': nome, 'email': email},
    ),
  );

  Future<Anuncio> publicar(Map<String, Object?> dados, String token) async =>
      Anuncio.fromJson(
        await _request('POST', '/colecoes', token: token, body: dados),
      );

  Future<dynamic> _request(
    String method,
    String path, {
    String? token,
    Map<String, Object?>? body,
  }) async {
    final request = http.Request(method, Uri.parse('$_baseUrl$path'));
    request.headers['Accept'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=UTF-8';
      request.body = jsonEncode(body);
    }

    late final http.Response response;
    try {
      response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ErroApi('A API demorou para responder. Tente novamente.');
    } on http.ClientException {
      throw const ErroApi('Não foi possível conectar à API.');
    }

    final status = response.statusCode;
    dynamic json;
    try {
      json = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      if (status >= 200 && status < 300) {
        throw const ErroApi('A API retornou uma resposta inválida.');
      }
    }

    if (status >= 200 && status < 300) return json;
    final message = json is Map<String, dynamic> ? json['message'] : null;
    throw ErroApi(
      status >= 500
          ? 'A API não conseguiu concluir a operação.'
          : switch (message) {
              String value => value,
              List values => values.join('\n'),
              _ => 'A API retornou o erro $status.',
            },
      status,
    );
  }
}
