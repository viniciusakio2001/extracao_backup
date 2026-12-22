-- Cadastro de pendências (tipos de pendência de OS)
-- Tabela GLOBAL: não tem cod_empresa_serial, por isso é exportada sem filtro de empresa.
SELECT
    p.cod_pendencia_serial                                AS "Código da Pendência",
    p.descricao                                           AS "Pendência",
    p.instrucoes                                          AS "Instruções",
    p.prazoatendimento                                    AS "Prazo de Atendimento",
    CASE p.prazounidade
        WHEN 'I' THEN 'MINUTO(S)'
        WHEN 'H' THEN 'HORA(S)'
        WHEN 'D' THEN 'DIA(S)'
        ELSE p.prazounidade
    END                                                   AS "Unidade do Prazo",
    CASE WHEN p.vencida_justificar THEN 'SIM' ELSE 'NÃO' END   AS "Justificar quando Vencida",
    CASE WHEN p.devolucaodepeca THEN 'SIM' ELSE 'NÃO' END      AS "Devolução de Peça",
    CASE WHEN p.enviaremailresponsavelos = 1 THEN 'SIM' ELSE 'NÃO' END AS "Enviar E-mail ao Responsável da OS",
    CASE WHEN p.enviaremailrequisitante = 1 THEN 'SIM' ELSE 'NÃO' END  AS "Enviar E-mail ao Requisitante",
    CASE WHEN p.ativa = 'S' THEN 'ATIVA' ELSE 'INATIVA' END    AS "Situação"
FROM pendencia p
ORDER BY p.descricao
