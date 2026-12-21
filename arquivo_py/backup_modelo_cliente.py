import pandas as pd
import psycopg2 as psy
import datetime as dt

host = input("Qual o ip do Servidor: ")
banco = input("Digite o Banco: ").lower()
user = input("Digite o usuário do banco: ").lower()
password = input("Digite sua Senha: ")
qtd_empresa = input("precisa filtrar quantas empresas: ")
caminho_sql = "./Backup Modelo para enviar ao cliente//arquivo_sql//"

def retorna_cod_empresa(qtd_empresa) -> tuple:
    empresas = []
    for empresa in range(1, qtd_empresa + 1, 1):
        vars = input(f"Digite o codigo da {empresa}: ")
        empresas.append(vars)
    return empresas


with open(f"{caminho_sql}clientes.sql", mode="r", encoding="utf-8") as sql01:
    clientes = sql01.read()


with open(f"{caminho_sql}setorcliente.sql", mode="r", encoding="utf-8") as sql02:
    setorcliente = sql02.read()

with open(f"{caminho_sql}setorinterno.sql", mode="r", encoding="utf-8") as sql03:
    setorinterno = sql03.read()

with open(f"{caminho_sql}equipamentocliente.sql",mode="r", encoding="utf-8") as sql04:
    equipamentocliente = sql04.read()

