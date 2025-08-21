-- =====================================================
-- OBJETOS DE BASE DE DATOS - TALLER POSTGRESQL
-- =====================================================
-- Consultas 19-20: Creación de vistas y vistas materializadas
-- =====================================================

-- 19. Vista ventas_por_compra
-- Consolidando id_compra, id_cliente, fecha y SUM(total) por compra
CREATE OR REPLACE VIEW miscompras.ventas_por_compra AS
SELECT 
    c.id_compra,
    c.id_cliente,
    cl.nombre || ' ' || cl.apellidos as cliente,
    c.fecha,
    SUM(cp.total) as total_compra
FROM miscompras.compras c
JOIN miscompras.clientes cl USING (id_cliente)
JOIN miscompras.compras_productos cp USING (id_compra)
GROUP BY c.id_compra, c.id_cliente, cl.nombre, cl.apellidos, c.fecha;

-- Consulta a la vista creada
SELECT * FROM miscompras.ventas_por_compra ORDER BY fecha DESC;

-- 20. Vista materializada mensual
-- Agregando ventas por DATE_TRUNC('month', fecha)
CREATE MATERIALIZED VIEW miscompras.mv_ventas_mensuales AS
SELECT 
    DATE_TRUNC('month', c.fecha) as mes,
    COUNT(DISTINCT c.id_compra) as num_compras,
    COUNT(DISTINCT c.id_cliente) as num_clientes,
    SUM(cp.total) as total_ventas,
    AVG(cp.total) as promedio_por_compra
FROM miscompras.compras c
JOIN miscompras.compras_productos cp USING (id_compra)
GROUP BY DATE_TRUNC('month', c.fecha)
ORDER BY mes;

-- Refrescar la vista materializada
REFRESH MATERIALIZED VIEW miscompras.mv_ventas_mensuales;

-- Consulta a la vista materializada
SELECT * FROM miscompras.mv_ventas_mensuales;
