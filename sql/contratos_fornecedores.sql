-- Cadastro de contratos com FORNECEDORES / assistência técnica (contratoassistencia)
-- Situação: A ativo, P pendente, E encerrado, C cancelado.
-- "Vigência" é calculada pelas datas (mesma regra do dashboard de contratos).
SELECT
    ca.cod_empresa_serial,
    emp.razaosocial                                       AS "Empresa",
    ca.cod_contratoassistencia_serial                     AS "Código do Contrato",
    ca.numero                                             AS "Número",
    ca.descricao                                          AS "Descrição",
    tc.descricao                                          AS "Tipo de Contrato",
    forn.razaosocial                                      AS "Fornecedor",
    forn.cnpj                                             AS "CNPJ do Fornecedor",
    CASE ca.situacao
        WHEN 'A' THEN 'ATIVO'
        WHEN 'P' THEN 'PENDENTE'
        WHEN 'E' THEN 'ENCERRADO'
        WHEN 'C' THEN 'CANCELADO'
        ELSE ca.situacao
    END                                                   AS "Situação",
    CASE
        WHEN ca.situacao IN ('E', 'C')       THEN ''
        WHEN ca.datainicio > current_date    THEN 'FUTURO'
        WHEN ca.datafim < current_date       THEN 'VENCIDO'
        ELSE 'VIGENTE'
    END                                                   AS "Vigência",
    fdata(ca.datainicio)                                  AS "Data de Início",
    fdata(ca.datafim)                                     AS "Data de Fim",
    fdata(ca.datafimvigencia)                             AS "Data Fim da Vigência",
    CASE ca.abrangencia
        WHEN 'E' THEN 'EQUIPAMENTOS'
        WHEN 'S' THEN 'SETORES'
        ELSE ca.abrangencia
    END                                                   AS "Abrangência",
    (SELECT count(*) FROM contratoassistenciaeq cae
      WHERE cae.cod_contratoassistencia_serial = ca.cod_contratoassistencia_serial) AS "Qtd. Equipamentos/Setores",
    ca.cobertura                                          AS "Cobertura",
    ca.valor                                              AS "Valor",
    ca.valorlimite                                        AS "Valor Limite",
    ca.bdi                                                AS "BDI",
    CASE ca.pgtoperiodicidade WHEN 'M' THEN 'MENSAL' ELSE ca.pgtoperiodicidade END AS "Periodicidade de Pagamento",
    ca.diavencimento                                      AS "Dia de Vencimento",
    ca.diafaturar                                         AS "Dia de Faturar",
    parc.qtd_parcelas                                     AS "Qtd. Parcelas",
    parc.total_parcelas                                   AS "Total das Parcelas",
    parc.total_pago                                       AS "Total Pago",
    ca.tempoatendimento || ' ' ||
    CASE ca.tempoatendimentounidade WHEN 'I' THEN 'MINUTO(S)' WHEN 'H' THEN 'HORA(S)' WHEN 'D' THEN 'DIA(S)'
         ELSE COALESCE(ca.tempoatendimentounidade, '') END AS "Tempo de Atendimento",
    ca.temposolucao || ' ' ||
    CASE ca.temposolucaounidade WHEN 'I' THEN 'MINUTO(S)' WHEN 'H' THEN 'HORA(S)' WHEN 'D' THEN 'DIA(S)'
         ELSE COALESCE(ca.temposolucaounidade, '') END     AS "Tempo de Solução",
    ofi.descricao                                         AS "Oficina",
    prd.descricao                                         AS "Centro de Custo",
    COALESCE(fp.descricao, ca.fontepagadora)              AS "Fonte Pagadora",
    gestor.nome                                           AS "Gestor do Contrato",
    ca.gestorfornecedor                                   AS "Gestor do Fornecedor",
    ca.gestorfornecedortelefone                           AS "Telefone Gestor do Fornecedor",
    ca.gestorfornecedorramal                              AS "Ramal Gestor do Fornecedor",
    ca.gestorfornecedoremail                              AS "E-mail Gestor do Fornecedor",
    CASE WHEN ca.monitoramentocorporativo THEN 'SIM' ELSE 'NÃO' END AS "Monitoramento Corporativo",
    mc.descricao                                          AS "Motivo do Cancelamento",
    ca.observacoescancelamento                            AS "Observações do Cancelamento"
FROM contratoassistencia ca
INNER JOIN empresa emp
    ON emp.cod_empresa_serial = ca.cod_empresa_serial
LEFT JOIN entidade forn
    ON forn.cod_entidade_serial = ca.cod_entidade_serial
LEFT JOIN tipocontratomanutencao tc
    ON tc.cod_tipocontratomanutencao_serial = ca.cod_tipocontratomanutencao_serial
LEFT JOIN oficina ofi
    ON ofi.cod_oficina_serial = ca.cod_oficina_serial
LEFT JOIN planorecdesp prd
    ON prd.cod_planorecdesp_serial = ca.cod_planorecdesp_serial
LEFT JOIN fontepagadora fp
    ON fp.cod_fontepagadora_serial = ca.cod_fontepagadora_serial
LEFT JOIN funcionario gestor
    ON gestor.cod_funcionario_serial = ca.cod_funcionario_serial
LEFT JOIN motivocancelamentocontrato mc
    ON mc.cod_motivocancelamentocontrato_serial = ca.cod_motivocancelamentocontrato_serial
LEFT JOIN LATERAL (
        SELECT count(*)          AS qtd_parcelas,
               sum(p.valormoeda) AS total_parcelas,
               sum(p.valorpgto)  AS total_pago
        FROM contratoassistenciaparcela p
        WHERE p.cod_contratoassistencia_serial = ca.cod_contratoassistencia_serial
     ) parc ON true
ORDER BY emp.razaosocial, ca.numero
