-- =====================================================
-- CONSULTAS AVANZADAS - TALLER POSTGRESQL
-- =====================================================
-- Consultas 11-18: Técnicas avanzadas de SQL
-- =====================================================

-- 11. Los 2 productos más vendidos por categoría
-- Usando subconsulta con ROW_NUMBER() y filtrando ROW_NUMBER <= 2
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
-- Agrupando por mes con DATE_TRUNC, contando compras distintas y sumando ventas
SELECT 
    DATE_TRUNC('month', c.fecha) as mes,
    COUNT(DISTINCT c.id_compra) as num_compras,
    SUM(cp.total) as total_ventas
FROM miscompras.compras c
JOIN miscompras.compras_productos cp USING (id_compra)
GROUP BY DATE_TRUNC('month', c.fecha)
ORDER BY mes;

-- 13. Productos que nunca se han vendido
-- Usando anti-join con NOT EXISTS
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
-- Usando filtro ILIKE y subconsulta correlacionada con EXISTS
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
-- Aplicando operadores aritméticos y ROUND() a un decimal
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
-- Usando operador ~* (case-insensitive) y TRIM() sobre correo electrónico
SELECT 
    id,
    nombre,
    apellidos,
    TRIM(correo_electronico) as correo_limpio
FROM miscompras.clientes
WHERE TRIM(correo_electronico) ~* '@example\.com$'
ORDER BY nombre;

-- 17. Normaliza nombres y apellidos de clientes
-- Usando TRIM() e INITCAP() para capitalizar
SELECT 
    id,
    TRIM(INITCAP(nombre)) as nombre_normalizado,
    TRIM(INITCAP(apellidos)) as apellidos_normalizados,
    TRIM(correo_electronico) as correo_limpio
FROM miscompras.clientes
ORDER BY nombre_normalizado;

-- 18. Productos cuyo id_producto es par
-- Usando operador módulo % en cláusula WHERE
SELECT 
    id_producto,
    nombre,
    id_categoria,
    precio_venta
FROM miscompras.productos
WHERE id_producto % 2 = 0
AND estado = 1
ORDER BY id_producto;
