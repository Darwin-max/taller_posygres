-- =====================================================
-- OPERACIONES DML - TALLER POSTGRESQL
-- =====================================================
-- Consultas 21-22: Operaciones de manipulación de datos
-- =====================================================

-- 21. UPSERT de un producto referenciado por codigo_barras
-- Usando INSERT ... ON CONFLICT (...) DO UPDATE
INSERT INTO miscompras.productos (nombre, id_categoria, codigo_barras, precio_venta, cantidad_stock, estado)
VALUES ('Café Premium Especial 300g', 1, '7701234567001', 35000.00, 100, 1)
ON CONFLICT (codigo_barras) 
DO UPDATE SET 
    nombre = EXCLUDED.nombre,
    precio_venta = EXCLUDED.precio_venta,
    cantidad_stock = EXCLUDED.cantidad_stock;

-- 22. Recalcula el stock descontando lo vendido
-- Usando UPDATE ... FROM con SELECT, GROUP BY, COALESCE() y GREATEST()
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
