-- Cadastro de serviços (produtoservico categoria 'S' + plano de serviço)
-- Obs.: serviços são compartilhados entre empresas; o filtro por empresa fica no main.py
-- (cadastrado na empresa OU lançado em OS da empresa).
SELECT
    ps.cod_empresa_serial,
    emp.razaosocial                                       AS "Empresa",
    ps.cod_produtoservico_serial,
    ps.cod_produtoservico_nominal                         AS "Código do Serviço",
    ps.descricao                                          AS "Serviço",
    ps.descricaoresumida                                  AS "Descrição Resumida",
    pls.descricao                                         AS "Plano de Serviço",
    plspai.descricao                                      AS "Plano de Serviço (Pai)",
    oc.descricao                                          AS "Ocorrência Vinculada",
    un.cod_unidade_nominal                                AS "Unidade",
    ps.garantia || ' ' ||
    (CASE ps.garantiatempounidade
        WHEN 'D' THEN 'Dias'
        WHEN 'M' THEN 'Meses'
        WHEN 'A' THEN 'Anos'
    END)                                                  AS "Garantia",
    ps.precocompra                                        AS "Preço de Compra",
    ps.especificacoes                                     AS "Especificações",
    ps.cod_produto_integra                                AS "Código Integração",
    fdata(ps.datacadastro)                                AS "Data de Cadastro",
    CASE WHEN ps.ativo = 'S' THEN 'ATIVO' ELSE 'INATIVO' END AS "Situação"
FROM produtoservico ps
INNER JOIN empresa emp
    ON emp.cod_empresa_serial = ps.cod_empresa_serial
LEFT JOIN planoservico pls
    ON pls.cod_planoservico_serial = ps.cod_planoservico_serial
LEFT JOIN planoservico plspai
    ON plspai.cod_planoservico_serial = pls.cod_planoservicopai_serial
LEFT JOIN ocorrencia oc
    ON oc.cod_ocorrencia_serial = ps.cod_ocorrencia_serial
LEFT JOIN unidade un
    ON un.cod_unidade_serial = ps.cod_unidadesaida_serial
WHERE ps.categoria = 'S'
ORDER BY emp.razaosocial, pls.descricao, ps.descricao
