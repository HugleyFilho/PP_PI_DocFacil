import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/api_service.dart';

/// Cadastro auxiliar: listagem e criação de trilhas.
class TrilhasScreen extends StatefulWidget {
  const TrilhasScreen({super.key});

  @override
  State<TrilhasScreen> createState() => _TrilhasScreenState();
}

class _TrilhasScreenState extends State<TrilhasScreen> {
  List<Trilha>? _trilhas;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final trilhas = await ApiService.listarTrilhas();
      if (mounted) {
        setState(() {
          _trilhas = trilhas;
          _erro = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    }
  }

  Future<void> _nova() async {
    final criou = await showDialog<bool>(
      context: context,
      builder: (_) => const _TrilhaDialog(),
    );
    if (criou == true) _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trilhas', style: TextStyle(fontWeight: FontWeight.w700))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _nova,
        icon: const Icon(Icons.add),
        label: const Text('Nova trilha'),
      ),
      body: _erro != null
          ? Center(child: Text(_erro!))
          : _trilhas == null
              ? const Center(child: CircularProgressIndicator())
              : _trilhas!.isEmpty
                  ? const Center(child: Text('Nenhuma trilha cadastrada. Crie a primeira trilha.'))
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 96),
                      itemCount: _trilhas!.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, i) {
                        final t = _trilhas![i];
                        return ListTile(
                          title: Text(t.nome, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            '${t.tecnologia} • ${rotuloNivel(t.nivel)}'
                            '${t.descricao != null ? '\n${t.descricao}' : ''}',
                          ),
                          isThreeLine: t.descricao != null,
                          trailing: Text('${t.totalDocumentos} doc.'),
                        );
                      },
                    ),
    );
  }
}

class _TrilhaDialog extends StatefulWidget {
  const _TrilhaDialog();

  @override
  State<_TrilhaDialog> createState() => _TrilhaDialogState();
}

class _TrilhaDialogState extends State<_TrilhaDialog> {
  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _tecnologia = TextEditingController();
  final _descricao = TextEditingController();
  String _nivel = 'iniciante';
  Map<String, String> _errosServidor = {};
  String? _mensagem;
  bool _salvando = false;

  @override
  void dispose() {
    _nome.dispose();
    _tecnologia.dispose();
    _descricao.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    setState(() {
      _errosServidor = {};
      _mensagem = null;
    });
    if (!_form.currentState!.validate()) return;
    setState(() => _salvando = true);
    try {
      await ApiService.criarTrilha({
        'nome': _nome.text,
        'tecnologia': _tecnologia.text,
        'nivel': _nivel,
        'descricao': _descricao.text,
      });
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errosServidor = e.campos;
        _mensagem = e.campos.isEmpty ? e.mensagem : null;
        _salvando = false;
      });
    }
  }

  String? _obrigatorio(String? v, String msg) => (v == null || v.trim().isEmpty) ? msg : null;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nova trilha'),
      content: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nome,
                decoration: InputDecoration(labelText: 'Nome', errorText: _errosServidor['nome']),
                validator: (v) => _obrigatorio(v, 'Informe o nome.'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tecnologia,
                decoration: InputDecoration(
                    labelText: 'Tecnologia', errorText: _errosServidor['tecnologia']),
                validator: (v) => _obrigatorio(v, 'Informe a tecnologia.'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _nivel,
                decoration: InputDecoration(labelText: 'Nível', errorText: _errosServidor['nivel']),
                items: const ['iniciante', 'intermediario', 'avancado']
                    .map((n) => DropdownMenuItem(value: n, child: Text(rotuloNivel(n))))
                    .toList(),
                onChanged: (v) => setState(() => _nivel = v ?? 'iniciante'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descricao,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Descrição (opcional)'),
              ),
              if (_mensagem != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(_mensagem!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _salvando ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _salvando ? null : _salvar,
          child: const Text('Criar trilha'),
        ),
      ],
    );
  }
}
