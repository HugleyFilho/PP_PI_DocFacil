from flask import Blueprint, jsonify, request
from sqlalchemy import or_

import regras
import validators
from extensions import db
from models import Documento, Trilha
from routes import erro_validacao

bp = Blueprint("documentos", __name__, url_prefix="/api/documentos")


def _aplicar_regras(limpos, ignorar_id=None):
    """Regras de negocio de documento. Retorna resposta de erro ou None."""
    if not regras.trilha_existe(limpos["trilha_id"]):
        return erro_validacao(
            "A trilha escolhida não existe.",
            {"trilha_id": "A trilha escolhida não existe."},
        )
    if regras.titulo_duplicado_na_trilha(limpos["trilha_id"], limpos["titulo"], ignorar_id):
        msg = "Já existe um documento com esse título nesta trilha."
        return erro_validacao(msg, {"titulo": msg}, status=409)
    return None


@bp.get("")
def listar():
    """Lista com busca (q), filtro por trilha (trilha_id) e favoritos."""
    consulta = Documento.query.join(Trilha)

    q = validators.limpar_texto(request.args.get("q"))
    if q:
        termo = f"%{q}%"
        consulta = consulta.filter(
            or_(
                Documento.titulo.like(termo),
                Documento.conteudo.like(termo),
                Trilha.tecnologia.like(termo),
            )
        )

    trilha_param = request.args.get("trilha_id")
    if validators.limpar_texto(trilha_param):
        trilha_id, erro = validators.converter_inteiro(trilha_param, "trilha_id")
        if erro:
            return erro_validacao(erro)
        consulta = consulta.filter(Documento.trilha_id == trilha_id)

    if request.args.get("favoritos") in ("1", "true"):
        consulta = consulta.filter(Documento.favorito.is_(True))

    documentos = consulta.order_by(Documento.criado_em.desc(), Documento.id.desc()).all()
    return jsonify([d.to_dict() for d in documentos])


@bp.get("/<int:doc_id>")
def obter(doc_id):
    documento = db.get_or_404(Documento, doc_id)
    return jsonify(documento.to_dict())


@bp.post("")
def criar():
    dados = request.get_json(silent=True) or {}
    limpos, erros = validators.validar_documento(dados)
    if erros:
        return erro_validacao("Corrija os campos destacados.", erros)

    resposta = _aplicar_regras(limpos)
    if resposta:
        return resposta

    documento = Documento(**limpos)
    db.session.add(documento)
    db.session.commit()
    return jsonify(documento.to_dict()), 201


@bp.put("/<int:doc_id>")
def editar(doc_id):
    documento = db.get_or_404(Documento, doc_id)
    dados = request.get_json(silent=True) or {}
    limpos, erros = validators.validar_documento(dados)
    if erros:
        return erro_validacao("Corrija os campos destacados.", erros)

    resposta = _aplicar_regras(limpos, ignorar_id=doc_id)
    if resposta:
        return resposta

    for campo, valor in limpos.items():
        setattr(documento, campo, valor)
    db.session.commit()
    return jsonify(documento.to_dict())


@bp.patch("/<int:doc_id>/favorito")
def alternar_favorito(doc_id):
    documento = db.get_or_404(Documento, doc_id)
    documento.favorito = not documento.favorito
    db.session.commit()
    return jsonify(documento.to_dict())


@bp.delete("/<int:doc_id>")
def excluir(doc_id):
    documento = db.get_or_404(Documento, doc_id)
    db.session.delete(documento)
    db.session.commit()
    return "", 204
