"""Regras de negocio que dependem do banco de dados."""
from sqlalchemy import func

from extensions import db
from models import Documento, Trilha


def trilha_existe(trilha_id):
    return db.session.get(Trilha, trilha_id) is not None


def nome_de_trilha_em_uso(nome):
    """RN1: nome de trilha unico (sem diferenciar maiusculas/minusculas)."""
    return (
        db.session.query(Trilha.id)
        .filter(func.lower(Trilha.nome) == nome.lower())
        .first()
        is not None
    )


def titulo_duplicado_na_trilha(trilha_id, titulo, ignorar_id=None):
    """RN2: nao pode haver dois documentos com o mesmo titulo na mesma trilha."""
    consulta = db.session.query(Documento.id).filter(
        Documento.trilha_id == trilha_id,
        func.lower(Documento.titulo) == titulo.lower(),
    )
    if ignorar_id is not None:
        consulta = consulta.filter(Documento.id != ignorar_id)
    return consulta.first() is not None
