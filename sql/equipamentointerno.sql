SELECT     
		   e.cod_empresa_serial, 
		   emp.razaosocial               AS empresarazaosocial,
           e.cod_equipamento_nominal AS tag,
		   e.nserie as Numero_serie,
		   e.tombamento AS patrimonio,
		   e.cod_equipamento_extra AS Codigo_Extra,
		   pe.descricao                  AS equipamento,
           m.descricao                   AS modelo,
		   f.razaosocial                 AS fabricante,
		   c.descricao                   AS criticidade,
           prio.descricao                AS prioridade,
           cli.cod_entidade_serial       AS Codigo_Cliente,
		   cli.razaosocial
                      || COALESCE(' ('
                      || en.estadosigla
                      || ')','')         AS clientenome,
		   s.setordescricao              AS setor,
           Formataendereco('',en.logradouro, en.numero, en.complemento, en.bairro, en.cidadedescricao, en.estadosigla) AS endereco,
           en.estadosigla                                                                                              AS uf,
           COALESCE(en.bairro, '')                                                                                     AS bairro,
           COALESCE(en.cidadedescricao, '')                                                                            AS cidade,
           COALESCE(en.cep, '')  AS cep, 
		   Equip_retornacentrocusto(e.cod_equipamento_serial) AS centrodecusto,
		   Fdata(e.dataaquisicao)                             AS dataaquisicao,
		   Fvalor(e.valoraquisicao)                           AS valoraquisicao,
		   e.notafiscal,
		   Fvalor(e.valordesubstituicao) AS valor_de_substituicao,
		   Fdata(e.datafabricacao)  AS 	Data_de_Fabricacao, 
		   Fdata(e.datainstalacao)  AS  data_de_instalacao,
           Fdata(e.datainativacao)  AS  Data_de_Inativacao,
		   Fdata(e.datagarantiaoriginal)  AS data_de_garantia,
		   Fdata(e.garantiaestendida)     AS garantiaestendida,
		   ''                             AS componentede,
		   m.registroanvisa,
           Fdata(m.registroanvisavalidade) AS validaderegistroanvisa,
           sequip.descricao
                      || COALESCE(' - '
                      || e.statusproprietario,'') AS situacao,
           CASE
                      WHEN e.baixado = 'N' THEN 'ATIVO'
                      WHEN e.baixado = 'S' THEN 'INATIVO'
           END                           AS status,
           Fdata(m.endoflife)              AS endoflife,
           Fdata(m.endofservice)           AS endofservice,
           forn.razaosocial                AS fornecedor,
           e.observacao,
		   osse.datagarantiaexterna        AS datagarantiaexterna

FROM       equipamento s
INNER JOIN equipamento e
ON         s.cod_equipamento_serial = e.cod_equipamentoagregado_serial
INNER JOIN
           (
                      SELECT     empi.cod_empresa_serial ,
                                 empi.razaosocial ,
                                 empi.cod_endereco_serial
                      FROM       empresa EMPI
                      INNER JOIN usuarioempresa UE
                      ON         empi.cod_empresa_serial = ue.cod_empresa_serial
                      WHERE		 ue.cod_usuario_serial = 999 ) AS emp
ON         e.cod_empresa_serial = emp.cod_empresa_serial
INNER JOIN modelo AS m
ON         e.cod_modelo_serial = m.cod_modelo_serial
INNER JOIN planoequipamento PE
ON         m.cod_planoequipamento_serial = pe.cod_planoequipamento_serial
LEFT JOIN  planoequipamento PEPAI
ON         pe.cod_planoequipamentopai_serial = pepai.cod_planoequipamento_serial
LEFT JOIN  entidade cli
ON         cli.cod_entidade_serial = s.cod_cliente_serial
LEFT JOIN  fabricante F
ON         m.cod_fabricante_serial = f.cod_fabricante_serial
LEFT JOIN  criticidade C
ON         e.cod_criticidade_serial = c.cod_criticidade_serial
LEFT JOIN  prioridade AS prio
ON         prio.cod_prioridade_serial = e.cod_prioridade_serial
LEFT JOIN  statusequipamento SEQUIP
ON         e.status = sequip.cod_statusequipamento_serial
LEFT JOIN  entidade forn
ON         e.cod_fornecedor_serial = forn.cod_entidade_serial
AND        forn.categoria = 'F'
LEFT JOIN  lateral
           (
                    select   "cod_equipamento_serial",
                             array_to_string(array_agg('DE SERVIÇO: '
                                      || "razaosocial"
                                      || ' ATÉ: '
                                      || fdata("datagarantia")
                                      || ' NA OS: '
                                      || "cod_os_nominal"), '; ') AS datagarantiaexterna
                    FROM     (
                                        SELECT     os.cod_equipamento_serial,
                                                   osse.datagarantia,
                                                   os.cod_os_nominal,
                                                   asst.razaosocial
                                        FROM       equipamento
                                        INNER JOIN os
                                        ON         os.cod_equipamento_serial = equipamento.cod_equipamento_serial
                                        INNER JOIN osservicoexterno osse
                                        ON         osse.cod_os_serial = os.cod_os_serial
                                        INNER JOIN entidade asst
                                        ON         asst.cod_entidade_serial = osse.cod_assistenciatecnica_serial
                                        WHERE      os.cod_equipamento_serial = e.cod_equipamento_serial ) garantiasexternas
                    GROUP BY "cod_equipamento_serial" ) AS osse
ON         osse.cod_equipamento_serial = e.cod_equipamento_serial
LEFT JOIN
           (
                     SELECT    e.cod_endereco_serial AS cod_endereco_serial,
                               e.cod_pais_serial     AS cod_pais_serial,
                               e.cod_estado_serial   AS cod_estado_serial,
                               e.cod_cidade_serial   AS cod_cidade_serial,
                               e.cep                 AS cep,
                               e.numero              AS numero,
                               e.bairro              AS bairro,
                               e.logradouro          AS logradouro,
                               e.complemento         AS complemento,
                               es.nome               AS estadodescricao,
                               es.sigla              AS estadosigla,
                               c.nome                AS cidadedescricao,
                               e.geolocalizacao_id,
                               p.nome   AS paisdescricao
                     FROM      endereco AS e
                     LEFT JOIN estado   AS es
                     ON        (
                                         es.cod_estado_serial = e.cod_estado_serial)
                     LEFT JOIN cidade AS c
                     ON       (
                                         c.cod_cidade_serial = e.cod_cidade_serial)
                     LEFT JOIN pais AS p
                     ON       (
                                         p.cod_pais_serial = e.cod_pais_serial) ) AS en
ON         en.cod_endereco_serial =
           CASE
                      WHEN s.cod_cliente_serial IS NULL THEN emp.cod_endereco_serial
                      ELSE cli.cod_enderecores_serial
           END
WHERE e.cod_cliente_serial IS NULL
ORDER BY   pe.descricao