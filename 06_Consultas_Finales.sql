-- =====================================================
-- CONSULTAS FINALES - TALLER POSTGRESQL
-- =====================================================
-- Consultas 25-26: Técnicas finales avanzadas
-- =====================================================

-- 25. Posición por precio de cada producto dentro de su categoría
-- Usando DENSE_RANK() OVER (PARTITION BY ... ORDER BY precio_venta DESC)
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
-- Usando LAG() OVER dentro de CTE que agrega por día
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
