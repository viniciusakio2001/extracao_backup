SELECT
	ov.cod_os_serial AS "Código da OS", -- usado no filtro de período (vazio = orçamento sem OS)
	os.cod_os_nominal AS "os_origem",
	ov.cod_empresa_serial,
	emp.razaosocial,
	ov.cod_cliente_serial,
	ent.razaosocial as "cliente",
	ov.dataemissao || ' ' || ov.horaemissao AS dataemissao,
	CASE
		WHEN ov.situacao = 'A'
			THEN 'APROVADO'
		WHEN ov.situacao = '?'
			THEN 'AGUARDANDO APROVAÇÃO'
		WHEN ov.situacao = 'N'
			THEN 'NÃO APROVADO'
		WHEN ov.situacao = 'P'
			THEN 'EM DIGITAÇÃO'
		ELSE 'NÃO DEFINIDO'
	end as situacao,
	CASE 
		WHEN ov.liberarenvio = 'S' THEN 'SIM'
		ELSE 'NÃO'
	END AS "liberadoparaenvio?",
	tp.descricao as tabelapreco,
	row_number() OVER (PARTITION BY ov.cod_orcvnd_serial ORDER BY cod_orcvnditem_serial ASC) as seq,
	oi.cod_produtoservico_serial || ' - ' || ps.descricao AS produtoservico,
	un.cod_unidade_nominal,
	oi.garantia || ' ' ||
	(CASE
		WHEN oi.garantiatempounidade = 'M'
			THEN 'Meses'
		WHEN oi.garantiatempounidade = 'D'
			THEN 'Dias'
		WHEN oi.garantiatempounidade = 'A'
			THEN 'Anos'
	END) AS garantia,
	round(oi.quantidade,2) as qtd,
	round(oi.valorunit,2) as valor_unit,
	round(oi.desconto,2) as desconto,
	round(oi.totalliquido,2) as valor_total,
	COALESCE(ov.prazoentrega, 0) || ' Dias ' as prazoentrega,
	COALESCE(ov.propostavalidade, 0) || ' Dias ' as validadeproposta,
	COALESCE(ov.garantiaprometida, 0) || ' Dias ' as validadegarantia,
	fp.descricao as formapagamento,
	COALESCE(ov.prazopagamento::TEXT, 'NÃO INFORMADO'::TEXT) || ' - ' || 
	CASE
		WHEN ov.prazopagamentotipo = 'M'
			THEN 'Meses'
		WHEN ov.prazopagamentotipo = 'D'
			THEN 'Dias'
		WHEN ov.prazopagamentotipo = 'A'
			THEN 'Anos'
	END as prazopagamento,
	f.nome as emitido_por,
	COALESCE(round(ov.comissaoaliquota,2),0.00) as comissaoaliquota,
	COALESCE(round(ov.comissao,2),0.00) AS comissao,
	COALESCE(ov.ematencaoa, 'NÃO INFORMADO') AS ematencaoa,
	COALESCE(ov.fretetipo, 'NÃO INFORMADO') AS tipofrete,
	COALESCE(ov.responsavelaprovacao, 'NÃO INFORMADO') AS responsavel
FROM orcvnd ov
INNER JOIN empresa emp
	ON emp.cod_empresa_serial = ov.cod_empresa_serial
INNER JOIN entidade AS ent
	ON ent.cod_entidade_serial = ov.cod_cliente_serial
LEFT JOIN os
	ON os.cod_os_serial = ov.cod_os_serial
INNER JOIN tabelapreco tp
	ON tp.cod_tabelapreco_serial = ov.cod_tabelapreco_serial
LEFT JOIN orcvnditem oi
	ON oi.cod_orcvnd_serial = ov.cod_orcvnd_serial
LEFT JOIN produtoservico ps
	ON ps.cod_produtoservico_serial = oi.cod_produtoservico_serial
LEFT JOIN unidade un
	ON un.cod_unidade_serial = ps.cod_unidadeentrada_serial
LEFT JOIN formapgtoorcvnd fp
	ON fp.cod_formapgtoorcvnd_serial = ov.cod_formapgtoorcvnd_serial
LEFT JOIN funcionario f	
	ON f.cod_funcionario_serial = ov.cod_vendedor_serial
