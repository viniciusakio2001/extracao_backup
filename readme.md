<h1 align="center">extracao_backup</h1>
<p align="center"><strong>Extração de backup em CSV a partir de PostgreSQL</strong><br>Python · pandas · SQLAlchemy · psycopg</p>

Ferramenta em Python para extrair um backup em CSV dos dados de um cliente a partir de um banco PostgreSQL: executa um conjunto de consultas SQL padronizadas (cadastros, ordens de serviço, equipamentos, contratos, estoque, entre outras) e grava um arquivo CSV por consulta, já formatado para abertura no Excel brasileiro.
A extração pode ser filtrada por empresa e por período de abertura da OS, e a conexão com o banco é feita em modo somente leitura — a ferramenta nunca altera os dados de origem.

<strong><h2>⚙️ Como funciona</strong></h2>
O programa pede os dados de conexão (host, porta, banco, usuário e senha) no terminal. A senha é digitada com getpass() e nenhuma credencial fica salva no código ou em arquivo.
Lista as empresas cadastradas no banco e permite escolher quais filtrar (ou todas).
Permite informar um período de abertura de OS (data inicial e/ou final, ou nenhum filtro).
Executa as 21 consultas da pasta sql/, aplicando os filtros por fora de cada consulta (SELECT * FROM (<sql>) AS q WHERE ...), sem precisar alterar os arquivos .sql.
Grava os CSVs em uma pasta nova dentro de saida/, nomeada com banco, empresas, período e data/hora da extração — por exemplo: saida/hospital_empresas_1_3_abertura_20240101_a_20241231_20261221_101500/.
Mostra no terminal o resultado de cada consulta (linhas exportadas e tempo). Se uma consulta falhar, o erro é registrado, o CSV parcial é apagado e o backup continua com as próximas.
<strong><h2>🔎 Filtros</strong></h2>
Empresa: aplicado sobre o resultado de cada consulta. Cadastros compartilhados entre empresas (procedimentos, colaboradores, ocorrências, serviços, fornecedores e usuários) têm regras próprias que incluem também os registros usados pela empresa, não só os cadastrados nela.
Período: vale pela data de abertura da OS e só nas consultas ligadas a ordens de serviço (listagem de OS, checklists, medições, orçamentos e arquivos). Cadastros e estoque saem completos, sem filtro de período.
<strong><h2>📄 Formato dos CSVs</strong></h2>
Separador ;, decimal com vírgula e datas em dd/mm/aaaa — padrão do Excel brasileiro.
Codificação UTF-8 com BOM, para os acentos abrirem corretamente.
Leitura do banco em lotes de 50.000 linhas com cursor no servidor, para consultas grandes não estourarem a memória.

<strong><h2>🗂️ Consultas exportadas</strong></h2>
CSV gerado
Conteúdo
01_cadastro_clientes.csv
Cadastro de clientes
02_setores_clientes.csv
Setores dos clientes
03_setores_internos.csv
Setores internos
04_equipamentos_clientes.csv
Equipamentos dos clientes
05_equipamentos_internos.csv
Equipamentos internos
06_orcamentos.csv
Orçamentos
07_listagem_analitica_os.csv
Listagem analítica de ordens de serviço
08_planos_manutencao.csv
Planos de manutenção
09_cadastro_usuarios.csv
Cadastro de usuários
10_estoque_produtos.csv
Estoque de produtos
11_procedimentos_cadastrados.csv
Procedimentos cadastrados
12_procedimentos_executados_checklist.csv
Procedimentos executados (checklist)
13_procedimentos_executados_medicao.csv
Procedimentos executados (medição)
14_cadastro_colaboradores.csv
Cadastro de colaboradores
15_contratos_fornecedores.csv
Contratos com fornecedores
16_contratos_clientes.csv
Contratos com clientes
17_cadastro_ocorrencias.csv
Cadastro de ocorrências
18_cadastro_servicos.csv
Cadastro de serviços
19_cadastro_pendencias.csv
Cadastro de pendências
20_cadastro_fornecedores.csv
Cadastro de fornecedores
21_arquivos.csv
Arquivos/anexos

<strong><h2>📁 Estrutura do projeto</strong></h2>
extracao_backup/
├── arquivo_py/
│   ├── main.py                    # orquestra a extração: consultas, filtros e pasta de saída
│   └── backup_modelo_cliente.py   # conexão somente leitura, prompts, filtros e escrita dos CSVs
├── sql/                           # as 21 consultas SQL exportadas
├── saida/                         # CSVs gerados (ignorada pelo git: dados do cliente)
└── .gitignore

<strong><h2>✅ Pré-requisitos</strong></h2>
Python 3.10+
Acesso de leitura a um banco PostgreSQL com o schema esperado pelas consultas da pasta sql/
Bibliotecas: pandas, SQLAlchemy e psycopg
pip install pandas sqlalchemy psycopg

<strong><h2>▶️ Como executar</strong></h2>
python arquivo_py/main.py
O programa pergunta, nesta ordem:
IP/host do servidor, porta (padrão 5432), nome do banco, usuário e senha
Quantas empresas filtrar (0 = todas) e os códigos delas
Período de abertura da OS — data inicial e final em dd/mm/aaaa (Enter vazio = sem limite)
Ao final, os CSVs estarão na pasta criada dentro de saida/, e o terminal mostra quantas das 21 consultas foram exportadas e se alguma apresentou erro.

<strong><h2>🔒 Segurança</strong></h2>
Nenhuma credencial é salva: host, banco e usuário são digitados na execução e a senha usa getpass().
A sessão do PostgreSQL é aberta com default_transaction_read_only=on: mesmo com um usuário com permissão de escrita, a ferramenta não altera o banco.
A pasta saida/, com os dados extraídos do cliente, está no .gitignore e nunca deve ser versionada.

<strong><h2>🧰 Stack</strong></h2>
Python · pandas · SQLAlchemy · psycopg · PostgreSQL · SQL