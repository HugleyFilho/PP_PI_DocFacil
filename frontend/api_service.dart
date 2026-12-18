import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/models.dart';

/// Erro devolvido pela API (ou falha de conexão), com mensagens por campo.
class ApiException implements Exception {
  final String mensagem;
  final Map<String, String> campos;

  ApiException(this.mensagem, [this.campos = const {}]);

  @override
  String toString() => mensagem;
}

/// Única classe que conversa com o backend Flask.
class ApiService {
  static const _cabecalhos = {'Content-Type': 'application/json; charset=utf-8'};

  static Uri _uri(String caminho, [Map<String, String>? consulta]) {
    final uri = Uri.parse('$apiBaseUrl$caminho');
    return (consulta == null || consulta.isEmpty)
        ? uri
        : uri.replace(queryParameters: consulta);
  }

  static Future<dynamic> _enviar(Future<http.Response> Function() requisicao) async {
    final http.Response resposta;
    try {
      resposta = await requisicao().timeout(const Duration(seconds: 10));
    } catch (_) {
      throw ApiException(
          'Não foi possível conectar ao servidor. Verifique se a API está em execução.');
    }

    final corpo = resposta.body.isEmpty
        ? null
        : jsonDecode(utf8.decode(resposta.bodyBytes));

    if (resposta.statusCode >= 400) {
      final mensagem = (corpo is Map && corpo['erro'] is String)
          ? corpo['erro'] as String
          : 'Erro inesperado (${resposta.statusCode}).';
      final campos = <String, String>{};
      if (corpo is Map && corpo['campos'] is Map) {
        (corpo['campos'] as Map).forEach((k, v) => campos[k.toString()] = v.toString());
      }
      throw ApiException(mensagem, campos);
    }
    return corpo;
  }

  // ---- Trilhas (cadastro auxiliar) ----
  static Future<List<Trilha>> listarTrilhas() async {
    final dados = await _enviar(() => http.get(_uri('/trilhas'))) as List;
    return dados.map((e) => Trilha.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<Trilha> criarTrilha(Map<String, dynamic> dados) async {
    final r = await _enviar(
        () => http.post(_uri('/trilhas'), headers: _cabecalhos, body: jsonEncode(dados)));
    return Trilha.fromJson(r as Map<String, dynamic>);
  }

  // ---- Documentos (CRUD) ----
  static Future<List<Documento>> listarDocumentos({
    String busca = '',
    int? trilhaId,
    bool apenasFavoritos = false,
  }) async {
    final consulta = <String, String>{
      if (busca.trim().isNotEmpty) 'q': busca.trim(),
      if (trilhaId != null) 'trilha_id': '$trilhaId',
      if (apenasFavoritos) 'favoritos': '1',
    };
    final dados = await _enviar(() => http.get(_uri('/documentos', consulta))) as List;
    return dados.map((e) => Documento.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<Documento> obterDocumento(int id) async {
    final r = await _enviar(() => http.get(_uri('/documentos/$id')));
    return Documento.fromJson(r as Map<String, dynamic>);
  }

  static Future<Documento> criarDocumento(Map<String, dynamic> dados) async {
    final r = await _enviar(
        () => http.post(_uri('/documentos'), headers: _cabecalhos, body: jsonEncode(dados)));
    return Documento.fromJson(r as Map<String, dynamic>);
  }

  static Future<Documento> editarDocumento(int id, Map<String, dynamic> dados) async {
    final r = await _enviar(() =>
        http.put(_uri('/documentos/$id'), headers: _cabecalhos, body: jsonEncode(dados)));
    return Documento.fromJson(r as Map<String, dynamic>);
  }

  static Future<Documento> alternarFavorito(int id) async {
    final r = await _enviar(() => http.patch(_uri('/documentos/$id/favorito')));
    return Documento.fromJson(r as Map<String, dynamic>);
  }

  static Future<void> excluirDocumento(int id) async {
    await _enviar(() => http.delete(_uri('/documentos/$id')));
  }

  // ---- Resumo ----
  static Future<Resumo> obterResumo() async {
    final r = await _enviar(() => http.get(_uri('/resumo')));
    return Resumo.fromJson(r as Map<String, dynamic>);
  }
}
