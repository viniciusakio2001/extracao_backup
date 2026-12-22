-- Procedimentos de manutenção EXECUTADOS - lista de verificação (checklist)
-- Uma linha por item respondido em cada OS (blocos tipo 'Q').
-- Blocos de medição (tipo 'M'/'C') ficam em medicao_executados.sql.
-- Situação do bloco (osprocedimentobloco.situacao): 0 aberto, 1 conforme, 2 não conforme, 4 não se aplica.
-- Resposta padrão (osprocedimentoitem.leitura1): 1 conforme, 2 não conforme, 3 não se aplica;
-- blocos com opção personalizada usam a descrição de procedimentoopcaoitem.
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
    oc.ocorrencias                                        AS "Ocorrência",
    p.cod_procedimento_nominal || ' - ' || p.descricao    AS "Procedimento",
    fdata(op.dataexecucao) || COALESCE(' ' || op.horaexecucao, '') AS "Execução do Procedimento",
    fe.nome                                               AS "Executor",
    pb.numero || ' - ' || pb.descricao                    AS "Bloco",
    CASE ob.situacao
        WHEN 0 THEN 'ABERTO'
        WHEN 1 THEN 'CONFORME'
        WHEN 2 THEN 'NÃO CONFORME'
        WHEN 4 THEN 'NÃO SE APLICA'
        ELSE ob.situacao::text
    END                                                   AS "Situação do Bloco",
    pi.numero || ' - ' || pi.descricao                    AS "Item",
    CASE
        WHEN ob.naoaplica = 'S'        THEN 'Não se aplica'   -- bloco inteiro marcado N/A
        WHEN poi.descricao IS NOT NULL THEN poi.descricao     -- bloco com opção personalizada
        WHEN oi.leitura1 = 1           THEN 'Conforme'
        WHEN oi.leitura1 = 2           THEN 'Não conforme'
        WHEN oi.leitura1 = 3           THEN 'Não se aplica'
        ELSE 'Não preenchido'
    END                                                   AS "Resposta",
    ob.justificativa                                      AS "Justificativa do Bloco"
FROM os o
JOIN empresa e
       ON e.cod_empresa_serial = o.cod_empresa_serial
JOIN osprocedimento op                               -- procedimento aplicado na OS
       ON op.cod_os_serial = o.cod_os_serial
JOIN procedimento p
       ON p.cod_procedimento_serial = op.cod_procedimento_serial
JOIN osprocedimentobloco ob                          -- blocos executados
       ON ob.cod_osprocedimento_serial = op.cod_osprocedimento_serial
JOIN procedimentobloco pb
       ON pb.cod_procedimentobloco_serial = ob.cod_procedimentobloco_serial
      AND pb.tipo = 'Q'                              -- somente blocos de VERIFICAÇÃO
JOIN osprocedimentoitem oi                           -- respostas dos itens
       ON oi.cod_osprocedimentobloco_serial = ob.cod_osprocedimentobloco_serial
      AND oi.medicao = 1
JOIN procedimentoitem pi
       ON pi.cod_procedimentoitem_serial = oi.cod_procedimentoitem_serial
LEFT JOIN procedimentoopcaoitem poi                  -- opções personalizadas (ex.: Sim/Não RONDA)
       ON poi.cod_procedimentoopcao_serial = pb.cod_procedimentoopcao_serial
      AND poi.numero = oi.leitura1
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
LEFT JOIN LATERAL (                                  -- ocorrências da OS agregadas (evita duplicar linhas)
        SELECT string_agg(DISTINCT ocr.descricao, ' | ') AS ocorrencias
        FROM osocorrenciaservico oos
        JOIN ocorrencia ocr ON ocr.cod_ocorrencia_serial = oos.cod_ocorrencia_serial
        WHERE oos.cod_os_serial = o.cod_os_serial
     ) oc ON true
ORDER BY o.cod_os_nominal, p.descricao, pb.numero, pi.numero
