"""Cria o banco (se nao existir), as tabelas e popula com dados ficticios.

Uso:
    python seed.py           # cria e popula apenas se estiver vazio
    python seed.py --reset   # apaga tudo e recria os dados de demonstracao
"""
import sys

from sqlalchemy import create_engine, text
from sqlalchemy.engine import make_url

from app import create_app
from extensions import db
from models import Documento, Trilha


def garantir_banco(url_texto):
    """Cria o schema no MySQL caso ainda nao exista."""
    url = make_url(url_texto)
    if not url.drivername.startswith("mysql"):
        return
    base = url.database
    engine = create_engine(url.set(database=None))
    with engine.connect() as conexao:
        conexao.execute(
            text(
                f"CREATE DATABASE IF NOT EXISTS `{base}` "
                "CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
            )
        )
    engine.dispose()


TRILHAS = [
    ("Git do zero", "Git", "iniciante", "Controle de versão passo a passo."),
    ("HTML e CSS essenciais", "Web", "iniciante", "Estrutura e estilo das páginas."),
    ("Flask na prática", "Python", "intermediario", "APIs e aplicações web com Flask."),
    ("Banco de dados relacional", "SQL", "avancado", "Modelagem, consultas e integridade."),
]

DOCUMENTOS = [
    (
        "Git do zero", "O que é um commit",
        "Um commit é uma fotografia do seu projeto em um momento. Cada commit guarda "
        "o que mudou, quem mudou e uma mensagem explicando o motivo.",
        'git add .\ngit commit -m "Adiciona tela de login"',
        "https://git-scm.com/docs/git-commit",
        "https://www.youtube.com/watch?v=exemplo-commit",
    ),
    (
        "Git do zero", "Criando e trocando de branch",
        "Branches são linhas paralelas de trabalho. Você pode testar ideias sem "
        "afetar a linha principal e depois juntar tudo com um merge.",
        "git branch minha-ideia\ngit switch minha-ideia",
        "https://git-scm.com/docs/git-branch",
        None,
    ),
    (
        "HTML e CSS essenciais", "Estrutura básica de uma página HTML",
        "Toda página HTML tem um doctype, uma tag html, um head com metadados e um "
        "body com o conteúdo visível ao usuário.",
        "<!DOCTYPE html>\n<html lang=\"pt-BR\">\n  <head><title>Olá</title></head>\n  <body><h1>Olá, mundo</h1></body>\n</html>",
        "https://developer.mozilla.org/docs/Learn/HTML",
        None,
    ),
    (
        "Flask na prática", "Criando sua primeira rota",
        "Uma rota liga um endereço da web a uma função Python. O decorador "
        "@app.route diz qual endereço dispara qual função.",
        "@app.route('/ola')\ndef ola():\n    return 'Olá, Flask!'",
        "https://flask.palletsprojects.com/quickstart/",
        "https://www.youtube.com/watch?v=exemplo-flask",
    ),
    (
        "Flask na prática", "Recebendo dados de um formulário",
        "Dados enviados por POST chegam em request.form ou request.get_json(). "
        "Sempre valide antes de gravar no banco.",
        "dados = request.get_json()\nnome = dados.get('nome', '').strip()",
        None,
        None,
    ),
    (
        "Banco de dados relacional", "Chave estrangeira e integridade",
        "A chave estrangeira garante que um registro só aponte para outro que "
        "realmente existe, evitando dados órfãos.",
        "FOREIGN KEY (trilha_id) REFERENCES trilhas(id)\n  ON DELETE RESTRICT",
        "https://dev.mysql.com/doc/refman/8.0/en/create-table-foreign-keys.html",
        None,
    ),
    (
        "Banco de dados relacional", "Agrupando resultados com GROUP BY",
        "GROUP BY junta linhas com o mesmo valor para que funções como COUNT "
        "possam resumir os dados, por exemplo, quantos documentos há por trilha.",
        "SELECT t.nome, COUNT(d.id)\nFROM trilhas t\nLEFT JOIN documentos d ON d.trilha_id = t.id\nGROUP BY t.nome;",
        None,
        None,
    ),
]


def popular():
    trilhas = {}
    for nome, tec, nivel, desc in TRILHAS:
        trilha = Trilha(nome=nome, tecnologia=tec, nivel=nivel, descricao=desc)
        db.session.add(trilha)
        trilhas[nome] = trilha
    db.session.flush()

    for nome_trilha, titulo, conteudo, codigo, url, video in DOCUMENTOS:
        db.session.add(
            Documento(
                titulo=titulo, conteudo=conteudo, codigo_exemplo=codigo,
                url_original=url, video_url=video, trilha=trilhas[nome_trilha],
            )
        )
    db.session.commit()


def main():
    app = create_app()
    garantir_banco(app.config["SQLALCHEMY_DATABASE_URI"])
    with app.app_context():
        if "--reset" in sys.argv:
            db.drop_all()
        db.create_all()
        if Trilha.query.count() == 0:
            popular()
            print("Banco criado e populado com dados de demonstração.")
        else:
            print("Banco já possui dados. Use --reset para recriar.")


if __name__ == "__main__":
    main()
