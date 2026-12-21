SELECT
	p.cod_procedimento_serial ,
	p.descricao || ' - ' 	|| p.versao AS procedimento,
	p.titulorelatorio,
	p.ultimaversao,
	p.publicado,
	p.datapublicacao || ' ' || p.horapublicacao as datapublicacao,
	CASE
		WHEN p.ativo = 'S'
			THEN 'ATIVO'
		WHEN p.ativo = 'N'
			THEN 'INATIVO'
		ELSE '??'
	END AS status,
	pb.numero || ' - ' || pb.descricao as bloco,
	CASE 
		WHEN pb.tipo = 'Q'
			THEN 'LISTA DE VERIFICAÇÃO'
		WHEN pb.tipo = 'C'
			THEN 'BLOCO DE MEDIÇÃO LIVRE'
		WHEN pb.tipo = 'M'
			THEN 'MEDIÇÃO DE PONTO'
		ELSE 'nãosei'
	END AS tipo_procedimento,
	pi.descricao as checklistitem,
	pe.descricao as planoequipamento,
	pi.instrucoes,
	un.cod_unidade_nominal as sigla,
	un.descricao as unidade,
	pi.ponto,
	CASE
		WHEN pi.parametrocondicao1 = '1'
			THEN 'MAIOR IGUAL A: ' || pi.parametro1
		WHEN pi.parametrocondicao1 = '2'
			THEN 'MENOR IGUAL A: ' || pi.parametro1
		WHEN pi.parametrocondicao1 = '0'
			THEN 'NÃO DEFINIDO: ' || pi.parametro1
		ELSE 'NÃO CONFIGURADO'
	END AS condicao1,
	CASE
		WHEN parametrometodo1 = 'U'
			THEN 'UNIDADE'
		WHEN parametrometodo1 = 'P'
			THEN '% do VVC'
		WHEN parametrometodo1 = 'V'
			THEN 'Ponto do VVC'
	END AS metodo1,
	CASE
		WHEN pi.parametrocondicao2 = '1'
			THEN 'MAIOR IGUAL A: ' || pi.parametro2
		WHEN pi.parametrocondicao2 = '2'
			THEN 'MENOR IGUAL A: ' || pi.parametro2
		WHEN pi.parametrocondicao2 = '0'
			THEN 'NÃO DEFINIDO: ' || pi.parametro2
		ELSE 'NÃO CONFIGURADO'
	END AS condicao2,
	CASE
		WHEN parametrometodo2 = 'U'
			THEN 'UNIDADE'
		WHEN parametrometodo2 = 'P'
			THEN '% do VVC'
		WHEN parametrometodo2 = 'V'
			THEN 'Ponto do VVC'
	END AS metodo2
FROM procedimento p
INNER JOIN procedimentobloco pb
	ON pb.cod_procedimento_serial = p.cod_procedimento_serial
INNER JOIN procedimentoitem pi
	ON pi.cod_procedimentobloco_serial = pb.cod_procedimentobloco_serial
LEFT JOIN planoequipamento pe
	ON pe.cod_planoequipamento_serial = pb.cod_planoequipamento_serial
LEFT JOIN unidade un
	ON un.cod_unidade_serial = pi.cod_unidade_serial
	
