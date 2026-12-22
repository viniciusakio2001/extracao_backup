-- Cadastro de contratos com CLIENTES (contratocliente)
-- Usado por bases de prestadores de serviço; em bases de hospital normalmente vem vazio.
-- Situação: A ativo, P pendente, E encerrado, C cancelado.
SELECT
    cc.cod_empresa_serial,
    emp.razaosocial                                       AS "Empresa",
    cc.cod_contratocliente_serial                         AS "Código do Contrato",
    cc.numero                                             AS "Número",
    cc.descricao                                          AS "Descrição",
    cat.descricao                                         AS "Categoria",
    cli.razaosocial                                       AS "Cliente",
    cli.cnpj                                              AS "CNPJ/CPF do Cliente",
    CASE cc.situacao
        WHEN 'A' THEN 'ATIVO'
        WHEN 'P' THEN 'PENDENTE'
        WHEN 'E' THEN 'ENCERRADO'
        WHEN 'C' THEN 'CANCELADO'
        ELSE cc.situacao
    END                                                   AS "Situação",
    CASE
        WHEN cc.situacao IN ('E', 'C')       THEN ''
        WHEN cc.datainicio > current_date    THEN 'FUTURO'
        WHEN cc.datafim < current_date       THEN 'VENCIDO'
        ELSE 'VIGENTE'
    END                                                   AS "Vigência",
    fdata(cc.datainicio)                                  AS "Data de Início",
    fdata(cc.datafim)                                     AS "Data de Fim",
    fdata(cc.datafimvigencia)                             AS "Data Fim da Vigência",
    (SELECT count(*) FROM contratoclienteeq cce
      WHERE cce.cod_contratocliente_serial = cc.cod_contratocliente_serial) AS "Qtd. Equipamentos",
    cob.descricao                                         AS "Cobertura",
    cc.valor                                              AS "Valor",
    CASE cc.pgtoperiodicidade WHEN 'M' THEN 'MENSAL' ELSE cc.pgtoperiodicidade END AS "Periodicidade de Pagamento",
    cc.diavencimento                                      AS "Dia de Vencimento",
    fdata(cc.dataproximofaturamento)                      AS "Próximo Faturamento",
    fdata(cc.dataproximovencimento)                       AS "Próximo Vencimento",
    tp.descricao                                          AS "Tabela de Preço",
    fpg.descricao                                         AS "Forma de Pagamento",
    vend.nome                                             AS "Vendedor",
    cc.comissaoaliquota                                   AS "Comissão (%)",
    cc.comissao                                           AS "Comissão",
    CASE WHEN cc.locacao = 1 THEN 'SIM' ELSE 'NÃO' END    AS "Locação",
    CASE WHEN cc.faturado = 'S' THEN 'SIM' ELSE 'NÃO' END AS "Faturado",
    cc.prazoatendremoto || ' ' || COALESCE(
        CASE cc.prazoatendremotounidade WHEN 'I' THEN 'MINUTO(S)' WHEN 'H' THEN 'HORA(S)' WHEN 'D' THEN 'DIA(S)'
             ELSE cc.prazoatendremotounidade END, '')    AS "Prazo Atendimento Remoto",
    cc.prazoatendpresencial || ' ' || COALESCE(
        CASE cc.prazoatendpresencialunidade WHEN 'I' THEN 'MINUTO(S)' WHEN 'H' THEN 'HORA(S)' WHEN 'D' THEN 'DIA(S)'
             ELSE cc.prazoatendpresencialunidade END, '') AS "Prazo Atendimento Presencial",
    cc.prazosolucao || ' ' || COALESCE(
        CASE cc.prazosolucaounidade WHEN 'I' THEN 'MINUTO(S)' WHEN 'H' THEN 'HORA(S)' WHEN 'D' THEN 'DIA(S)'
             ELSE cc.prazosolucaounidade END, '')        AS "Prazo de Solução",
    prd.descricao                                         AS "Centro de Custo",
    fontp.descricao                                       AS "Fonte Pagadora",
    gestor.nome                                           AS "Gestor do Contrato",
    cc.gestorcontratante                                  AS "Gestor do Contratante",
    cc.gestorcontratantetelefone                          AS "Telefone Gestor do Contratante",
    cc.gestorcontratanteramal                             AS "Ramal Gestor do Contratante",
    cc.gestorcontratanteemail                             AS "E-mail Gestor do Contratante",
    cc.observacoes                                        AS "Observações",
    mc.descricao                                          AS "Motivo do Cancelamento",
    cc.observacoescancelamento                            AS "Observações do Cancelamento",
    cc.cod_contratocliente_integra                        AS "Código Integração"
FROM contratocliente cc
INNER JOIN empresa emp
    ON emp.cod_empresa_serial = cc.cod_empresa_serial
LEFT JOIN entidade cli
    ON cli.cod_entidade_serial = cc.cod_cliente_serial
LEFT JOIN categoriacontratocliente cat
    ON cat.id = cc.categoriacontratoclienteid
LEFT JOIN coberturacontrato cob
    ON cob.cod_coberturacontrato_serial = cc.cod_coberturacontrato_serial
LEFT JOIN tabelapreco tp
    ON tp.cod_tabelapreco_serial = cc.cod_tabelapreco_serial
LEFT JOIN formapgtoorcvnd fpg
    ON fpg.cod_formapgtoorcvnd_serial = cc.cod_formapgtoorcvnd_serial
LEFT JOIN funcionario vend
    ON vend.cod_funcionario_serial = cc.cod_vendedor_serial
LEFT JOIN funcionario gestor
    ON gestor.cod_funcionario_serial = cc.cod_funcionario_serial
LEFT JOIN planorecdesp prd
    ON prd.cod_planorecdesp_serial = cc.cod_planorecdesp_serial
LEFT JOIN fontepagadora fontp
    ON fontp.cod_fontepagadora_serial = cc.cod_fontepagadora_serial
LEFT JOIN motivocancelamentocontrato mc
    ON mc.cod_motivocancelamentocontrato_serial = cc.cod_motivocancelamentocontrato_serial
ORDER BY emp.razaosocial, cc.numero
