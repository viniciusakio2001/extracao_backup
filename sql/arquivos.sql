-- Tabela "arquivo": anexos, fotos e assinaturas (somente METADADOS; o binário fica no storage, pelo codigo_guid)
-- Não exporta a coluna thumbnail (bytea).
-- arquivo é ligado ao registro de origem por (origem, origemid), sem FK.
-- Empresa: arquivo.empresaid; arquivos de colaborador não têm empresaid e usam a empresa do colaborador.
-- "Código da OS": OS a que o arquivo pertence (anexo/foto/assinatura da OS, requisição que virou OS,
-- e-mail enviado pela OS ou pela requisição). Vazio = arquivo de cadastro. Usado no filtro de período.
SELECT
    COALESCE(a.empresaid, fu.cod_empresa_serial)          AS cod_empresa_serial,
    emp.razaosocial                                       AS "Empresa",
    a.id                                                  AS "Código do Arquivo",
    a.nome || COALESCE(a.extensao, '')                    AS "Arquivo",
    a.extensao                                            AS "Extensão",
    round(a.tamanho / 1024.0, 1)                          AS "Tamanho (KB)",
    ta.descricao                                          AS "Tipo de Anexo",
    CASE a.origem
        WHEN 'os_anexo'                THEN 'OS - ANEXO'
        WHEN 'os_foto'                 THEN 'OS - FOTO'
        WHEN 'os_assinatura'           THEN 'OS - ASSINATURA'
        WHEN 'requisicaoos_anexo'      THEN 'REQUISIÇÃO - ANEXO'
        WHEN 'equipamento_anexo'       THEN 'EQUIPAMENTO/SETOR - ANEXO'
        WHEN 'equipamento_foto'        THEN 'EQUIPAMENTO/SETOR - FOTO'
        WHEN 'modelo_anexo'            THEN 'MODELO - ANEXO'
        WHEN 'procedimento_anexo'      THEN 'PROCEDIMENTO - ANEXO'
        WHEN 'procedimentobloco_anexo' THEN 'BLOCO DE PROCEDIMENTO - ANEXO'
        WHEN 'funcionario_anexo'       THEN 'COLABORADOR - ANEXO'
        WHEN 'funcionario_foto'        THEN 'COLABORADOR - FOTO'
        WHEN 'funcionario_assinatura'  THEN 'COLABORADOR - ASSINATURA'
        WHEN 'usuario_foto'            THEN 'USUÁRIO - FOTO'
        WHEN 'produto_foto'            THEN 'PRODUTO - FOTO'
        WHEN 'email_anexo'             THEN 'E-MAIL - ANEXO'
        WHEN 'galeriaitem_foto'        THEN 'GALERIA - FOTO'
        WHEN 'rastreabilidade_anexo'   THEN 'RASTREABILIDADE - ANEXO'
        WHEN 'curso_anexo'             THEN 'CURSO - ANEXO'
        ELSE upper(a.origem)
    END                                                   AS "Origem",
    CASE a.origem
        WHEN 'os_anexo' THEN
            (SELECT 'OS ' || os.cod_os_nominal FROM os WHERE os.cod_os_serial = a.origemid)
        WHEN 'os_foto' THEN
            (SELECT 'OS ' || os.cod_os_nominal FROM osfoto f JOIN os ON os.cod_os_serial = f.cod_os_serial
              WHERE f.cod_osfoto_serial = a.origemid)
        WHEN 'os_assinatura' THEN
            (SELECT 'OS ' || os.cod_os_nominal || COALESCE(' - ' || ass.nomeassinatura, '')
               FROM osassinatura ass JOIN os ON os.cod_os_serial = ass.cod_os_serial
              WHERE ass.cod_osassinatura_serial = a.origemid)
        WHEN 'requisicaoos_anexo' THEN
            (SELECT 'REQUISIÇÃO ' || r.cod_requisicaoos_serial ||
                    COALESCE(' / OS ' || (SELECT os.cod_os_nominal FROM os WHERE os.cod_os_serial = r.cod_os_serial), '')
               FROM requisicaoos r WHERE r.cod_requisicaoos_serial = a.origemid)
        WHEN 'equipamento_anexo' THEN
            (SELECT CASE WHEN eq.setor_int = 1 THEN 'SETOR ' || eq.setordescricao
                         ELSE 'TAG ' || eq.cod_equipamento_nominal END
               FROM equipamento eq WHERE eq.cod_equipamento_serial = a.origemid)
        WHEN 'equipamento_foto' THEN
            (SELECT CASE WHEN eq.setor_int = 1 THEN 'SETOR ' || eq.setordescricao
                         ELSE 'TAG ' || eq.cod_equipamento_nominal END
               FROM equipamento eq WHERE eq.cod_equipamento_serial = a.origemid)
        WHEN 'modelo_anexo' THEN
            (SELECT m.descricao FROM modelo m WHERE m.cod_modelo_serial = a.origemid)
        WHEN 'procedimento_anexo' THEN
            (SELECT p.descricao FROM procedimento p WHERE p.cod_procedimento_serial = a.origemid)
        WHEN 'procedimentobloco_anexo' THEN
            (SELECT pb.descricao FROM procedimentobloco pb WHERE pb.cod_procedimentobloco_serial = a.origemid)
        WHEN 'usuario_foto' THEN
            (SELECT u.nome FROM usuario u WHERE u.cod_usuario_serial = a.origemid)
        WHEN 'produto_foto' THEN
            (SELECT ps.cod_produtoservico_nominal || ' - ' || ps.descricao FROM produtoservico ps
              WHERE ps.cod_produtoservico_serial = a.origemid)
        WHEN 'email_anexo' THEN
            (SELECT em.assunto FROM email em WHERE em.cod_email_serial = a.origemid)
        WHEN 'galeriaitem_foto' THEN
            (SELECT g.descricao FROM galeriaitem g WHERE g.cod_galeriaitem_serial = a.origemid)
        WHEN 'rastreabilidade_anexo' THEN
            (SELECT r.descricao FROM rastreabilidade r WHERE r.cod_rastreabilidade_serial = a.origemid)
        WHEN 'curso_anexo' THEN
            (SELECT c.descricao FROM curso c WHERE c.cod_curso_serial = a.origemid)
        ELSE fu.nome                                       -- funcionario_anexo / _foto / _assinatura
    END                                                   AS "Referência",
    a.origemid                                            AS "Código de Origem",
    CASE a.origem
        WHEN 'os_anexo' THEN a.origemid
        WHEN 'os_foto' THEN
            (SELECT f.cod_os_serial FROM osfoto f WHERE f.cod_osfoto_serial = a.origemid)
        WHEN 'os_assinatura' THEN
            (SELECT ass.cod_os_serial FROM osassinatura ass WHERE ass.cod_osassinatura_serial = a.origemid)
        WHEN 'requisicaoos_anexo' THEN
            (SELECT r.cod_os_serial FROM requisicaoos r WHERE r.cod_requisicaoos_serial = a.origemid)
        WHEN 'email_anexo' THEN
            (SELECT CASE em.origem
                        WHEN 'os' THEN em.origemid
                        WHEN 'requisicaoos' THEN
                            (SELECT r.cod_os_serial FROM requisicaoos r WHERE r.cod_requisicaoos_serial = em.origemid)
                    END
               FROM email em WHERE em.cod_email_serial = a.origemid)
    END                                                   AS "Código da OS",
    CASE WHEN a.global = 1 THEN 'SIM' ELSE 'NÃO' END      AS "Global",
    to_char(a.datahoracriacao, 'DD/MM/YYYY HH24:MI:SS')   AS "Criado em",
    uc.nome                                               AS "Criado por",
    a.codigo_guid                                         AS "Código GUID (storage)"
FROM arquivo a
LEFT JOIN funcionario fu
    ON a.origem LIKE 'funcionario%'
   AND fu.cod_funcionario_serial = a.origemid
LEFT JOIN empresa emp
    ON emp.cod_empresa_serial = COALESCE(a.empresaid, fu.cod_empresa_serial)
LEFT JOIN tipo_anexo ta
    ON ta.id = a.tipo_anexo_id
LEFT JOIN usuario uc
    ON uc.cod_usuario_serial = a.usuariocriacaoid
ORDER BY emp.razaosocial, a.origem, a.datahoracriacao
