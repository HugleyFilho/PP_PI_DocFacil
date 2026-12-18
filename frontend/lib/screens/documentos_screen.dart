import 'dart:async';

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/api_service.dart';
import '../theme.dart';
import 'documento_detalhe_screen.dart';
import 'documento_form_screen.dart';

/// Lista de documentos com busca por palavra-chave e filtros.
class DocumentosScreen extends StatefulWidget {
  const DocumentosScreen({super.key});

  @override
  State<DocumentosScreen> createState() => _DocumentosScreenState();
}

class _DocumentosScreenState extends State<DocumentosScreen> {
  List<Documento>? _documentos;
  List<Trilha> _trilhas = [];
  String _busca = '';
  int? _trilhaId;
  bool _apenasFavoritos = false;
  String? _erro;
  Timer? _espera;

  @override
  void initState() {
    super.initState();
    _carregarTrilhas();
    _carregar();
  }

  @override
  void dispose() {
    _espera?.cancel();
    super.dispose();
  }

  Future<void> _carregarTrilhas() async {
    try {
      final trilhas = await ApiService.listarTrilhas();
      if (mounted) setState(() => _trilhas = trilhas);
    } on ApiException {
      // O erro de conexão será exibido pela listagem principal.
    }
  }

  Future<void> _carregar() async {
    try {
      final docs = await ApiService.listarDocumentos(
        busca: _busca,
        trilhaId: _trilhaId,
        apenasFavoritos: _apenasFavoritos,
      );
      if (!mounted) return;
      setState(() {
        _documentos = docs;
        _erro = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    }
  }

  void _aoDigitar(String texto) {
    _busca = texto;
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 350), _carregar);
  }

  Future<void> _abrir(Widget tela) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => tela));
    _carregarTrilhas();
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DocFácil', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrir(const DocumentoFormScreen()),
        icon: const Icon(Icons.add),
        label: const Text('Novo documento'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: _aoDigitar,
              decoration: const InputDecoration(
                hintText: 'Buscar por título, conteúdo ou tecnologia',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<int?>(
                    isExpanded: true,
                    value: _trilhaId,
                    underline: const SizedBox.shrink(),
                    hint: const Text('Todas as trilhas'),
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('Todas as trilhas')),
                      ..._trilhas.map((t) => DropdownMenuItem<int?>(
                            value: t.id,
                            child: Text('${t.nome} (${rotuloNivel(t.nivel)})',
                                overflow: TextOverflow.ellipsis),
                          )),
                    ],
                    onChanged: (v) {
                      setState(() => _trilhaId = v);
                      _carregar();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Favoritos'),
                  selected: _apenasFavoritos,
                  onSelected: (v) {
                    setState(() => _apenasFavoritos = v);
                    _carregar();
                  },
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(child: _corpo()),
        ],
      ),
    );
  }

  Widget _corpo() {
    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_erro!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _carregar, child: const Text('Tentar novamente')),
            ],
          ),
        ),
      );
    }
    if (_documentos == null) return const Center(child: CircularProgressIndicator());
    if (_documentos!.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Nenhum documento encontrado. Ajuste a busca ou cadastre um novo documento.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: 96),
        itemCount: _documentos!.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, i) {
          final d = _documentos![i];
          return ListTile(
            title: Text(d.titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
              '${d.trilha.nome} • ${d.trilha.tecnologia} • ${rotuloNivel(d.trilha.nivel)}',
            ),
            trailing: d.favorito
                ? const Icon(Icons.star, color: corDestaque, semanticLabel: 'Favorito')
                : null,
            onTap: () => _abrir(DocumentoDetalheScreen(id: d.id)),
          );
        },
      ),
    );
  }
}
