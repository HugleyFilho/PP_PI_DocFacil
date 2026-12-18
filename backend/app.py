"""Ponto de entrada da API do DocFacil."""
from flask import Flask, jsonify
from flask_cors import CORS
from sqlalchemy.exc import IntegrityError

from config import Config
from extensions import db


def create_app(config_obj=None):
    app = Flask(__name__)
    app.config.from_object(config_obj or Config)
    CORS(app)
    db.init_app(app)

    from routes import documentos, resumo, trilhas

    app.register_blueprint(trilhas.bp)
    app.register_blueprint(documentos.bp)
    app.register_blueprint(resumo.bp)

    @app.get("/api/saude")
    def saude():
        return jsonify({"status": "ok"})

    @app.errorhandler(404)
    def nao_encontrado(_):
        return jsonify({"erro": "Registro não encontrado."}), 404

    @app.errorhandler(IntegrityError)
    def violacao_integridade(_):
        db.session.rollback()
        return jsonify({"erro": "Operação bloqueada pela integridade do banco de dados."}), 409

    return app


if __name__ == "__main__":
    create_app().run(host="0.0.0.0", port=5000, debug=True)
