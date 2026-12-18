"""Testes automatizados da API (rodam em SQLite em memoria)."""
import pytest

from app import create_app
from config import TestConfig
from extensions import db
from models import Trilha


@pytest.fixture()
def client():
    app = create_app(TestConfig)
    with app.app_context():
        db.create_all()
        db.session.add(Trilha(nome="Git do zero", tecnologia="Git", nivel="iniciante"))
        db.session.add(Trilha(nome="Flask", tecnologia="Python", nivel="intermediario"))
        db.session.commit()
        yield app.test_client()
        db.session.remove()
        db.drop_all()


def doc(**extra):
    base = {
        "titulo": "O que é um commit",
        "conteudo": "Um commit é uma fotografia do projeto em um momento.",
        "trilha_id": 1,
    }
    base.update(extra)
    return base


def test_01_cadastro_valido_retorna_trilha_relacionada(client):
    r = client.post("/api/documentos", json=doc())
    assert r.status_code == 201
    assert r.get_json()["trilha"]["nome"] == "Git do zero"


def test_02_campo_somente_espacos_e_rejeitado(client):
    r = client.post("/api/documentos", json=doc(titulo="     "))
    assert r.status_code == 422
    assert "titulo" in r.get_json()["campos"]
    assert client.get("/api/documentos").get_json() == []


def test_03_formato_invalido_de_trilha_e_url(client):
    r = client.post("/api/documentos", json=doc(trilha_id="abc", url_original="site"))
    assert r.status_code == 422
    campos = r.get_json()["campos"]
    assert "trilha_id" in campos and "url_original" in campos


def test_04_regra_titulo_duplicado_na_mesma_trilha(client):
    assert client.post("/api/documentos", json=doc()).status_code == 201
    r = client.post("/api/documentos", json=doc(titulo="o que é um COMMIT"))
    assert r.status_code == 409
    # mesmo titulo em outra trilha e permitido
    assert client.post("/api/documentos", json=doc(trilha_id=2)).status_code == 201


def test_05_trilha_inexistente(client):
    r = client.post("/api/documentos", json=doc(trilha_id=99))
    assert r.status_code == 422


def test_06_editar_e_excluir(client):
    criado = client.post("/api/documentos", json=doc()).get_json()
    r = client.put(f"/api/documentos/{criado['id']}", json=doc(titulo="Novo título"))
    assert r.status_code == 200 and r.get_json()["titulo"] == "Novo título"
    assert client.delete(f"/api/documentos/{criado['id']}").status_code == 204
    assert client.get(f"/api/documentos/{criado['id']}").status_code == 404


def test_07_busca_e_filtro_com_e_sem_resultado(client):
    client.post("/api/documentos", json=doc())
    client.post("/api/documentos", json=doc(titulo="Rotas", trilha_id=2,
                conteudo="Uma rota liga um endereço a uma função Python."))
    assert len(client.get("/api/documentos?q=commit").get_json()) == 1
    assert len(client.get("/api/documentos?trilha_id=2").get_json()) == 1
    assert client.get("/api/documentos?q=inexistente").get_json() == []


def test_08_resumo_por_trilha(client):
    client.post("/api/documentos", json=doc())
    dados = client.get("/api/resumo").get_json()
    assert dados["total_documentos"] == 1
    totais = {i["trilha"]: i["total"] for i in dados["por_trilha"]}
    assert totais == {"Git do zero": 1, "Flask": 0}


def test_09_cadastro_de_trilha_e_nome_repetido(client):
    novo = {"nome": "Rust", "tecnologia": "Rust", "nivel": "avancado"}
    assert client.post("/api/trilhas", json=novo).status_code == 201
    assert client.post("/api/trilhas", json=novo).status_code == 409
    assert client.post("/api/trilhas", json={**novo, "nivel": "mestre"}).status_code == 422


def test_10_favoritar(client):
    criado = client.post("/api/documentos", json=doc()).get_json()
    r = client.patch(f"/api/documentos/{criado['id']}/favorito")
    assert r.get_json()["favorito"] is True
    assert len(client.get("/api/documentos?favoritos=1").get_json()) == 1
