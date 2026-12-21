SELECT
    s.cod_empresa_serial,
    emp.razaosocial,
	s.cod_equipamento_serial as "cod_setor_serial",
	s.setordescricao as "setor",
	p.setordescricao as "Grupo"
FROM equipamento s
INNER JOIN empresa AS emp
	ON emp.cod_empresa_serial = s.cod_empresa_serial
LEFT JOIN equipamento p
	ON p.cod_equipamento_serial = s.cod_setorpai_serial
WHERE s.tipo='A' AND s.cod_cliente_serial IS NULL