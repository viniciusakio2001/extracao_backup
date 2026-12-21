SELECT
	ent.cod_empresa_serial,
	emp.razaosocial as "unidade",
	ent.cod_entidade_serial as "Código do Cliente",
	COALESCE(ent.codigoextra, 'NÃO INFORMADO') AS "Codigo Extra",
	ent.razaosocial as "Razão Social",
	COALESCE(ent.nomefantasia,'NÃO INFORMADO') as "Nome Fantasia",
	ent.classificacao as "Classificação",
	COALESCE(cc.descricao, 'NÃO INFORMADO') AS "Categoria",
	COALESCE(co.descricao, 'NÃO INFORMADO') AS "Origem",
	ac.descricao as "Área Comercial",
	COALESCE(ent.site,'NÃO INFORMADO') AS "Site",
	(CASE
		WHEN tipo='J' THEN 'Jurídica'
		WHEN tipo = 'F' THEN 'Física'
		ELSE 'NÃO INFORMADO'
	END) AS "Pessoa",
	COALESCE(ent.cnpj,'NÃO INFORMADO') as "CNPJ/CPF",
	COALESCE(ent.inscricaoestadual, 'NÃO INFORMADO') AS "Inscrição Estadual",
	COALESCE(ent.inscricaomunicipal, 'NÃO INFORMADO') AS "Inscrição Municipal",
	COALESCE(ent.telefone1, 'NÃO INFORMADO') as "TELEFONE",
	COALESCE(ent.fax, 'NÃO INFORMADO') AS "Fax",
	COALESCE(ent.celular, 'NÃO INFORMADO') AS "Celular",
	COALESCE(ent.email, 'NÃO INFORMADO') AS "E-mail",
	COALESCE(ent.observacao, 'SEM OBSERVAÇÕES') AS "E-mail",
	p.nome AS "País",
	COALESCE(e.cep, 'NÃO INFORMADO') AS "CEP",
	COALESCE(e.logradouro, 'NÃO INFORMADO') AS "Logradouro",
	COALESCE(e.numero,'NÃO INFORMADO') AS "Número",
	COALESCE(e.complemento, 'NÃO INFORMADO') AS "Complemento",
	COALESCE(e.bairro, 'NÃO INFORMADO') AS "Bairro",
	COALESCE(es.nome, 'NÃO INFORMADO') AS "Estado",
	COALESCE(cid.nome,'NÃO INFORMADO') AS "Cidade",
	(CASE
		WHEN ent.ativo = 'S' THEN 'ATIVO'
		ELSE 'INATIVO'
	END) AS "Situação"
FROM entidade ent
INNER JOIN empresa AS emp
	ON emp.cod_empresa_serial = ent.cod_empresa_serial
LEFT JOIN areacomercial ac
	ON ac.cod_areacomercial_serial = ent.cod_areacomercial_serial 
LEFT JOIN clientecategoria cc
	ON cc.cod_clientecategoria_serial = ent.cod_clientecategoria_serial
LEFT JOIN clienteorigem co
	ON CO.cod_clienteorigem_serial = ent.cod_clienteorigem_serial
LEFT JOIN endereco e
	ON e.cod_endereco_serial = ent.cod_enderecores_serial 
LEFT JOIN pais p
	ON p.cod_pais_serial = e.cod_pais_serial 
LEFT JOIN estado es
	ON es.cod_estado_serial = e.cod_estado_serial 
LEFT JOIN cidade cid
	ON cid.cod_cidade_serial = e.cod_cidade_serial
WHERE ent.categoria = 'C'