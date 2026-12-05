import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/pet.dart';

/// Erro com mensagem pronta para mostrar ao usuário.
class ApiException implements Exception {
  final String mensagem;

  ApiException(this.mensagem);

  @override
  String toString() => mensagem;
}

/// Comunicação com a API REST do pet shop (pasta api/ do repositório).
class PetApiService {
  PetApiService({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ?? _urlPadrao(),
        _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  static const _timeout = Duration(seconds: 10);
  static const _headers = {'Content-Type': 'application/json; charset=utf-8'};

  /// Endereço da API. Pode ser trocado com:
  ///   flutter run --dart-define=API_URL=http://192.168.0.10:8000
  /// No emulador Android, o "localhost" do computador é 10.0.2.2.
  static String _urlPadrao() {
    const definida = String.fromEnvironment('API_URL');
    if (definida.isNotEmpty) return definida;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  Uri _uri(String caminho) => Uri.parse('$baseUrl$caminho');

  /// GET /pets
  Future<List<Pet>> listar() async {
    final resp = await _enviar(() => _client.get(_uri('/pets')));
    final lista = jsonDecode(utf8.decode(resp.bodyBytes)) as List<dynamic>;
    return lista
        .map((item) => Pet.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// POST /pets
  Future<Pet> criar(Pet pet) async {
    final resp = await _enviar(() => _client.post(
          _uri('/pets'),
          headers: _headers,
          body: jsonEncode(pet.toJson()),
        ));
    return Pet.fromJson(jsonDecode(utf8.decode(resp.bodyBytes)));
  }

  /// PUT /pets/{id}
  Future<Pet> atualizar(Pet pet) async {
    final resp = await _enviar(() => _client.put(
          _uri('/pets/${pet.id}'),
          headers: _headers,
          body: jsonEncode(pet.toJson()),
        ));
    return Pet.fromJson(jsonDecode(utf8.decode(resp.bodyBytes)));
  }

  /// DELETE /pets/{id}
  Future<void> excluir(int id) async {
    await _enviar(() => _client.delete(_uri('/pets/$id')));
  }

  Future<http.Response> _enviar(Future<http.Response> Function() requisicao) async {
    http.Response resp;
    try {
      resp = await requisicao().timeout(_timeout);
    } on TimeoutException {
      throw ApiException('A API não respondeu a tempo.');
    } catch (_) {
      throw ApiException(
          'Não foi possível conectar à API em $baseUrl.\nVerifique se ela está rodando.');
    }

    if (resp.statusCode >= 200 && resp.statusCode < 300) return resp;

    switch (resp.statusCode) {
      case 404:
        throw ApiException('Registro não encontrado. Atualize a lista.');
      case 422:
        throw ApiException('Dados inválidos: preencha todos os campos.');
      default:
        throw ApiException('Erro ${resp.statusCode} na API.');
    }
  }
}
