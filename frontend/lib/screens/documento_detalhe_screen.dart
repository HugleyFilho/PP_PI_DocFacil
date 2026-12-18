import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/code_block.dart';
import 'documento_form_screen.dart';

/// Leitura do documento: texto adaptado, código, links, favorito, editar e excluir.
class DocumentoDetalheScreen extends StatefulWidget {
  final int id;

  const DocumentoDetalheScreen({super.key, required this.id});

  @override
  State<DocumentoDetalheScreen> createState() => _DocumentoDetalheScreenState();
}

class _DocumentoDetalheScreenState extends State<DocumentoDetalheScreen> {
  Documento? _doc;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final doc = await ApiService.obterDocumento(widget.id);
      if (mounted) setState(() => _doc = doc);
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    }
  }

  void _mostrar(String mensagem) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Future<void> _favoritar() async {
    try {
      final doc = await ApiService.alternarFavorito(widget.id);
      if (mounted) setState(() => _doc = doc);
    } on ApiException catch (e) {
      _mostrar(e.mensagem);
    }
  }

  Future<void> _editar() async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => DocumentoFormScreen(documento: _doc)),
    );
    if (salvou == true) _carregar();
  }

  Future<void> _excluir() async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir documento?'),
        content: const Text('Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir')),
        ],
      ),
    );
    if (confirmou != true) return;
    try {
      await ApiService.excluirDocumento(widget.id);
      if (mounted) Navigator.pop(context);
    } on ApiException catch (e) {
      _mostrar(e.mensagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final doc = _doc;
    return Scaffold(
      appBar: AppBar(
        actions: doc == null
            ? null
            : [
                IconButton(
                  tooltip: doc.favorito ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
                  icon: Icon(doc.favorito ? Icons.star : Icons.star_border,
                      color: doc.favorito ? corDestaque : null),
                  onPressed: _favoritar,
                ),
                IconButton(tooltip: 'Editar', icon: const Icon(Icons.edit_outlined), onPressed: _editar),
                IconButton(tooltip: 'Excluir', icon: const Icon(Icons.delete_outline), onPressed: _excluir),
              ],
      ),
      body: _erro != null
          ? Center(child: Text(_erro!))
          : doc == null
              ? const Center(child: CircularProgressIndicator())
              : _conteudo(doc),
    );
  }

  Widget _conteudo(Documento doc) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        Text(doc.titulo,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700, color: corTinta)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            Chip(label: Text(doc.trilha.nome)),
            Chip(label: Text(doc.trilha.tecnologia)),
            Chip(label: Text(rotuloNivel(doc.trilha.nivel))),
          ],
        ),
        const SizedBox(height: 16),
        Text(doc.conteudo, style: Theme.of(context).textTheme.bodyLarge),
        if (doc.codigoExemplo != null) ...[
          const SizedBox(height: 20),
          CodeBlock(codigo: doc.codigoExemplo!),
        ],
        if (doc.urlOriginal != null) _link('Documentação original', doc.urlOriginal!),
        if (doc.videoUrl != null) _link('Videoaula', doc.videoUrl!),
      ],
    );
  }

  Widget _link(String rotulo, String url) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rotulo, style: const TextStyle(fontWeight: FontWeight.w600)),
          SelectableText(url, style: const TextStyle(color: corDestaque)),
        ],
      ),
    );
  }
}
