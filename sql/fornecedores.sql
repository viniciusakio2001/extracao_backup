-- Cadastro de fornecedores (entidade categoria 'F'), no mesmo formato de clientes.sql
-- Obs.: a maioria dos fornecedores é global (cadastrada numa empresa e usada por todas);
-- o filtro por empresa fica no main.py (cadastrado na empresa OU usado por ela).
SELECT
    ent.cod_empresa_serial,
    emp.razaosocial AS "unidade",
    ent.cod_entidade_serial AS "Código do Fornecedor",
    COALESCE(ent.codigoextra, 'NÃO INFORMADO') AS "Codigo Extra",
    ent.razaosocial AS "Razão Social",
    COALESCE(ent.nomefantasia, 'NÃO INFORMADO') AS "Nome Fantasia",
    (CASE
        WHEN ent.tipo = 'J' THEN 'Jurídica'
        WHEN ent.tipo = 'F' THEN 'Física'
        ELSE 'NÃO INFORMADO'
    END) AS "Pessoa",
    COALESCE(ent.cnpj, 'NÃO INFORMADO') AS "CNPJ/CPF",
    COALESCE(ent.inscricaoestadual, 'NÃO INFORMADO') AS "Inscrição Estadual",
    COALESCE(ent.inscricaomunicipal, 'NÃO INFORMADO') AS "Inscrição Municipal",
    (CASE WHEN ent.assistenciatecnica = 'S' THEN 'SIM' ELSE 'NÃO' END) AS "Assistência Técnica",
    (CASE WHEN ent.global = 'S' THEN 'SIM' ELSE 'NÃO' END) AS "Global",
    COALESCE(ent.telefone1, 'NÃO INFORMADO') AS "Telefone",
    COALESCE(ent.telefone2, 'NÃO INFORMADO') AS "Telefone 2",
    COALESCE(ent.fax, 'NÃO INFORMADO') AS "Fax",
    COALESCE(ent.celular, 'NÃO INFORMADO') AS "Celular",
    COALESCE(ent.email, 'NÃO INFORMADO') AS "E-mail",
    COALESCE(ent.site, 'NÃO INFORMADO') AS "Site",
    COALESCE(ent.contato, 'NÃO INFORMADO') AS "Contato",
    COALESCE(ent.contatoemail, 'NÃO INFORMADO') AS "E-mail do Contato",
    COALESCE(ent.contatotelefone, 'NÃO INFORMADO') AS "Telefone do Contato",
    COALESCE(ent.observacao, 'SEM OBSERVAÇÕES') AS "Observação",
    p.nome AS "País",
    COALESCE(e.cep, 'NÃO INFORMADO') AS "CEP",
    COALESCE(e.logradouro, 'NÃO INFORMADO') AS "Logradouro",
    COALESCE(e.numero, 'NÃO INFORMADO') AS "Número",
    COALESCE(e.complemento, 'NÃO INFORMADO') AS "Complemento",
    COALESCE(e.bairro, 'NÃO INFORMADO') AS "Bairro",
    COALESCE(es.nome, 'NÃO INFORMADO') AS "Estado",
    COALESCE(cid.nome, 'NÃO INFORMADO') AS "Cidade",
    (CASE
        WHEN ent.ativo = 'S' THEN 'ATIVO'
        ELSE 'INATIVO'
    END) AS "Situação"
FROM entidade ent
INNER JOIN empresa AS emp
    ON emp.cod_empresa_serial = ent.cod_empresa_serial
LEFT JOIN endereco e
    ON e.cod_endereco_serial = ent.cod_enderecores_serial
LEFT JOIN pais p
    ON p.cod_pais_serial = e.cod_pais_serial
LEFT JOIN estado es
    ON es.cod_estado_serial = e.cod_estado_serial
LEFT JOIN cidade cid
    ON cid.cod_cidade_serial = e.cod_cidade_serial
WHERE ent.categoria = 'F'
ORDER BY ent.razaosocial
