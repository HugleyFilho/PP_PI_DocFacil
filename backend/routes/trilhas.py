from flask import Blueprint, jsonify, request
from sqlalchemy import func

import regras
import validators
from extensions import db
from models import Documento, Trilha
from routes import erro_validacao

bp = Blueprint("trilhas", __name__, url_prefix="/api/trilhas")


@bp.get("")
def listar():
    linhas = (
        db.session.query(Trilha, func.count(Documento.id))
        .outerjoin(Documento, Documento.trilha_id == Trilha.id)
        .group_by(Trilha.id)
        .order_by(Trilha.tecnologia, Trilha.nome)
        .all()
    )
    return jsonify([t.to_dict(total_documentos=total) for t, total in linhas])


@bp.post("")
def criar():
    dados = request.get_json(silent=True) or {}
    limpos, erros = validators.validar_trilha(dados)
    if erros:
        return erro_validacao("Corrija os campos destacados.", erros)

    if regras.nome_de_trilha_em_uso(limpos["nome"]):
        return erro_validacao(
            "Já existe uma trilha com esse nome.",
            {"nome": "Já existe uma trilha com esse nome."},
            status=409,
        )

    trilha = Trilha(**limpos)
    db.session.add(trilha)
    db.session.commit()
    return jsonify(trilha.to_dict(total_documentos=0)), 201
