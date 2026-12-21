-- Banco: postgres (padrão) | Blocos de verificação (tipo 'Q') executados em OS
-- Índices aproveitados: os_codigo / os_dataabertura, osprocedimento_os,
--   osprocedimentobloco_osprocedimentobloco, osprocedimentoitem_osprocedimentoblocomedicao,
--   PKs de procedimento/procedimentobloco/procedimentoitem, osocorrenciaservico_os
SELECT
    e.razaosocial                                   AS "Empresa",
    o.cod_os_nominal                                AS "OS",
    tm.descricao                                    AS "Tipo de Manutenção",
    oc.ocorrencias                                  AS "Ocorrência",
    p.descricao                                     AS "Procedimento",
    pb.numero || ' - ' || pb.descricao              AS "Bloco",
    pi.numero || ' - ' || pi.descricao              AS "Item",
    CASE
        WHEN ob.naoaplica = 'S'          THEN 'Não se aplica'      -- bloco inteiro marcado N/A
        WHEN poi.descricao IS NOT NULL   THEN poi.descricao        -- bloco com opção personalizada
        WHEN oi.leitura1 = 1             THEN 'Sim'
        WHEN oi.leitura1 = 2             THEN 'Não'
        WHEN oi.leitura1 = 3             THEN 'Não se aplica'
        ELSE 'Não preenchido'
    END                                             AS "Resposta"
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
      AND pb.tipo = 'Q'                              -- somente blocos de VERIFICAÇÃO (M = medição)
JOIN osprocedimentoitem oi                           -- respostas dos itens
       ON oi.cod_osprocedimentobloco_serial = ob.cod_osprocedimentobloco_serial
      AND oi.medicao = 1
JOIN procedimentoitem pi
       ON pi.cod_procedimentoitem_serial = oi.cod_procedimentoitem_serial
LEFT JOIN procedimentoopcaoitem poi                  -- opções personalizadas (ex.: Sim/Não RONDA)
       ON poi.cod_procedimentoopcao_serial = pb.cod_procedimentoopcao_serial
      AND poi.numero = oi.leitura1
LEFT JOIN tipomanutencao tm
       ON tm.cod_tipomanutencao_serial = o.cod_tipomanutencao_serial
LEFT JOIN LATERAL (                                  -- ocorrências da OS agregadas (evita duplicar linhas)
        SELECT string_agg(DISTINCT ocr.descricao, ' | ') AS ocorrencias
        FROM osocorrenciaservico oos
        JOIN ocorrencia ocr ON ocr.cod_ocorrencia_serial = oos.cod_ocorrencia_serial
        WHERE oos.cod_os_serial = o.cod_os_serial
     ) oc ON true
ORDER BY o.cod_os_nominal, p.descricao, pb.numero, pi.numero;