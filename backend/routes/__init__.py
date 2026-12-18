from flask import jsonify


def erro_validacao(mensagem, campos=None, status=422):
    corpo = {"erro": mensagem}
    if campos:
        corpo["campos"] = campos
    return jsonify(corpo), status
