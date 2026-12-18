import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// Bloco de código em fonte monoespaçada, com botão de cópia rápida.
class CodeBlock extends StatelessWidget {
  final String codigo;

  const CodeBlock({super.key, required this.codigo});

  Future<void> _copiar(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: codigo));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Código copiado.')));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: corCodigo,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _copiar(context),
              icon: const Icon(Icons.copy, size: 16, color: Colors.white70),
              label: const Text('Copiar código', style: TextStyle(color: Colors.white70)),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SelectableText(
              codigo,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 14,
                height: 1.5,
                color: Color(0xFFE6EEF0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
