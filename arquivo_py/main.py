from datetime import date, datetime
from pathlib import Path
from time import perf_counter

from sqlalchemy.engine import Engine

from backup_modelo_cliente import (
    PASTA_SQL,
    connect_postgres,
    monta_filtros,
    retorna_cod_empresa,
    retorna_periodo,
    sql_to_sheet,
)

# os CSVs são gravados em saida/<banco>_<empresas>[_<periodo>]_<data_hora>/
# (pasta ignorada pelo git: dados do cliente)
PASTA_SAIDA = Path(__file__).resolve().parent.parent / "saida"

# ---------------------------------------------------------------------------------------------
# FILTRO DE PERÍODO (somente pela ABERTURA DA OS)
# Vale só para as consultas em que cada linha é uma OS ou vem de uma OS (precisam da coluna
# "Código da OS" = os.cod_os_serial). {periodo} é trocado pela condição em os.dataabertura.
# Cadastros, estoque etc. não têm filtro de período: saem completos.
# ---------------------------------------------------------------------------------------------
POR_ABERTURA_OS = 'q."Código da OS" IN (SELECT os.cod_os_serial FROM os WHERE {periodo})'

# orçamentos e anexos: o período vale só para os ligados a uma OS ("Código da OS" preenchido);
# orçamento sem OS e anexo de cadastro (equipamento, colaborador, produto...) saem todos
POR_ABERTURA_OS_SE_LIGADO = '(q."Código da OS" IS NULL OR ' + POR_ABERTURA_OS + ")"

# ---------------------------------------------------------------------------------------------
# FILTROS DE EMPRESA
# Expressão SQL aplicada sobre o resultado de cada consulta (apelido "q").
# {empresas} é trocado pelos códigos escolhidos (ex.: 1, 3). None = exporta sem filtro.
# ---------------------------------------------------------------------------------------------
POR_EMPRESA = "q.cod_empresa_serial IN ({empresas})"

# usuários vinculados à empresa (usuario.sql agrupa as empresas numa coluna só)
USUARIOS_DA_EMPRESA = """q.cod_usuario_serial IN (
    SELECT ue.cod_usuario_serial FROM usuarioempresa ue WHERE ue.cod_empresa_serial IN ({empresas}))"""

# Cadastros COMPARTILHADOS entre empresas (cadastrados numa empresa e usados pelas outras):
# entra o que foi cadastrado na empresa OU usado por ela.
PROCEDIMENTOS_DA_EMPRESA = """q.cod_procedimento_serial IN (
    SELECT p.cod_procedimento_serial FROM procedimento p WHERE p.cod_empresa_serial IN ({empresas})
    UNION
    SELECT op.cod_procedimento_serial FROM osprocedimento op
      JOIN os ON os.cod_os_serial = op.cod_os_serial WHERE os.cod_empresa_serial IN ({empresas})
    UNION
    SELECT pm.cod_procedimento_serial FROM planopreventiva pm WHERE pm.cod_empresa_serial IN ({empresas}))"""

COLABORADORES_DA_EMPRESA = """(q.cod_empresa_serial IN ({empresas}) OR q."Código do Colaborador" IN (
    SELECT fo.cod_funcionario_serial FROM funcionariooficina fo
      JOIN oficina o ON o.cod_oficina_serial = fo.cod_oficina_serial WHERE o.cod_empresa_serial IN ({empresas})))"""

OCORRENCIAS_DA_EMPRESA = """q."Código da Ocorrência" IN (
    SELECT o.cod_ocorrencia_serial FROM ocorrencia o WHERE o.cod_empresa_serial IN ({empresas})
    UNION
    SELECT oos.cod_ocorrencia_serial FROM osocorrenciaservico oos
      JOIN os ON os.cod_os_serial = oos.cod_os_serial WHERE os.cod_empresa_serial IN ({empresas}))"""

SERVICOS_DA_EMPRESA = """q.cod_produtoservico_serial IN (
    SELECT ps.cod_produtoservico_serial FROM produtoservico ps WHERE ps.cod_empresa_serial IN ({empresas})
    UNION
    SELECT om.cod_servico_serial FROM osmaodeobra om
      JOIN os ON os.cod_os_serial = om.cod_os_serial WHERE os.cod_empresa_serial IN ({empresas})
    UNION
    SELECT oos.cod_servico_serial FROM osocorrenciaservico oos
      JOIN os ON os.cod_os_serial = oos.cod_os_serial WHERE os.cod_empresa_serial IN ({empresas}))"""

FORNECEDORES_DA_EMPRESA = """q."Código do Fornecedor" IN (
    SELECT ent.cod_entidade_serial FROM entidade ent WHERE ent.cod_empresa_serial IN ({empresas})
    UNION
    SELECT eq.cod_fornecedor_serial FROM equipamento eq WHERE eq.cod_empresa_serial IN ({empresas})
    UNION
    SELECT ca.cod_entidade_serial FROM contratoassistencia ca WHERE ca.cod_empresa_serial IN ({empresas})
    UNION
    SELECT ose.cod_assistenciatecnica_serial FROM osservicoexterno ose
      JOIN os ON os.cod_os_serial = ose.cod_os_serial WHERE os.cod_empresa_serial IN ({empresas})
    UNION
    SELECT fp.cod_fornecedor_serial FROM fornecedorproduto fp
      JOIN produtoservico ps ON ps.cod_produtoservico_serial = fp.cod_produtoservico_serial
     WHERE ps.cod_empresa_serial IN ({empresas}))"""

# ---------------------------------------------------------------------------------------------
# CONSULTAS EXPORTADAS: (arquivo .sql, nome do .csv, filtro de empresa, filtro de período)
# ---------------------------------------------------------------------------------------------
CONSULTAS = [
    ("clientes.sql",               "01_cadastro_clientes",                  POR_EMPRESA,              None),
    ("setorcliente.sql",           "02_setores_clientes",                   POR_EMPRESA,              None),
    ("setorinterno.sql",           "03_setores_internos",                   POR_EMPRESA,              None),
    ("equipamentocliente.sql",     "04_equipamentos_clientes",              POR_EMPRESA,              None),
    ("equipamentointerno.sql",     "05_equipamentos_internos",              POR_EMPRESA,              None),
    ("orcamento.sql",              "06_orcamentos",                         POR_EMPRESA,              POR_ABERTURA_OS_SE_LIGADO),
    ("os.sql",                     "07_listagem_analitica_os",              POR_EMPRESA,              POR_ABERTURA_OS),
    ("planomanutencao.sql",        "08_planos_manutencao",                  POR_EMPRESA,              None),
    ("usuario.sql",                "09_cadastro_usuarios",                  USUARIOS_DA_EMPRESA,      None),
    ("estoqueproduto.sql",         "10_estoque_produtos",                   POR_EMPRESA,              None),  # empresa do almoxarifado
    ("procedimento.sql",           "11_procedimentos_cadastrados",          PROCEDIMENTOS_DA_EMPRESA, None),
    ("checklist_executados.sql",   "12_procedimentos_executados_checklist", POR_EMPRESA,              POR_ABERTURA_OS),
    ("medicao_executados.sql",     "13_procedimentos_executados_medicao",   POR_EMPRESA,              POR_ABERTURA_OS),
    ("colaboradores.sql",          "14_cadastro_colaboradores",             COLABORADORES_DA_EMPRESA, None),
    ("contratos_fornecedores.sql", "15_contratos_fornecedores",             POR_EMPRESA,              None),
    ("contratos_clientes.sql",     "16_contratos_clientes",                 POR_EMPRESA,              None),
    ("ocorrencias.sql",            "17_cadastro_ocorrencias",               OCORRENCIAS_DA_EMPRESA,   None),
    ("servicos.sql",               "18_cadastro_servicos",                  SERVICOS_DA_EMPRESA,      None),
    ("pendencias.sql",             "19_cadastro_pendencias",                None,                     None),  # tabela global
    ("fornecedores.sql",           "20_cadastro_fornecedores",              FORNECEDORES_DA_EMPRESA,  None),
    ("arquivos.sql",               "21_arquivos",                           POR_EMPRESA,              POR_ABERTURA_OS_SE_LIGADO),
]


def _mensagem_erro(erro: Exception) -> str:
    """Pega a causa raiz do erro (a mensagem do PostgreSQL), sem o SQL inteiro que o pandas repete."""
    causa = erro
    while causa.__cause__ is not None:
        causa = causa.__cause__
    return str(causa).strip().splitlines()[0]


def _nome_pasta(banco: str, empresas: list[int], data_inicial: date | None, data_final: date | None) -> str:
    """Monta o nome da pasta de saída, ex.: hospital_empresas_1_3_abertura_20240101_a_20241231_20261221_101500"""
    partes = [banco, "todas" if not empresas else "empresas_" + "_".join(str(codigo) for codigo in empresas)]
    if data_inicial and data_final:
        partes.append(f"abertura_{data_inicial:%Y%m%d}_a_{data_final:%Y%m%d}")
    elif data_inicial:
        partes.append(f"abertura_desde_{data_inicial:%Y%m%d}")
    elif data_final:
        partes.append(f"abertura_ate_{data_final:%Y%m%d}")
    partes.append(f"{datetime.now():%Y%m%d_%H%M%S}")
    return "_".join(partes)


def executar_backup(
    engine: Engine,
    empresas: list[int],
    data_inicial: date | None = None,
    data_final: date | None = None,
    pasta_saida: Path = PASTA_SAIDA,
) -> Path:
    """
    objetivo:
        - exportar cada consulta de CONSULTAS para um CSV
        - filtro de empresa: empresas (lista vazia = todas)
        - filtro de período: data_inicial/data_final da ABERTURA DA OS (None = sem limite),
          aplicado só nas consultas com filtro de período em CONSULTAS
        - se uma consulta falhar, registra o erro e continua com as próximas

    returns:
        - retorna a pasta onde os CSVs foram gravados
    """
    pasta = pasta_saida / _nome_pasta(engine.url.database, empresas, data_inicial, data_final)
    print(f"\nGravando em: {pasta}\n")

    erros = []
    inicio_total = perf_counter()
    for arquivo_sql, nome_csv, filtro_empresa, filtro_periodo in CONSULTAS:
        destino = pasta / f"{nome_csv}.csv"
        filtros = monta_filtros(filtro_empresa, empresas, filtro_periodo, data_inicial, data_final)
        inicio = perf_counter()
        try:
            linhas = sql_to_sheet(engine, PASTA_SQL / arquivo_sql, destino, filtros)
        except Exception as erro:  # noqa: BLE001 - uma consulta com erro não pode parar o backup inteiro
            destino.unlink(missing_ok=True)  # não deixa CSV pela metade
            mensagem = _mensagem_erro(erro)
            erros.append((arquivo_sql, mensagem))
            print(f"  ERRO  {nome_csv:<42} {mensagem}")
            continue
        print(f"  OK    {nome_csv:<42} {linhas:>9} linhas  ({perf_counter() - inicio:.1f}s)")

    print(f"\nConcluído em {perf_counter() - inicio_total:.1f}s: "
          f"{len(CONSULTAS) - len(erros)} de {len(CONSULTAS)} consultas exportadas.")
    if erros:
        print("Consultas com erro:")
        for arquivo_sql, mensagem in erros:
            print(f"  - {arquivo_sql}: {mensagem}")
    return pasta


def main() -> None:
    print("=== Backup modelo para enviar ao cliente ===")
    engine = connect_postgres()
    try:
        empresas = retorna_cod_empresa(engine)
        data_inicial, data_final = retorna_periodo()
        executar_backup(engine, empresas, data_inicial, data_final)
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
