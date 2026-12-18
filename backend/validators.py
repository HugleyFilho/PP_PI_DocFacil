"""Funcoes de validacao: recebem dados e retornam (valor/dados, erros).

Ficam separadas das rotas para poderem ser testadas e reutilizadas.
"""
from urllib.parse import urlparse

from models import NIVEIS


def limpar_texto(valor):
    """Remove espacos das pontas. Valores nao-texto viram string vazia."""
    if valor is None:
        return ""
    return str(valor).strip()


def validar_obrigatorio(valor, rotulo, max_len=None, min_len=1):
    """Campo obrigatorio: rejeita vazio e texto so com espacos."""
    texto = limpar_texto(valor)
    if not texto:
        return None, f"O campo '{rotulo}' é obrigatório."
    if len(texto) < min_len:
        return None, f"O campo '{rotulo}' precisa de pelo menos {min_len} caracteres."
    if max_len and len(texto) > max_len:
        return None, f"O campo '{rotulo}' aceita no máximo {max_len} caracteres."
    return texto, None


def converter_inteiro(valor, rotulo):
    """Converte para inteiro positivo; formato invalido gera mensagem."""
    if isinstance(valor, bool):
        return None, f"O campo '{rotulo}' deve ser um número inteiro."
    try:
        numero = int(str(valor).strip())
    except (TypeError, ValueError):
        return None, f"O campo '{rotulo}' deve ser um número inteiro."
    if numero <= 0:
        return None, f"O campo '{rotulo}' deve ser maior que zero."
    return numero, None


def validar_url_opcional(valor, rotulo, max_len=300):
    """URL e opcional, mas, se informada, precisa ser http(s) valida."""
    texto = limpar_texto(valor)
    if not texto:
        return None, None
    if len(texto) > max_len:
        return None, f"O campo '{rotulo}' aceita no máximo {max_len} caracteres."
    partes = urlparse(texto)
    if partes.scheme not in ("http", "https") or not partes.netloc:
        return None, f"O campo '{rotulo}' deve ser uma URL válida (http:// ou https://)."
    return texto, None


def validar_trilha(dados):
    """Valida o cadastro de trilha. Retorna (dados_limpos, erros)."""
    erros, limpos = {}, {}

    for campo, rotulo, tam in (("nome", "Nome", 80), ("tecnologia", "Tecnologia", 60)):
        valor, erro = validar_obrigatorio(dados.get(campo), rotulo, max_len=tam)
        if erro:
            erros[campo] = erro
        else:
            limpos[campo] = valor

    nivel = limpar_texto(dados.get("nivel")).lower()
    if nivel not in NIVEIS:
        erros["nivel"] = "O nível deve ser: iniciante, intermediario ou avancado."
    else:
        limpos["nivel"] = nivel

    descricao = limpar_texto(dados.get("descricao"))
    limpos["descricao"] = descricao or None
    return limpos, erros


def validar_documento(dados):
    """Valida o cadastro/edicao de documento. Retorna (dados_limpos, erros)."""
    erros, limpos = {}, {}

    campos = (
        ("titulo", "Título", {"max_len": 150}),
        ("conteudo", "Conteúdo", {"min_len": 20}),
    )
    for campo, rotulo, opcoes in campos:
        valor, erro = validar_obrigatorio(dados.get(campo), rotulo, **opcoes)
        if erro:
            erros[campo] = erro
        else:
            limpos[campo] = valor

    trilha_id, erro = converter_inteiro(dados.get("trilha_id"), "Trilha")
    if erro:
        erros["trilha_id"] = erro
    else:
        limpos["trilha_id"] = trilha_id

    for campo, rotulo in (("url_original", "URL original"), ("video_url", "URL da videoaula")):
        valor, erro = validar_url_opcional(dados.get(campo), rotulo)
        if erro:
            erros[campo] = erro
        else:
            limpos[campo] = valor

    codigo = dados.get("codigo_exemplo")
    limpos["codigo_exemplo"] = codigo.strip("\n") if isinstance(codigo, str) and codigo.strip() else None
    return limpos, erros
