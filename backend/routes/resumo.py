from flask import Blueprint, jsonify
from sqlalchemy import func

from extensions import db
from models import Documento, Trilha

bp = Blueprint("resumo", __name__, url_prefix="/api/resumo")


@bp.get("")
def resumo():
    """Quantidade de documentos por trilha (inclui trilhas vazias)."""
    linhas = (
        db.session.query(Trilha.id, Trilha.nome, Trilha.nivel, func.count(Documento.id))
        .outerjoin(Documento, Documento.trilha_id == Trilha.id)
        .group_by(Trilha.id, Trilha.nome, Trilha.nivel)
        .order_by(func.count(Documento.id).desc(), Trilha.nome)
        .all()
    )
    por_trilha = [
        {"trilha_id": i, "trilha": nome, "nivel": nivel, "total": total}
        for i, nome, nivel, total in linhas
    ]
    return jsonify(
        {
            "total_documentos": sum(item["total"] for item in por_trilha),
            "total_favoritos": Documento.query.filter_by(favorito=True).count(),
            "por_trilha": por_trilha,
        }
    )
