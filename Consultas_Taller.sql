-- =====================================================
-- ARCHIVO MAESTRO - TALLER DISEÑO DE BASE DE DATOS POSTGRESQL
-- =====================================================
-- Este archivo incluye todas las consultas organizadas por categorías
-- Para ejecutar consultas específicas, usar los archivos individuales
-- =====================================================

-- =====================================================
-- CONSULTAS BÁSICAS (1-10)
-- =====================================================
-- Archivo: 01_Consultas_Basicas.sql
-- Técnicas: JOIN USING, SUM(), GROUP BY, ORDER BY, LIMIT, etc.
-- =====================================================

-- 1. Top 10 productos por unidades vendidas e ingreso total
SELECT 
    p.nombre,
    p.id_categoria,
    c.descripcion as categoria,
    SUM(cp.cantidad) as unidades_vendidas,
    SUM(cp.total) as ingreso_total
FROM miscompras.productos p
JOIN miscompras.categorias c USING (id_categoria)
JOIN miscompras.compras_productos cp USING (id_producto)
WHERE p.estado = 1
GROUP BY p.id_producto, p.nombre, p.id_categoria, c.descripcion
ORDER BY unidades_vendidas DESC
LIMIT 10;

-- 2. Total pagado promedio por compra y mediana aproximada
SELECT 
    ROUND(CAST(AVG(total_compra) AS NUMERIC), 2) as promedio_por_compra,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY total_compra) AS NUMERIC), 2) as mediana_por_compra
FROM (
    SELECT 
        c.id_compra,
        SUM(cp.total) as total_compra
    FROM miscompras.compras c
    JOIN miscompras.compras_productos cp USING (id_compra)
    GROUP BY c.id_compra
) as compras_totales;

-- 3. Compras por cliente con gasto total y ranking global
SELECT 
    c.id_cliente,
    c.nombre || ' ' || c.apellidos as cliente_completo,
    COUNT(DISTINCT c.id_compra) as total_compras,
    SUM(cp.total) as gasto_total,
    RANK() OVER (ORDER BY SUM(cp.total) DESC) as ranking_gasto
FROM miscompras.clientes c
JOIN miscompras.compras co USING (id_cliente)
JOIN miscompras.compras_productos cp USING (id_compra)
GROUP BY c.id_cliente, c.nombre, c.apellidos
ORDER BY gasto_total DESC;

-- 4. Número de compras, ticket promedio y total por día
WITH ventas_diarias AS (
    SELECT 
        c.fecha::date as dia,
        COUNT(DISTINCT c.id_compra) as num_compras,
        AVG(total_compra) as ticket_promedio,
        SUM(total_compra) as total_dia
    FROM miscompras.compras c
    JOIN (
        SELECT id_compra, SUM(total) as total_compra
        FROM miscompras.compras_productos
        GROUP BY id_compra
    ) cp USING (id_compra)
    GROUP BY c.fecha::date
)
SELECT 
    dia,
    num_compras,
    ROUND(CAST(ticket_promedio AS NUMERIC), 2) as ticket_promedio,
    total_dia
FROM ventas_diarias
ORDER BY dia;

-- 5. Búsqueda estilo e-commerce de productos activos con stock
SELECT 
    p.nombre,
    c.descripcion as categoria,
    p.precio_venta,
    p.cantidad_stock,
    p.estado
FROM miscompras.productos p
JOIN miscompras.categorias c USING (id_categoria)
WHERE p.estado = 1 
    AND p.cantidad_stock > 0
    AND p.nombre ILIKE 'caf%'
ORDER BY p.nombre;

-- 6. Productos con precio formateado como texto monetario
SELECT 
    p.nombre,
    c.descripcion as categoria,
    '$' || TO_CHAR(p.precio_venta, 'FM999G999G999D00') as precio_formateado
FROM miscompras.productos p
JOIN miscompras.categorias c USING (id_categoria)
WHERE p.estado = 1
ORDER BY p.precio_venta DESC;

-- 7. Resumen de canasta por compra: subtotal, IVA 19% y total
SELECT 
    c.id_compra,
    c.id_cliente,
    c.fecha,
    SUM(cp.total) as subtotal,
    ROUND(CAST(SUM(cp.total) * 0.19 AS NUMERIC), 2) as iva_19,
    ROUND(CAST(SUM(cp.total) * 1.19 AS NUMERIC), 2) as total_con_iva
FROM miscompras.compras c
JOIN miscompras.compras_productos cp USING (id_compra)
GROUP BY c.id_compra, c.id_cliente, c.fecha
ORDER BY c.fecha;

-- 8. Participación (%) de cada categoría en las ventas
SELECT 
    c.descripcion as categoria,
    SUM(cp.total) as ventas_categoria,
    ROUND(
        CAST((SUM(cp.total) / SUM(SUM(cp.total)) OVER ()) * 100 AS NUMERIC), 2
    ) as participacion_porcentual
FROM miscompras.categorias c
JOIN miscompras.productos p USING (id_categoria)
JOIN miscompras.compras_productos cp USING (id_producto)
WHERE c.estado = 1 AND p.estado = 1
GROUP BY c.id_categoria, c.descripcion
ORDER BY ventas_categoria DESC;

-- 9. Clasificación del nivel de stock de productos activos
SELECT 
    p.nombre,
    c.descripcion as categoria,
    p.cantidad_stock,
    CASE 
        WHEN p.cantidad_stock <= 50 THEN 'CRÍTICO'
        WHEN p.cantidad_stock <= 200 THEN 'BAJO'
        ELSE 'OK'
    END as nivel_stock
FROM miscompras.productos p
JOIN miscompras.categorias c USING (id_categoria)
WHERE p.estado = 1
ORDER BY p.cantidad_stock ASC;

-- 10. Última compra por cliente
SELECT DISTINCT ON (c.id_cliente)
    c.id_cliente,
    cl.nombre || ' ' || cl.apellidos as cliente,
    c.fecha as ultima_compra,
    SUM(cp.total) as total_ultima_compra
FROM miscompras.compras c
JOIN miscompras.clientes cl USING (id_cliente)
JOIN miscompras.compras_productos cp USING (id_compra)
GROUP BY c.id_cliente, cl.nombre, cl.apellidos, c.fecha
ORDER BY c.id_cliente, c.fecha DESC;

-- =====================================================
-- CONSULTAS AVANZADAS (11-18)
-- =====================================================
-- Archivo: 02_Consultas_Avanzadas.sql
-- Técnicas: ROW_NUMBER, NOT EXISTS, EXISTS, expresiones regulares, etc.
-- =====================================================

-- 11. Los 2 productos más vendidos por categoría
SELECT 
    categoria,
    nombre_producto,
    unidades_vendidas,
    ranking_categoria
FROM (
    SELECT 
        c.descripcion as categoria,
        p.nombre as nombre_producto,
        SUM(cp.cantidad) as unidades_vendidas,
        ROW_NUMBER() OVER (
            PARTITION BY c.id_categoria 
            ORDER BY SUM(cp.cantidad) DESC
        ) as ranking_categoria
    FROM miscompras.categorias c
    JOIN miscompras.productos p USING (id_categoria)
    JOIN miscompras.compras_productos cp USING (id_producto)
    WHERE c.estado = 1 AND p.estado = 1
    GROUP BY c.id_categoria, c.descripcion, p.id_producto, p.nombre
) ranked_products
WHERE ranking_categoria <= 2
ORDER BY categoria, ranking_categoria;

-- 12. Ventas mensuales
SELECT 
    DATE_TRUNC('month', c.fecha) as mes,
    COUNT(DISTINCT c.id_compra) as num_compras,
    SUM(cp.total) as total_ventas
FROM miscompras.compras c
JOIN miscompras.compras_productos cp USING (id_compra)
GROUP BY DATE_TRUNC('month', c.fecha)
ORDER BY mes;

-- 13. Productos que nunca se han vendido
SELECT 
    p.id_producto,
    p.nombre,
    c.descripcion as categoria,
    p.precio_venta,
    p.cantidad_stock
FROM miscompras.productos p
JOIN miscompras.categorias c USING (id_categoria)
WHERE NOT EXISTS (
    SELECT 1
    FROM miscompras.compras_productos cp
    WHERE cp.id_producto = p.id_producto
)
AND p.estado = 1
ORDER BY p.nombre;

-- 14. Clientes que compran "café" y también "pan" en la misma compra
SELECT DISTINCT
    c.id_cliente,
    cl.nombre || ' ' || cl.apellidos as cliente,
    c.fecha,
    c.id_compra
FROM miscompras.compras c
JOIN miscompras.clientes cl USING (id_cliente)
JOIN miscompras.compras_productos cp1 USING (id_compra)
JOIN miscompras.productos p1 USING (id_producto)
WHERE p1.nombre ILIKE '%café%'
AND EXISTS (
    SELECT 1
    FROM miscompras.compras_productos cp2
    JOIN miscompras.productos p2 USING (id_producto)
    WHERE cp2.id_compra = c.id_compra
    AND p2.nombre ILIKE '%pan%'
)
ORDER BY c.fecha;

-- 15. Margen porcentual "simulado" de productos
SELECT 
    p.nombre,
    p.precio_venta,
    ROUND(
        CAST(((p.precio_venta * 0.7) / p.precio_venta) * 100 AS NUMERIC), 1
    ) as margen_porcentual_simulado
FROM miscompras.productos p
WHERE p.estado = 1
ORDER BY margen_porcentual_simulado DESC;

-- 16. Filtra clientes de un dominio dado usando expresiones regulares
SELECT 
    id,
    nombre,
    apellidos,
    TRIM(correo_electronico) as correo_limpio
FROM miscompras.clientes
WHERE TRIM(correo_electronico) ~* '@example\.com$'
ORDER BY nombre;

-- 17. Normaliza nombres y apellidos de clientes
SELECT 
    id,
    TRIM(INITCAP(nombre)) as nombre_normalizado,
    TRIM(INITCAP(apellidos)) as apellidos_normalizados,
    TRIM(correo_electronico) as correo_limpio
FROM miscompras.clientes
ORDER BY nombre_normalizado;

-- 18. Productos cuyo id_producto es par
SELECT 
    id_producto,
    nombre,
    id_categoria,
    precio_venta
FROM miscompras.productos
WHERE id_producto % 2 = 0
AND estado = 1
ORDER BY id_producto;

-- =====================================================
-- OBJETOS DE BASE DE DATOS (19-20)
-- =====================================================
-- Archivo: 03_Objetos_Base_Datos.sql
-- Técnicas: CREATE VIEW, CREATE MATERIALIZED VIEW
-- =====================================================

-- 19. Vista ventas_por_compra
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

-- =====================================================
-- OPERACIONES DML (21-22)
-- =====================================================
-- Archivo: 04_Operaciones_DML.sql
-- Técnicas: UPSERT, UPDATE FROM
-- =====================================================

-- 21. UPSERT de un producto referenciado por codigo_barras
INSERT INTO miscompras.productos (nombre, id_categoria, codigo_barras, precio_venta, cantidad_stock, estado)
VALUES ('Café Premium Especial 300g', 1, '7701234567001', 35000.00, 100, 1)
ON CONFLICT (codigo_barras) 
DO UPDATE SET 
    nombre = EXCLUDED.nombre,
    precio_venta = EXCLUDED.precio_venta,
    cantidad_stock = EXCLUDED.cantidad_stock;

-- 22. Recalcula el stock descontando lo vendido
UPDATE miscompras.productos p
SET cantidad_stock = GREATEST(
    COALESCE(p.cantidad_stock, 0) - COALESCE(ventas.cantidad_vendida, 0), 
    0
)
FROM (
    SELECT 
        id_producto,
        SUM(cantidad) as cantidad_vendida
    FROM miscompras.compras_productos
    GROUP BY id_producto
) ventas
WHERE p.id_producto = ventas.id_producto;

-- =====================================================
-- PROGRAMACIÓN DE BASE DE DATOS (23-24)
-- =====================================================
-- Archivo: 05_Programacion_BD.sql
-- Técnicas: Funciones PL/pgSQL, Triggers
-- =====================================================

-- 23. Función PL/pgSQL para calcular total de compra
CREATE OR REPLACE FUNCTION miscompras.fn_total_compra(p_id_compra INT)
RETURNS NUMERIC(16,2) AS $$
DECLARE
    v_total NUMERIC(16,2);
BEGIN
    SELECT COALESCE(SUM(total), 0)
    INTO v_total
    FROM miscompras.compras_productos
    WHERE id_compra = p_id_compra;
    
    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

-- Ejemplo de uso de la función
SELECT miscompras.fn_total_compra(1) as total_compra_1;

-- 24. Trigger AFTER INSERT sobre compras_productos
CREATE OR REPLACE FUNCTION miscompras.fn_descontar_stock()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE miscompras.productos 
    SET cantidad_stock = GREATEST(cantidad_stock - NEW.cantidad, 0)
    WHERE id_producto = NEW.id_producto;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Crear el trigger
CREATE TRIGGER tr_descontar_stock
    AFTER INSERT ON miscompras.compras_productos
    FOR EACH ROW
    EXECUTE FUNCTION miscompras.fn_descontar_stock();

-- =====================================================
-- CONSULTAS FINALES (25-26)
-- =====================================================
-- Archivo: 06_Consultas_Finales.sql
-- Técnicas: DENSE_RANK, LAG, CTE avanzados
-- =====================================================

-- 25. Posición por precio de cada producto dentro de su categoría
SELECT 
    p.nombre,
    c.descripcion as categoria,
    p.precio_venta,
    DENSE_RANK() OVER (
        PARTITION BY p.id_categoria 
        ORDER BY p.precio_venta DESC
    ) as posicion_por_precio
FROM miscompras.productos p
JOIN miscompras.categorias c USING (id_categoria)
WHERE p.estado = 1
ORDER BY c.descripcion, posicion_por_precio;

-- 26. Gasto por compra, gasto anterior y delta entre compras por cliente
WITH gastos_diarios AS (
    SELECT 
        c.id_cliente,
        cl.nombre || ' ' || cl.apellidos as cliente,
        c.fecha::date as dia,
        SUM(cp.total) as gasto_dia
    FROM miscompras.compras c
    JOIN miscompras.clientes cl USING (id_cliente)
    JOIN miscompras.compras_productos cp USING (id_compra)
    GROUP BY c.id_cliente, cl.nombre, cl.apellidos, c.fecha::date
),
gastos_con_lag AS (
    SELECT 
        id_cliente,
        cliente,
        dia,
        gasto_dia,
        LAG(gasto_dia) OVER (
            PARTITION BY id_cliente 
            ORDER BY dia
        ) as gasto_anterior,
        gasto_dia - LAG(gasto_dia) OVER (
            PARTITION BY id_cliente 
            ORDER BY dia
        ) as delta_gasto
    FROM gastos_diarios
)
SELECT 
    cliente,
    dia,
    gasto_dia,
    gasto_anterior,
    delta_gasto
FROM gastos_con_lag
WHERE gasto_anterior IS NOT NULL
ORDER BY id_cliente, dia;

-- =====================================================
-- FIN DEL ARCHIVO MAESTRO
-- =====================================================
-- Se han ejecutado las 26 consultas del taller
-- Para consultas específicas, usar los archivos individuales
-- =====================================================
