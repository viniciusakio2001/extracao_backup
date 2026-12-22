-- Cadastro de ocorrências (com o plano/grupo de ocorrência)
-- Obs.: ocorrências são compartilhadas entre empresas; o filtro por empresa fica no main.py
-- (cadastrada na empresa OU usada em OS da empresa).
SELECT
    o.cod_empresa_serial,
    emp.razaosocial                                       AS "Empresa",
    o.cod_ocorrencia_serial                               AS "Código da Ocorrência",
    o.descricao                                           AS "Ocorrência",
    po.descricao                                          AS "Plano de Ocorrência",
    popai.descricao                                       AS "Plano de Ocorrência (Pai)",
    o.temposolucao                                        AS "Tempo de Solução",
    CASE o.temposolucaounidade
        WHEN 'I' THEN 'MINUTO(S)'
        WHEN 'H' THEN 'HORA(S)'
        WHEN 'D' THEN 'DIA(S)'
        ELSE o.temposolucaounidade
    END                                                   AS "Unidade do Tempo de Solução",
    CASE WHEN o.ativo = 'S' THEN 'ATIVO' ELSE 'INATIVO' END AS "Situação"
FROM ocorrencia o
INNER JOIN empresa emp
    ON emp.cod_empresa_serial = o.cod_empresa_serial
LEFT JOIN planoocorrencia po
    ON po.cod_planoocorrencia_serial = o.cod_planoocorrencia_serial
LEFT JOIN planoocorrencia popai
    ON popai.cod_planoocorrencia_serial = po.cod_planoocorrenciapai_serial
ORDER BY emp.razaosocial, po.descricao, o.descricao
