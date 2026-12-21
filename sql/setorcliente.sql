SELECT
    s.cod_empresa_serial,
    emp.razaosocial,
	s.cod_equipamento_serial as "cod_setor_serial",
	s.setordescricao as "setor",
	s.cod_cliente_serial as "cod_cliente_serial",
	c.razaosocial as "cliente",
	p.setordescricao as "Grupo"
FROM equipamento s
INNER JOIN empresa AS emp
	ON emp.cod_empresa_serial = s.cod_empresa_serial
INNER JOIN entidade AS c
	ON c.cod_entidade_serial = s.cod_cliente_serial
LEFT JOIN equipamento p
	ON p.cod_equipamento_serial = s.cod_setorpai_serial
WHERE s.tipo='A'