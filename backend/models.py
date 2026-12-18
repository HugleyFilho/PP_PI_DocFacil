"""Modelos (tabelas) do DocFacil.

Relacionamento 1:N -> uma Trilha possui varios Documentos.
"""
from datetime import datetime, timezone

from extensions import db

NIVEIS = ("iniciante", "intermediario", "avancado")


class Trilha(db.Model):
    """Entidade auxiliar: agrupa documentos por tecnologia e nivel."""

    __tablename__ = "trilhas"

    id = db.Column(db.Integer, primary_key=True)
    nome = db.Column(db.String(80), nullable=False, unique=True)
    tecnologia = db.Column(db.String(60), nullable=False)
    nivel = db.Column(db.String(15), nullable=False)
    descricao = db.Column(db.Text, nullable=True)

    documentos = db.relationship("Documento", back_populates="trilha")

    def to_dict(self, total_documentos=None):
        dados = {
            "id": self.id,
            "nome": self.nome,
            "tecnologia": self.tecnologia,
            "nivel": self.nivel,
            "descricao": self.descricao,
        }
        if total_documentos is not None:
            dados["total_documentos"] = total_documentos
        return dados


class Documento(db.Model):
    """Entidade principal: documentacao tecnica traduzida e adaptada."""

    __tablename__ = "documentos"
    __table_args__ = (
        # Regra de negocio: nao repetir titulo dentro da mesma trilha.
        db.UniqueConstraint("trilha_id", "titulo", name="uq_documento_trilha_titulo"),
    )

    id = db.Column(db.Integer, primary_key=True)
    titulo = db.Column(db.String(150), nullable=False)
    conteudo = db.Column(db.Text, nullable=False)
    codigo_exemplo = db.Column(db.Text, nullable=True)
    url_original = db.Column(db.String(300), nullable=True)
    video_url = db.Column(db.String(300), nullable=True)
    favorito = db.Column(db.Boolean, nullable=False, default=False)
    criado_em = db.Column(db.DateTime, nullable=False, default=lambda: datetime.now(timezone.utc).replace(tzinfo=None))

    trilha_id = db.Column(
        db.Integer,
        db.ForeignKey("trilhas.id", ondelete="RESTRICT"),
        nullable=False,
    )
    trilha = db.relationship("Trilha", back_populates="documentos")

    def to_dict(self):
        return {
            "id": self.id,
            "titulo": self.titulo,
            "conteudo": self.conteudo,
            "codigo_exemplo": self.codigo_exemplo,
            "url_original": self.url_original,
            "video_url": self.video_url,
            "favorito": self.favorito,
            "criado_em": self.criado_em.isoformat(),
            "trilha_id": self.trilha_id,
            # Dados relacionados (nao apenas o id)
            "trilha": self.trilha.to_dict(),
        }
