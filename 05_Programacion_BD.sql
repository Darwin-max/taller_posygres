-- =====================================================
-- PROGRAMACIÓN DE BASE DE DATOS - TALLER POSTGRESQL
-- =====================================================
-- Consultas 23-24: Funciones PL/pgSQL y Triggers
-- =====================================================

-- 23. Función PL/pgSQL para calcular total de compra
-- Recibe p_id_compra y retorna total con COALESCE(SUM(...), 0)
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
-- Descuenta stock mediante función RETURNS TRIGGER usando NEW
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
