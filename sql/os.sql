SELECT
  os.cod_os_serial as "Código da OS",
  gemp.descricao AS "Grupo Empresa",
  emp.cod_empresa_serial,
  emp.razaosocial AS "Empresa",
  os.cod_os_nominal AS "OS",
  ospai.cod_os_nominal as "SubOS da OS",
  of.descricao AS "Oficina",
  resp.matricula AS "Matrícula Responsável",
  resp.nome AS "Responsável",
  CASE
    WHEN (os.externo = 'S') THEN 'EXT'
    ELSE 'INT'
  END AS "Tipo",
  prio.descricao AS "Prioridade",
  tm.descricao AS "Tipo de Manutenção",
  fossituacao(os.situacao) AS "Situação da OS",
  cos.descricao AS "Complexidade da OS",
  pm.descricao AS "Plano de Manutenção",
  CASE
    WHEN e.setor_int = 1 THEN ''
    ELSE e.cod_equipamento_nominal
  END AS "TAG",
  e.cod_equipamento_extra AS "Código Extra:",
  e.tombamento AS "Patrimônio",
  e.nserie AS "Nº de Série",
  pe.descricao AS "Equipamento",
  m.descricao AS "Modelo",
  f.razaosocial AS "Fabricante",
  CASE
    WHEN s.cod_cliente_serial IS NULL THEN s.setordescricao
    ELSE cli.razaosocial || ' / ' || s.setordescricao
  END AS "Setor",
  os_centroscusto(os.cod_os_serial) AS "Centros de Custo",
  (SELECT
    (CASE WHEN u.cod_usuario_serial = 999
   		 THEN 'GERADA PELO SISTEMA'
		  WHEN u.cod_usuario_serial is null
		  THEN 'GERADA PELO SISTEMA'
   ELSE u.nome END) 
   from
    logauditoria loga 
    left join usuario u on u.cod_usuario_serial = loga.cod_usuariolog_serial
    WHERE
        os.cod_os_serial::text = loga.chave_tabela::text 
    AND loga.action = 'I' and loga.table_name = 'os' ) AS "Aberta por",
  fdata(os.dataabertura) || ' ' || os.horaabertura AS "Abertura",
  fdata(os.dataparada) || COALESCE(' ' || os.horaparada, '') AS "Parada",
  fdata(os.datafuncionamento) || COALESCE(' ' || os.horafuncionamento, '') AS "Funcionamento",
  fdata(os.datafechamento) || ' ' || os.horafechamento AS "Fechamento",
  --fdata(os.datafechamentoreal) || ' ' || os.horafechamentoreal AS "Fechamento Real",
  os_ocorrencia(os.cod_os_serial) AS "Ocorrência",
  os_causa(os.cod_os_serial) AS "Causa",
  (
	SELECT
		string_agg(
		'Técnico: ' || func.nome || 
		' Data/Hora: ' || TO_CHAR(osm.data, 'DD/MM/YYYY') || ' ' || osm.hora ||
		' Observação: ' || osm.descricao,
		''
		 ORDER BY osm.data, osm.hora, func.nome, osm.cod_osmaodeobra_serial
		 ) as resumo_mao_deobra
	FROM
		osmaodeobra as osm
		LEFT JOIN funcionario as func ON func.cod_funcionario_serial = osm.cod_tecnico_serial
	WHERE
		osm.cod_os_serial = os.cod_os_serial
  ) AS "Observações Mão de Obra",
  os_pendencia(os.cod_os_serial) AS "Pendência",
  os_servico(os.cod_os_serial) AS "Serviço",
  (
	SELECT
		osm.descricao
	FROM
		osmaodeobra AS osm
	WHERE
		osm.ocorrenciaresolvida = 'S'
		AND osm.cod_os_serial = os.cod_os_serial
	ORDER BY
		osm.cod_osmaodeobra_serial
	LIMIT 1
  ) AS "Observação Resolução Ocorrência",
  (
    SELECT
      func.matricula
    FROM
      osmaodeobra AS osm
      LEFT JOIN funcionario AS func ON func.cod_funcionario_serial = osm.cod_tecnico_serial
    WHERE
      osm.ocorrenciaresolvida = 'S'
      AND osm.cod_os_serial = os.cod_os_serial
    ORDER BY
      OSM.cod_osmaodeobra_serial,
      FUNC.NOME
    LIMIT
      1
  ) AS "Matrícula Resolvedor",
  (
    SELECT
      func.nome
    FROM
      osmaodeobra AS osm
      LEFT JOIN funcionario AS func ON func.cod_funcionario_serial = osm.cod_tecnico_serial
    WHERE
      osm.ocorrenciaresolvida = 'S'
      AND osm.cod_os_serial = os.cod_os_serial
    ORDER BY
      OSM.cod_osmaodeobra_serial,
      FUNC.NOME
    LIMIT
      1
  ) AS "Técnico Resolvedor",
  os_assistenciatecnica(os.cod_os_serial) AS "Assistência",
  FVALOR(custoos(os.cod_os_serial)) AS "Custo",
  (
    SELECT
      FMINUTOS_DHM(SUM(tempodeslocamento:: int4))
    FROM
      osmaodeobra
    WHERE
      cod_os_serial = os.cod_os_serial
  ) AS "Deslocamento",
  os.observacao AS "Observação da OS",
  mtc.descricao AS "Motivo Cancelamento da OS",
  os.observacaocancelamento AS "Observação Motivo Cancelamento",
  finterval_dhm(
    (os.datalimiteatend || ' ' || os.horalimiteatend):: TIMESTAMP - (os.datachamado || ' ' || os.horachamado):: TIMESTAMP
  ) AS "SLA do Atendimento",
  (
    CASE
      WHEN os.dataatend IS NULL THEN ''
      WHEN(os.dataatend || ' ' || os.horaatend):: TIMESTAMP > (os.datalimiteatend || ' ' || os.horalimiteatend):: TIMESTAMP THEN 'Fora do prazo para atendimento (SLA)'
      WHEN(os.dataatend || ' ' || os.horaatend):: TIMESTAMP <= (os.datalimiteatend || ' ' || os.horalimiteatend):: TIMESTAMP THEN 'Dentro do prazo para atendimento (SLA)'
      ELSE ''
    END
  ) AS "Status",
  fdata(os.datalimiteatend) || ' ' || os.horalimiteatend AS "Data Limite do Atendimento",
  fdata(os.dataatend) || ' ' || os.horaatend AS "Data do Atendimento",
  fdata(os.datalimitesol) || ' ' || os.horalimitesol AS "Data Limite de Solução",
  fdata(os.datasolucao) || ' ' || os.horasolucao AS "Data de Solução",
  os.numerochamado AS "Nº Requisição",
  --req.dataabertura as "Data da Requisição",
  --req.horaabertura as "Hora da Requisição",
  os.reclamante AS "Requisitante",
  os.reclamacao "Observação da Requisição",
  areq.descricao AS "Avaliação",
  req.comentarioavaliacao AS "Observação da Avaliação",
  (
    SELECT
      string_agg(mro.descricao, '; ')
    FROM
      motivorequisicaoos mro
      LEFT JOIN avaliacaorequisicaoitem avri ON avri.cod_motivorequisicaoos_serial = mro.cod_motivorequisicaoos_serial
    WHERE
      avri.cod_requisicaoos_serial = req.cod_requisicaoos_serial
  ) AS "Motivo da Avaliação",
  (
    CASE
      WHEN os.segurofechamento IS TRUE THEN 'SIM'
      WHEN os.segurofechamento IS FALSE THEN 'NÃO'
      ELSE 'NÃO INFORMADO'
    END
  ) AS "Seguro",
  /*(
    CASE
      WHEN (
        SELECT
          equipamentoliberadoparauso
        FROM
          osmaodeobra
        WHERE
          osmaodeobra.cod_os_serial = os.cod_os_serial
        ORDER BY
          datatermino:: varchar || horatermino DESC
        LIMIT
          1
      ) IS TRUE THEN 'SIM'
      WHEN (
        SELECT
          equipamentoliberadoparauso
        FROM
          osmaodeobra
        WHERE
          osmaodeobra.cod_os_serial = os.cod_os_serial
        ORDER BY
          datatermino:: varchar || horatermino DESC
        LIMIT
          1
      ) IS FALSE THEN 'NÃO'
      ELSE 'NÃO INFORMADO'
    END
  ) AS "Liberado Para Uso", */
  (
	SELECT
		sum(quantidade_hora_extra_comercial)
	FROM
		osmaodeobra osm
	WHERE osm.cod_os_serial = os.cod_os_serial
  ) AS "Quantidade hora extra comercial",
  (
  SELECT
  	sum(valor_hora_extra_comercial)
  FROM
  	osmaodeobra osm
  WHERE osm.cod_os_serial = os.cod_os_serial
	) as "Valor hora extra comercial" ,
	(
	SELECT
		sum(osm.quantidade_hora_extra_fds_feriado)
	FROM
		osmaodeobra osm
	WHERE osm.cod_os_serial = os.cod_os_serial
	) AS "Quantidade hora extra fim de semana/feriados",
	(
	SELECT
		sum(valor_hora_extra_fds_feriado)
	FROM
		osmaodeobra osm
	WHERE osm.cod_os_serial = os.cod_os_serial
	) AS "Valor hora extra fim de semana/feriados"
FROM
  os
  LEFT JOIN os as ospai ON ospai.cod_os_serial = os.cod_ospai_serial
  LEFT JOIN empresa AS emp ON emp.cod_empresa_serial = os.cod_empresa_serial
  LEFT JOIN grupoempresa AS gemp ON gemp.cod_grupoempresa_serial = emp.cod_grupoempresa_serial
  LEFT JOIN complexidadeos cos ON cos.cod_complexidadeos_serial = os.cod_complexidadeos_serial
  LEFT JOIN prioridade prio ON os.prioridade = prio.cod_prioridade_serial
  LEFT JOIN oficina OF ON os.cod_oficina_serial = of.cod_oficina_serial
  LEFT JOIN equipamento s ON s.cod_equipamento_serial = os.cod_setor_serial
  LEFT JOIN entidade cli ON cli.cod_entidade_serial = s.cod_cliente_serial
  LEFT JOIN endereco endea ON cli.cod_enderecores_serial = endea.cod_endereco_serial
  LEFT JOIN estado endecli ON endea.cod_estado_serial = endecli.cod_estado_serial
  LEFT JOIN planopreventiva pm ON pm.cod_planopreventiva_serial = os.cod_planopreventiva_serial
  LEFT JOIN tipomanutencao tm ON os.cod_tipomanutencao_serial = tm.cod_tipomanutencao_serial
  LEFT JOIN requisicaoos req ON os.cod_requisicaoos_serial = req.cod_requisicaoos_serial
  LEFT JOIN avaliacaorequisicao areq ON areq.id = req.avaliacaorequisicao_id
  LEFT JOIN usuario AS us ON req.cod_usuario_serial = us.cod_usuario_serial
  LEFT JOIN motivocancelamentoos AS mtc ON mtc.cod_motivocancelamentoos_serial = os.cod_motivocancelamentoos_serial
  LEFT JOIN funcionario resp ON os.cod_responsavel_serial = resp.cod_funcionario_serial,
  equipamento e
  LEFT JOIN modelo m ON e.cod_modelo_serial = m.cod_modelo_serial
  LEFT JOIN planoequipamento pe ON pe.cod_planoequipamento_serial = m.cod_planoequipamento_serial
  LEFT JOIN fabricante f ON m.cod_fabricante_serial = f.cod_fabricante_serial
  LEFT JOIN entidade cl ON e.cod_cliente_serial = cl.cod_entidade_serial
  LEFT JOIN criticidade c ON e.cod_criticidade_serial = c.cod_criticidade_serial
WHERE
	(os.cod_equipamento_serial = e.cod_equipamento_serial)
ORDER BY
  os.cod_os_nominal