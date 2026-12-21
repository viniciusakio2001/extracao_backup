SELECT
	u.cod_usuario_serial,
	u.nome,
	u.login,
	u.email,
	u.bloqueado,
	string_agg(emp.razaosocial::TEXT, ' | ' ORDER BY ue.cod_empresa_serial) as empresa_vinculadas
FROM usuario u
LEFT JOIN usuarioempresa ue
	ON u.cod_usuario_serial = ue.cod_usuario_serial
LEFT JOIN empresa emp
	ON emp.cod_empresa_serial = ue.cod_empresa_serial
WHERE u.cod_usuario_serial not in ('999','-1')
GROUP BY u.cod_usuario_serial
