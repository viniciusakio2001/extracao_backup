select
coalesce(e.cod_empresa_serial, ps.cod_empresa_serial) as cod_empresa_serial, -- empresa do almoxarifado (sem estoque: empresa do produto); usado no filtro do main.py
emp.razaosocial,
ps.cod_produtoservico_nominal,
ps.descricao as descricao_produto,
pp.descricao as descricao_categoria,
ps.controlarestoque,
ps.fracao as quantidadefracionada,
case when ps.exigelote='1' then 'S'
when ps.exigelote='0' then 'N'
end as lote,
unent.cod_unidade_nominal as cod_unidade_entrada,
unsai.cod_unidade_nominal as cod_unidade_saida,
ps.conversaoentradasaida as unidade_de_conversao,
unent.descricao as descricao_unidade_entrada,
unsai.descricao as descrica_unidade_saida,
ps.descricaoresumida as descricao_resumida_produto,
ps.especificacoes,
ps.cod_produto_integra,
ps.movimentacao,
ps.datacadastro,
ps.valorultimacompra,
ps.quantidadeultimacompra,
ps.localizacao,
ps.estoqueseguranca,
ps.estoquemaximo,
ps.precocompra,
case 
when ps.ativo='S' then 'Ativo'
when ps.ativo='N' then 'Inativo'
end as Status,
e.setordescricao as almoxarifado,
ea.estoqueatual
from produtoservico ps
inner join planoproduto pp on pp.cod_planoproduto_serial = ps.cod_planoproduto_serial
inner join unidade unent on unent.cod_unidade_serial = ps.cod_unidadeentrada_serial
inner join unidade unsai on unsai.cod_unidade_serial = ps.cod_unidadesaida_serial
inner join empresa emp on emp.cod_empresa_serial = ps.cod_empresa_serial
left join estoquealmoxarifado ea on ea.cod_produtoservico_serial = ps.cod_produtoservico_serial
left join equipamento e on e.cod_equipamento_serial = ea.cod_setor_serial
where categoria='P'
order by cod_produtoservico_nominal asc

