SELECT
	emp.cod_empresa_serial,
	emp.razaosocial AS "Empresa",
	e.cod_equipamento_nominal AS "TAG",
	eqp_descricao(e.cod_equipamento_serial) AS "Equipamento/Setor",
	e.nserie AS "Nº de Série",
	e.tombamento AS "Patrimônio",
	prd.descricao AS "Centro de Custo",
	prm.cod_procedimento_nominal || '-' || prm.descricao AS "Procedimento de Manutenção",
	pm.descricao as "Plano de Manutenção",
	pm.periodicidade ||' '||
	(CASE 
		WHEN pm.periodicidadetempounidade = 'M' THEN 'Mê(es)'
		WHEN pm.periodicidadetempounidade = 'D' THEN 'Dia(s)'
		WHEN pm.periodicidadetempounidade = 'S' THEN 'Semana(s)'
		WHEN pm.periodicidadetempounidade = 'A' THEN 'Ano(s)'
	END) as "Periodicidade",
	pme.dataproximapreventiva as "Próxima Preventiva",
	f.nome as "Responsável",
	count(pm.descricao) OVER (ORDER BY pm.descricao) AS "Nº de Equipamentos/Setores",
	OF.descricao AS "Oficina",
	ent.razaosocial AS "Assistência Técnica",
	ca.numero || '-' || ca.descricao AS Contrato,
	tm.descricao || '-' || 
	(CASE
		WHEN externo = 'S' THEN 'EXTERNA'
		ELSE 'INTERNA'
	END) AS "Tipo de Manutenção",
	pm.ativo
FROM planopreventiva pm
INNER JOIN empresa emp
	ON emp.cod_empresa_serial = pm.cod_empresa_serial
LEFT JOIN procedimento prm
	ON prm.cod_procedimento_serial = pm.cod_procedimento_serial
LEFT JOIN funcionario f
	ON f.cod_funcionario_serial = pm.cod_funcionario_serial
LEFT JOIN planopreventivaequip pme 
	ON pme.cod_planopreventiva_serial = pm.cod_planopreventiva_serial
LEFT JOIN equipamento e
	ON e.cod_equipamento_serial = pme.cod_equipamento_serial
LEFT JOIN equipamentocusto ec
	ON e.cod_equipamento_serial = ec.cod_equipamentocusto_serial
LEFT JOIN planorecdesp prd
	ON prd.cod_planorecdesp_serial = ec.cod_planorecdesp_serial
INNER JOIN Oficina OF
	ON OF.cod_oficina_serial = pm.cod_oficina_serial
LEFT JOIN entidade ent
	ON ent.cod_entidade_serial = pm.cod_assistenciatecnica_serial
LEFT JOIN contratoassistencia ca
	ON ca.cod_contratoassistencia_serial = pm.cod_contratoassistencia_serial
LEFT JOIN tipomanutencao tm
	ON tm.cod_tipomanutencao_serial = pm.cod_tipomanutencao_serial
AND pm.cod_oficina_serial is not NULL
GROUP BY 
emp.cod_empresa_serial,
emp.razaosocial,
pm.descricao,
pm.periodicidade,
pm.periodicidadetempounidade,
f.nome,
OF.descricao,
ent.razaosocial,
ca.numero,
ca.descricao,
tm.descricao,
pm.externo,
e.cod_equipamento_nominal,
e.cod_equipamento_serial,
e.nserie,
e.tombamento,
prd.descricao,
prm.cod_procedimento_nominal,
prm.descricao,
pm.ativo,
pme.dataproximapreventiva
ORDER BY
pm.descricao, emp.razaosocial
