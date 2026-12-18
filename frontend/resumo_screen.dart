import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/api_service.dart';

/// Resumo dos dados: quantidade de documentos por trilha.
class ResumoScreen extends StatefulWidget {
  const ResumoScreen({super.key});

  @override
  State<ResumoScreen> createState() => _ResumoScreenState();
}

class _ResumoScreenState extends State<ResumoScreen> {
  Resumo? _resumo;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final r = await ApiService.obterResumo();
      if (mounted) {
        setState(() {
          _resumo = r;
          _erro = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _resumo;
    return Scaffold(
      appBar: AppBar(title: const Text('Resumo', style: TextStyle(fontWeight: FontWeight.w700))),
      body: _erro != null
          ? Center(child: Text(_erro!))
          : r == null
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _carregar,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text('${r.totalDocumentos} documentos cadastrados',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text('${r.totalFavoritos} marcados como favoritos'),
                      const SizedBox(height: 24),
                      Text('Documentos por trilha',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      ..._barras(r),
                    ],
                  ),
                ),
    );
  }

  List<Widget> _barras(Resumo r) {
    final maior = r.porTrilha.fold<int>(1, (m, i) => i.total > m ? i.total : m);
    return r.porTrilha
        .map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text('${item.trilha} (${rotuloNivel(item.nivel)})',
                            overflow: TextOverflow.ellipsis),
                      ),
                      Text('${item.total}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: item.total / maior,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                    backgroundColor: const Color(0xFFE3E9E7),
                  ),
                ],
              ),
            ))
        .toList();
  }
}
