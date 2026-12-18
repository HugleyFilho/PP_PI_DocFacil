import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/api_service.dart';

/// Formulário de cadastro e edição de documento.
/// A validação final é do backend; aqui há uma checagem rápida para melhorar a experiência.
class DocumentoFormScreen extends StatefulWidget {
  final Documento? documento;

  const DocumentoFormScreen({super.key, this.documento});

  @override
  State<DocumentoFormScreen> createState() => _DocumentoFormScreenState();
}

class _DocumentoFormScreenState extends State<DocumentoFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _titulo;
  late final TextEditingController _conteudo;
  late final TextEditingController _codigo;
  late final TextEditingController _urlOriginal;
  late final TextEditingController _videoUrl;

  List<Trilha> _trilhas = [];
  int? _trilhaId;
  Map<String, String> _errosServidor = {};
  String? _erroCarregamento;
  bool _salvando = false;

  bool get _edicao => widget.documento != null;

  @override
  void initState() {
    super.initState();
    final d = widget.documento;
    _titulo = TextEditingController(text: d?.titulo);
    _conteudo = TextEditingController(text: d?.conteudo);
    _codigo = TextEditingController(text: d?.codigoExemplo);
    _urlOriginal = TextEditingController(text: d?.urlOriginal);
    _videoUrl = TextEditingController(text: d?.videoUrl);
    _trilhaId = d?.trilha.id;
    _carregarTrilhas();
  }

  @override
  void dispose() {
    for (final c in [_titulo, _conteudo, _codigo, _urlOriginal, _videoUrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _carregarTrilhas() async {
    try {
      final trilhas = await ApiService.listarTrilhas();
      if (mounted) setState(() => _trilhas = trilhas);
    } on ApiException catch (e) {
      if (mounted) setState(() => _erroCarregamento = e.mensagem);
    }
  }

  void _limparErrosServidor() {
    if (_errosServidor.isNotEmpty) setState(() => _errosServidor = {});
  }

  String? _obrigatorio(String? valor, String mensagem) =>
      (valor == null || valor.trim().isEmpty) ? mensagem : null;

  Future<void> _salvar() async {
    setState(() => _errosServidor = {});
    if (!_form.currentState!.validate()) return;

    setState(() => _salvando = true);
    final dados = {
      'titulo': _titulo.text,
      'conteudo': _conteudo.text,
      'codigo_exemplo': _codigo.text,
      'url_original': _urlOriginal.text,
      'video_url': _videoUrl.text,
      'trilha_id': _trilhaId,
    };

    try {
      if (_edicao) {
        await ApiService.editarDocumento(widget.documento!.id, dados);
      } else {
        await ApiService.criarDocumento(dados);
      }
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errosServidor = e.campos;
        _salvando = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.mensagem)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_edicao ? 'Editar documento' : 'Novo documento')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (_erroCarregamento != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(_erroCarregamento!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            DropdownButtonFormField<int>(
              value: _trilhaId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Trilha',
                errorText: _errosServidor['trilha_id'],
              ),
              items: _trilhas
                  .map((t) => DropdownMenuItem<int>(
                        value: t.id,
                        child: Text('${t.nome} (${rotuloNivel(t.nivel)})',
                            overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: (v) {
                setState(() => _trilhaId = v);
                _limparErrosServidor();
              },
              validator: (v) => v == null ? 'Escolha uma trilha.' : null,
            ),
            const SizedBox(height: 16),
            _campo(_titulo, 'Título', 'titulo',
                validador: (v) => _obrigatorio(v, 'Informe o título.')),
            const SizedBox(height: 16),
            _campo(_conteudo, 'Conteúdo explicado', 'conteudo',
                linhas: 6,
                validador: (v) => _obrigatorio(v, 'Informe o conteúdo.')),
            const SizedBox(height: 16),
            _campo(_codigo, 'Exemplo de código (opcional)', 'codigo_exemplo',
                linhas: 4, monoespaco: true),
            const SizedBox(height: 16),
            _campo(_urlOriginal, 'URL da documentação original (opcional)', 'url_original',
                teclado: TextInputType.url),
            const SizedBox(height: 16),
            _campo(_videoUrl, 'URL da videoaula (opcional)', 'video_url',
                teclado: TextInputType.url),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _salvando ? null : _salvar,
              child: _salvando
                  ? const SizedBox(
                      height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(_edicao ? 'Salvar alterações' : 'Cadastrar documento'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _campo(
    TextEditingController controlador,
    String rotulo,
    String chave, {
    int linhas = 1,
    bool monoespaco = false,
    TextInputType? teclado,
    String? Function(String?)? validador,
  }) {
    return TextFormField(
      controller: controlador,
      minLines: linhas,
      maxLines: linhas == 1 ? 1 : linhas + 4,
      keyboardType: linhas > 1 ? TextInputType.multiline : teclado,
      style: monoespaco ? const TextStyle(fontFamily: 'monospace') : null,
      decoration: InputDecoration(
        labelText: rotulo,
        alignLabelWithHint: linhas > 1,
        errorText: _errosServidor[chave],
      ),
      onChanged: (_) => _limparErrosServidor(),
      validator: validador,
    );
  }
}
