/// Modelos usados pelo app (espelham o JSON da API).

String rotuloNivel(String nivel) {
  switch (nivel) {
    case 'iniciante':
      return 'Iniciante';
    case 'intermediario':
      return 'Intermediário';
    case 'avancado':
      return 'Avançado';
    default:
      return nivel;
  }
}

class Trilha {
  final int id;
  final String nome;
  final String tecnologia;
  final String nivel;
  final String? descricao;
  final int totalDocumentos;

  Trilha({
    required this.id,
    required this.nome,
    required this.tecnologia,
    required this.nivel,
    this.descricao,
    this.totalDocumentos = 0,
  });

  factory Trilha.fromJson(Map<String, dynamic> json) => Trilha(
        id: json['id'] as int,
        nome: json['nome'] as String,
        tecnologia: json['tecnologia'] as String,
        nivel: json['nivel'] as String,
        descricao: json['descricao'] as String?,
        totalDocumentos: (json['total_documentos'] ?? 0) as int,
      );
}

class Documento {
  final int id;
  final String titulo;
  final String conteudo;
  final String? codigoExemplo;
  final String? urlOriginal;
  final String? videoUrl;
  final bool favorito;
  final Trilha trilha;

  Documento({
    required this.id,
    required this.titulo,
    required this.conteudo,
    this.codigoExemplo,
    this.urlOriginal,
    this.videoUrl,
    required this.favorito,
    required this.trilha,
  });

  factory Documento.fromJson(Map<String, dynamic> json) => Documento(
        id: json['id'] as int,
        titulo: json['titulo'] as String,
        conteudo: json['conteudo'] as String,
        codigoExemplo: json['codigo_exemplo'] as String?,
        urlOriginal: json['url_original'] as String?,
        videoUrl: json['video_url'] as String?,
        favorito: json['favorito'] as bool,
        trilha: Trilha.fromJson(json['trilha'] as Map<String, dynamic>),
      );
}

class ResumoTrilha {
  final String trilha;
  final String nivel;
  final int total;

  ResumoTrilha({required this.trilha, required this.nivel, required this.total});

  factory ResumoTrilha.fromJson(Map<String, dynamic> json) => ResumoTrilha(
        trilha: json['trilha'] as String,
        nivel: json['nivel'] as String,
        total: json['total'] as int,
      );
}

class Resumo {
  final int totalDocumentos;
  final int totalFavoritos;
  final List<ResumoTrilha> porTrilha;

  Resumo({
    required this.totalDocumentos,
    required this.totalFavoritos,
    required this.porTrilha,
  });

  factory Resumo.fromJson(Map<String, dynamic> json) => Resumo(
        totalDocumentos: json['total_documentos'] as int,
        totalFavoritos: json['total_favoritos'] as int,
        porTrilha: (json['por_trilha'] as List)
            .map((e) => ResumoTrilha.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
