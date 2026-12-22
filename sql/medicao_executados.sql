-- Procedimentos de manutenção EXECUTADOS - blocos de medição
-- Uma linha por ponto medido em cada OS (blocos tipo 'M' medição de ponto / 'C' medição livre).
-- As N leituras de cada ponto (osprocedimentoitem.medicao 1..N) vêm agregadas em "Leituras".
-- "Média das Leituras" é calculada das leituras brutas; "Média Calculada (Sistema)", VVC,
-- limites e resultado vêm de osprocedimentocalculo, que o sistema só preenche quando o
-- bloco é avaliado (conforme / não conforme).
-- Situação do bloco (osprocedimentobloco.situacao): 0 aberto, 1 conforme, 2 não conforme, 4 não se aplica.
-- Tolerância: condição 1 MÍN (>=), 2 MÁX (<=), 3 MAIOR QUE, 4 MENOR QUE, 5 IGUAL A, 6 DIFERENTE DE.
SELECT
    o.cod_empresa_serial,
    e.razaosocial                                         AS "Empresa",
    o.cod_os_serial                                       AS "Código da OS",   -- usado no filtro de período
    o.cod_os_nominal                                      AS "OS",
    fdata(o.dataabertura)                                 AS "Abertura da OS",
    fossituacao(o.situacao)                               AS "Situação da OS",
    tm.descricao                                          AS "Tipo de Manutenção",
    CASE WHEN eq.setor_int = 1 THEN '' ELSE eq.cod_equipamento_nominal END AS "TAG",
    pe.descricao                                          AS "Equipamento",
    s.setordescricao                                      AS "Setor",
    p.cod_procedimento_nominal || ' - ' || p.descricao    AS "Procedimento",
    fdata(op.dataexecucao) || COALESCE(' ' || op.horaexecucao, '') AS "Execução do Procedimento",
    fe.nome                                               AS "Executor",
    pb.numero || ' - ' || pb.descricao                    AS "Bloco",
    CASE pb.tipo
        WHEN 'M' THEN 'MEDIÇÃO DE PONTO'
        WHEN 'C' THEN 'BLOCO DE MEDIÇÃO LIVRE'
        ELSE pb.tipo
    END                                                   AS "Tipo do Bloco",
    CASE ob.situacao
        WHEN 0 THEN 'ABERTO'
        WHEN 1 THEN 'CONFORME'
        WHEN 2 THEN 'NÃO CONFORME'
        WHEN 4 THEN 'NÃO SE APLICA'
        ELSE ob.situacao::text
    END                                                   AS "Situação do Bloco",
    NULLIF(concat_ws(' - ', pi.numero, pi.descricao), '') AS "Item",
    replace(pi.ponto::text, '.', ',')                     AS "Ponto (Referência)",
    u.cod_unidade_nominal                                 AS "Unidade",
    CASE COALESCE(pi.parametrocondicao1, piref.parametrocondicao1)
        WHEN '1' THEN 'MÍN: ' WHEN '2' THEN 'MÁX: ' WHEN '3' THEN 'MAIOR QUE: '
        WHEN '4' THEN 'MENOR QUE: ' WHEN '5' THEN 'IGUAL A: ' WHEN '6' THEN 'DIFERENTE DE: '
    END || replace(COALESCE(pi.parametro1, piref.parametro1)::text, '.', ',') ||
    CASE COALESCE(pi.parametrometodo1, piref.parametrometodo1)
        WHEN 'U' THEN ' (UNIDADE)' WHEN 'P' THEN ' (% do VVC)' WHEN 'V' THEN ' (Ponto do VVC)' ELSE ''
    END                                                   AS "Tolerância 1",
    CASE COALESCE(pi.parametrocondicao2, piref.parametrocondicao2)
        WHEN '1' THEN 'MÍN: ' WHEN '2' THEN 'MÁX: ' WHEN '3' THEN 'MAIOR QUE: '
        WHEN '4' THEN 'MENOR QUE: ' WHEN '5' THEN 'IGUAL A: ' WHEN '6' THEN 'DIFERENTE DE: '
    END || replace(COALESCE(pi.parametro2, piref.parametro2)::text, '.', ',') ||
    CASE COALESCE(pi.parametrometodo2, piref.parametrometodo2)
        WHEN 'U' THEN ' (UNIDADE)' WHEN 'P' THEN ' (% do VVC)' WHEN 'V' THEN ' (Ponto do VVC)' ELSE ''
    END                                                   AS "Tolerância 2",
    CASE WHEN ob.naoaplica = 'S' THEN 'Não se aplica'
         ELSE COALESCE(lt.leituras, 'Não preenchido')
    END                                                   AS "Leituras",
    round(lt.media, 3)                                    AS "Média das Leituras",
    CASE WHEN NULLIF(calc.resconf1, '') IS NOT NULL
         THEN calc.medialeituras1 END                     AS "Média Calculada (Sistema)",
    CASE WHEN NULLIF(calc.resconf1, '') IS NOT NULL
         THEN calc.vvc1 END                               AS "VVC",
    calc.parametro1formatado                              AS "Limite 1 (Calculado)",
    calc.parametro2formatado                              AS "Limite 2 (Calculado)",
    NULLIF(calc.resconf1, '')                             AS "Resultado do Ponto",
    ob.justificativa                                      AS "Justificativa do Bloco"
FROM os o
JOIN empresa e
       ON e.cod_empresa_serial = o.cod_empresa_serial
JOIN osprocedimento op
       ON op.cod_os_serial = o.cod_os_serial
JOIN procedimento p
       ON p.cod_procedimento_serial = op.cod_procedimento_serial
JOIN osprocedimentobloco ob
       ON ob.cod_osprocedimento_serial = op.cod_osprocedimento_serial
JOIN procedimentobloco pb
       ON pb.cod_procedimentobloco_serial = ob.cod_procedimentobloco_serial
      AND pb.tipo <> 'Q'                             -- somente blocos de MEDIÇÃO
JOIN osprocedimentoitem oi                           -- 1 linha por ponto (âncora na 1ª medição)
       ON oi.cod_osprocedimentobloco_serial = ob.cod_osprocedimentobloco_serial
      AND oi.medicao = 1
JOIN procedimentoitem pi
       ON pi.cod_procedimentoitem_serial = oi.cod_procedimentoitem_serial
LEFT JOIN procedimentoitem piref                     -- item de referência (tolerância herdada)
       ON piref.cod_procedimentoitem_serial = pi.cod_procedimentopaiitem_serial
LEFT JOIN unidade u
       ON u.cod_unidade_serial = COALESCE(pi.cod_unidade_serial, pb.cod_unidade_serial)
LEFT JOIN osprocedimentocalculo calc                 -- resultado calculado pelo sistema
       ON calc.cod_osprocedimentobloco_serial = ob.cod_osprocedimentobloco_serial
      AND calc.cod_procedimentoitem_serial = oi.cod_procedimentoitem_serial
LEFT JOIN funcionario fe
       ON fe.cod_funcionario_serial = op.cod_executor_serial
LEFT JOIN tipomanutencao tm
       ON tm.cod_tipomanutencao_serial = o.cod_tipomanutencao_serial
LEFT JOIN equipamento eq
       ON eq.cod_equipamento_serial = o.cod_equipamento_serial
LEFT JOIN modelo m
       ON m.cod_modelo_serial = eq.cod_modelo_serial
LEFT JOIN planoequipamento pe
       ON pe.cod_planoequipamento_serial = m.cod_planoequipamento_serial
LEFT JOIN equipamento s
       ON s.cod_equipamento_serial = o.cod_setor_serial
LEFT JOIN LATERAL (                                  -- todas as leituras do ponto, na ordem
        SELECT string_agg(replace(oil.leitura1::text, '.', ','), ' | ' ORDER BY oil.medicao) AS leituras,
               avg(oil.leitura1)                                                         AS media
        FROM osprocedimentoitem oil
        WHERE oil.cod_osprocedimentobloco_serial = ob.cod_osprocedimentobloco_serial
          AND oil.cod_procedimentoitem_serial = oi.cod_procedimentoitem_serial
          AND oil.leitura1 IS NOT NULL
     ) lt ON true
ORDER BY o.cod_os_nominal, p.descricao, pb.numero, pi.ponto
