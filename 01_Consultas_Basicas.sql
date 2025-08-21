-- =====================================================
-- CONSULTAS BÁSICAS - TALLER POSTGRESQL
-- =====================================================
-- Consultas 1-10: Operaciones fundamentales de SQL
-- =====================================================

-- 1. Top 10 productos por unidades vendidas e ingreso total
-- Usando JOIN ... USING, SUM(), GROUP BY, ORDER BY y LIMIT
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
-- Usando subconsulta agregada y PERCENTILE_CONT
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
-- Usando funciones de ventana RANK(), concatenación y COUNT DISTINCT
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
-- Usando CTE (WITH), conversión fecha::date y agregaciones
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
-- Usando filtros WHERE, comparación numérica e ILIKE case-insensitive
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
-- Usando concatenación (||) y TO_CHAR con formato monetario
SELECT 
    p.nombre,
    c.descripcion as categoria,
    '$' || TO_CHAR(p.precio_venta, 'FM999G999G999D00') as precio_formateado
FROM miscompras.productos p
JOIN miscompras.categorias c USING (id_categoria)
WHERE p.estado = 1
ORDER BY p.precio_venta DESC;

-- 7. Resumen de canasta por compra: subtotal, IVA 19% y total
-- Usando SUM() y ROUND() agrupado por compra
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
-- Usando agregaciones por categoría y ventana sobre el total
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
-- Usando CASE sobre cantidad_stock y ordenando por stock ascendente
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
-- Usando DISTINCT ON con ORDER BY fecha DESC y agregación del total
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
