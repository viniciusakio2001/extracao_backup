-- Cadastro de colaboradores (tabela funcionario)
-- Não exporta: assinatura (imagem) e pin (credencial de acesso).
SELECT
    f.cod_empresa_serial,
    emp.razaosocial                                       AS "Empresa",
    f.cod_funcionario_serial                              AS "Código do Colaborador",
    f.matricula                                           AS "Matrícula",
    f.nome                                                AS "Nome",
    fc.descricao                                          AS "Cargo",
    tv.descricao                                          AS "Tipo de Vínculo",
    terc.nome                                             AS "Terceirizado de",
    CASE f.situacao
        WHEN 'A' THEN 'ATIVO'
        WHEN 'D' THEN 'DESLIGADO'
        ELSE f.situacao
    END                                                   AS "Situação",
    fdata(f.dataadmissao)                                 AS "Data de Admissão",
    fdata(f.datadesligamento)                             AS "Data de Desligamento",
    f.motivodesligamento                                  AS "Motivo do Desligamento",
    f.cpf                                                 AS "CPF",
    f.rg                                                  AS "RG",
    fdata(f.datanascimento)                               AS "Data de Nascimento",
    CASE f.sexo WHEN 'M' THEN 'MASCULINO' WHEN 'F' THEN 'FEMININO' ELSE f.sexo END AS "Sexo",
    CASE f.estadocivil WHEN 'S' THEN 'SOLTEIRO(A)' WHEN 'C' THEN 'CASADO(A)' ELSE f.estadocivil END AS "Estado Civil",
    f.filiacao                                            AS "Filiação",
    f.tiposanguineo                                       AS "Tipo Sanguíneo",
    f.email                                               AS "E-mail",
    f.celular                                             AS "Celular",
    f.telefone                                            AS "Telefone",
    f.telefone2                                           AS "Telefone 2",
    f.ramal                                               AS "Ramal",
    Formataendereco('', en.logradouro, en.numero, en.complemento, en.bairro, cid.nome, est.sigla) AS "Endereço",
    en.cep                                                AS "CEP",
    f.crea                                                AS "CREA",
    f.cft                                                 AS "CFT",
    f.cnhcategoria                                        AS "CNH Categoria",
    f.cnhnumero                                           AS "CNH Número",
    fdata(f.cnhvencimento)                                AS "CNH Vencimento",
    f.horastrabalho                                       AS "Horas de Trabalho",
    f.cargahorariasemanal                                 AS "Carga Horária Semanal",
    f.valorhoratecnica                                    AS "Valor Hora Técnica",
    f.salario                                             AS "Salário",
    f.comissaoaliquota                                    AS "Comissão (%)",
    f.aliquotapeca                                        AS "Alíquota Peça (%)",
    f.aliquotaservico                                     AS "Alíquota Serviço (%)",
    banco.razaosocial                                     AS "Banco",
    f.agencia                                             AS "Agência",
    f.contacorrente                                       AS "Conta Corrente",
    u.login                                               AS "Usuário do Sistema",
    ofp.descricao                                         AS "Oficina Primária",
    ofs.oficinas                                          AS "Oficinas",
    f.cod_funcionario_integra                             AS "Código Integração"
FROM funcionario f
INNER JOIN empresa emp
    ON emp.cod_empresa_serial = f.cod_empresa_serial
LEFT JOIN funcionariocargo fc
    ON fc.cod_funcionariocargo_serial = f.cod_funcionariocargo_serial
LEFT JOIN tipovinculofuncionario tv
    ON tv.cod_tipovinculofuncionario_serial = f.cod_tipovinculofuncionario_serial
LEFT JOIN funcionario terc
    ON terc.cod_funcionario_serial = f.cod_funcionarioterceirizado_serial
LEFT JOIN usuario u
    ON u.cod_usuario_serial = f.cod_usuario_serial
LEFT JOIN entidade banco
    ON banco.cod_entidade_serial = f.cod_banco_serial
LEFT JOIN oficina ofp
    ON ofp.cod_oficina_serial = f.cod_oficinaprimaria_serial
LEFT JOIN endereco en
    ON en.cod_endereco_serial = f.cod_endereco_serial
LEFT JOIN cidade cid
    ON cid.cod_cidade_serial = en.cod_cidade_serial
LEFT JOIN estado est
    ON est.cod_estado_serial = en.cod_estado_serial
LEFT JOIN LATERAL (
        SELECT string_agg(o.descricao, ' | ' ORDER BY o.descricao) AS oficinas
        FROM funcionariooficina fo
        JOIN oficina o ON o.cod_oficina_serial = fo.cod_oficina_serial
        WHERE fo.cod_funcionario_serial = f.cod_funcionario_serial
     ) ofs ON true
ORDER BY emp.razaosocial, f.nome
