import datetime as dt
from decimal import Decimal
from getpass import getpass
from pathlib import Path

import pandas as pd
from sqlalchemy import URL, create_engine, text
from sqlalchemy.engine import Engine

# pasta "sql" ao lado da pasta "arquivo_py"
PASTA_SQL = Path(__file__).resolve().parent.parent / "sql"

# quantidade de linhas lidas do banco por vez (evita carregar tabelas grandes inteiras na memória)
LINHAS_POR_LOTE = 50_000


def connect_postgres() -> Engine:
    """
    objetivo:
        - função para se conectar ao banco postgres
        - a sessão é aberta em modo SOMENTE LEITURA: o backup nunca altera o banco

    returns:
        - retorna o engine do SQLAlchemy já testado (SELECT 1)
    """
    host = input("Qual o ip do Servidor: ").strip()
    port = input("Digite a porta do servidor [5432]: ").strip() or "5432"
    banco = input("Digite o Banco: ").strip().lower()
    user = input("Digite o usuário do banco: ").strip().lower()
    password = getpass("Digite a senha do banco: ")
    url = URL.create(
        drivername="postgresql+psycopg",
        username=user,
        password=password,
        host=host,
        port=int(port),
        database=banco,
    )
    engine = create_engine(
        url,
        connect_args={
            "options": "-c default_transaction_read_only=on",
            "application_name": "backup_modelo_cliente",
        },
    )
    with engine.connect() as conn:  # falha aqui se ip/porta/usuário/senha estiverem errados
        conn.execute(text("SELECT 1"))
    return engine


def _ler_inteiro(mensagem: str) -> int:
    """Pede um número inteiro até o usuário digitar um valor válido."""
    while True:
        valor = input(mensagem).strip()
        if valor.isdigit():
            return int(valor)
        print("  Valor inválido, digite somente números.")


def retorna_cod_empresa(engine: Engine) -> list[int]:
    """
    objetivo:
        - função para retornar os códigos da empresa
        - mostra as empresas do banco e só aceita códigos que existem

    returns:
        - retorna os códigos das empresas em uma lista de inteiros
        - lista vazia = sem filtro (todas as empresas)
    """
    with engine.connect() as conn:
        empresas_banco = conn.execute(
            text("SELECT cod_empresa_serial, razaosocial FROM empresa ORDER BY cod_empresa_serial")
        ).all()

    print("\nEmpresas cadastradas no banco:")
    for codigo, razaosocial in empresas_banco:
        print(f"  {int(codigo):>5} - {razaosocial}")
    codigos_validos = {int(codigo) for codigo, _ in empresas_banco}

    qtd_empresa = _ler_inteiro("\nPrecisa filtrar quantas empresas (0 = todas): ")
    empresas = []
    for empresa in range(1, qtd_empresa + 1):
        while True:
            codigo = _ler_inteiro(f"Digite o codigo da empresa({empresa}): ")
            if codigo not in codigos_validos:
                print("  Código não encontrado na tabela empresa.")
            elif codigo in empresas:
                print("  Código já informado.")
            else:
                empresas.append(codigo)
                break

    print(f"Empresas filtradas: {empresas if empresas else 'TODAS'}")
    return empresas


def _ler_data(mensagem: str) -> dt.date | None:
    """Pede uma data dd/mm/aaaa até ser válida. Enter vazio = sem data."""
    while True:
        valor = input(mensagem).strip()
        if not valor:
            return None
        try:
            return dt.datetime.strptime(valor, "%d/%m/%Y").date()
        except ValueError:
            print("  Data inválida, use o formato dd/mm/aaaa.")


def retorna_periodo() -> tuple[dt.date | None, dt.date | None]:
    """
    objetivo:
        - função para retornar o período de ABERTURA DA OS
        - Enter vazio nas duas datas = sem filtro de período
        - pode informar só a inicial (a partir de) ou só a final (até)

    returns:
        - retorna (data_inicial, data_final); None = sem limite daquele lado
    """
    print("\nFiltro de período pela ABERTURA DA OS (Enter = sem filtro)")
    data_inicial = _ler_data("Data inicial (dd/mm/aaaa): ")
    data_final = _ler_data("Data final   (dd/mm/aaaa): ")
    while data_inicial and data_final and data_final < data_inicial:
        print("  A data final não pode ser menor que a inicial.")
        data_final = _ler_data("Data final   (dd/mm/aaaa): ")

    if data_inicial or data_final:
        inicio = f"{data_inicial:%d/%m/%Y}" if data_inicial else "início"
        fim = f"{data_final:%d/%m/%Y}" if data_final else "hoje"
        print(f"Período filtrado: OS abertas de {inicio} até {fim}")
    else:
        print("Período filtrado: TODOS")
    return data_inicial, data_final


def monta_filtros(
    filtro_empresa: str | None,
    empresas: list[int],
    filtro_periodo: str | None,
    data_inicial: dt.date | None,
    data_final: dt.date | None,
) -> list[str]:
    """
    objetivo:
        - trocar os marcadores dos filtros pelos valores escolhidos
        - {empresas} vira a lista de códigos (ex.: 1, 3)
        - {periodo} vira a condição na abertura da OS
          (ex.: os.dataabertura >= DATE '2024-01-01' AND os.dataabertura <= DATE '2024-12-31')
        - filtro sem valor escolhido (lista vazia / sem datas) não entra

    returns:
        - retorna a lista de filtros prontos para a função consulta
    """
    filtros = []
    if filtro_empresa and empresas:
        lista_empresas = ", ".join(str(int(codigo)) for codigo in empresas)
        filtros.append(filtro_empresa.replace("{empresas}", lista_empresas))
    if filtro_periodo and (data_inicial or data_final):
        condicoes = []
        if data_inicial:
            condicoes.append(f"os.dataabertura >= DATE '{data_inicial:%Y-%m-%d}'")
        if data_final:
            condicoes.append(f"os.dataabertura <= DATE '{data_final:%Y-%m-%d}'")
        filtros.append(filtro_periodo.replace("{periodo}", " AND ".join(condicoes)))
    return filtros


def consulta(caminho_sql: Path, filtros: list[str]) -> str:
    """
    objetivo:
        - ler o arquivo .sql e aplicar os filtros (empresa e/ou período)
        - os filtros são aplicados por fora (SELECT * FROM (<sql>) AS q WHERE <filtros>),
          então os arquivos .sql não precisam ser alterados

    returns:
        - retorna o comando SQL final
    """
    sql = caminho_sql.read_text(encoding="utf-8-sig").strip().rstrip(";").strip()
    if not filtros:
        return sql
    condicoes = "\n  AND ".join(f"({filtro})" for filtro in filtros)
    # a quebra de linha antes do ")" protege contra comentário "--" na última linha do .sql
    return f"SELECT *\nFROM (\n{sql}\n) AS q\nWHERE {condicoes}"


def _valor_br(valor):
    """Formata números e datas no padrão brasileiro para o Excel ler corretamente."""
    if isinstance(valor, Decimal):
        return format(valor, "f").replace(".", ",")
    if isinstance(valor, dt.datetime):
        return valor.strftime("%d/%m/%Y %H:%M:%S")
    if isinstance(valor, dt.date):
        return valor.strftime("%d/%m/%Y")
    return valor


def _formatar_planilha(df: pd.DataFrame) -> pd.DataFrame:
    # percorre por posição porque algumas consultas têm nomes de coluna repetidos
    for posicao in range(df.shape[1]):
        coluna = df.iloc[:, posicao]
        if coluna.dtype == object:
            df.isetitem(posicao, coluna.map(_valor_br))
    return df


def sql_to_sheet(
    engine: Engine,
    caminho_sql: Path,
    destino_csv: Path,
    filtros: list[str] | None = None,
) -> int:
    """
    objetivo:
        - executar a consulta do arquivo .sql (com os filtros de monta_filtros) e salvar em CSV
        - CSV no padrão do Excel brasileiro: separador ";", decimal ",", UTF-8 com BOM
        - lê o banco em lotes de LINHAS_POR_LOTE linhas (consultas grandes não estouram a memória)

    returns:
        - retorna a quantidade de linhas exportadas
    """
    comando = consulta(caminho_sql, filtros or [])
    destino_csv.parent.mkdir(parents=True, exist_ok=True)

    total_linhas = 0
    with engine.connect().execution_options(
        stream_results=True,             # cursor no servidor: o banco envia as linhas aos poucos
        max_row_buffer=LINHAS_POR_LOTE,
        no_parameters=True,              # envia o SQL como está (sem isso, "%" no .sql vira erro de parâmetro)
    ) as conn:
        lotes = pd.read_sql(comando, conn, chunksize=LINHAS_POR_LOTE, coerce_float=False)
        for numero_lote, lote in enumerate(lotes):
            primeiro_lote = numero_lote == 0
            _formatar_planilha(lote).to_csv(
                destino_csv,
                sep=";",
                decimal=",",
                index=False,
                header=primeiro_lote,
                mode="w" if primeiro_lote else "a",
                encoding="utf-8-sig" if primeiro_lote else "utf-8",  # BOM só no início do arquivo
                date_format="%d/%m/%Y %H:%M:%S",
            )
            total_linhas += len(lote)
    return total_linhas
