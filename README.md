# Taller Diseño de Base de Datos - PostgreSQL

## Descripción
Este proyecto contiene la solución completa para el taller de diseño de base de datos en PostgreSQL, incluyendo la estructura DDL, datos DML y 26 consultas SQL avanzadas que demuestran diferentes técnicas y funcionalidades de PostgreSQL.

## Estructura del Proyecto

### Archivos Principales
- **`Data.sql`** - Estructura DDL de la base de datos y datos DML de ejemplo
- **`Consultas_Taller.sql`** - Las 26 consultas SQL solicitadas en el taller
- **`README.md`** - Este archivo con documentación completa

## Configuración de la Base de Datos

### 1. Crear la Base de Datos
```sql
-- Conectar a PostgreSQL y ejecutar:
\i Data.sql
```

### 2. Verificar la Instalación
```sql
-- Verificar que el esquema se creó correctamente
\dt miscompras.*

-- Verificar que las tablas tienen datos
SELECT COUNT(*) FROM miscompras.clientes;
SELECT COUNT(*) FROM miscompras.productos;
SELECT COUNT(*) FROM miscompras.compras;
```

## Consultas del Taller

### Consulta 1: Top 10 Productos por Unidades Vendidas
**Objetivo:** Obtener los 10 productos más vendidos con su ingreso total.
**Técnicas:** JOIN USING, SUM(), GROUP BY, ORDER BY, LIMIT
**Uso:** Análisis de productos más populares para estrategias de inventario.

### Consulta 2: Promedio y Mediana por Compra
**Objetivo:** Calcular estadísticas centrales del valor de las compras.
**Técnicas:** Subconsulta agregada, PERCENTILE_CONT, AVG(), ROUND()
**Uso:** Análisis del comportamiento de gasto de los clientes.

### Consulta 3: Ranking de Gasto por Cliente
**Objetivo:** Clasificar clientes según su gasto total.
**Técnicas:** Funciones de ventana RANK(), concatenación, COUNT DISTINCT
**Uso:** Identificación de clientes VIP para programas de fidelización.

### Consulta 4: Análisis Diario de Ventas
**Objetivo:** Resumen diario de compras, ticket promedio y total.
**Técnicas:** CTE (WITH), conversión fecha::date, agregaciones
**Uso:** Análisis de tendencias diarias y patrones de venta.

### Consulta 5: Búsqueda E-commerce
**Objetivo:** Productos activos con stock que coincidan con búsqueda.
**Técnicas:** Filtros WHERE, comparación numérica, ILIKE case-insensitive
**Uso:** Funcionalidad de búsqueda en tienda online.

### Consulta 6: Formato Monetario
**Objetivo:** Precios formateados como texto monetario.
**Técnicas:** Concatenación (||), TO_CHAR con formato 'FM999G999G999D00'
**Uso:** Presentación de precios en reportes y aplicaciones.

### Consulta 7: Resumen de Canasta con IVA
**Objetivo:** Desglose de compra con subtotal, IVA 19% y total.
**Técnicas:** SUM(), ROUND(), agrupación por compra
**Uso:** Generación de facturas y tickets de compra.

### Consulta 8: Participación de Categorías
**Objetivo:** Porcentaje de participación de cada categoría en ventas.
**Técnicas:** Agregaciones por categoría, ventana sobre total
**Uso:** Análisis de mix de productos y estrategias de categoría.

### Consulta 9: Clasificación de Stock
**Objetivo:** Nivel de stock (CRÍTICO/BAJO/OK) para productos activos.
**Técnicas:** CASE, ordenamiento por stock ascendente
**Uso:** Gestión de inventario y alertas de reposición.

### Consulta 10: Última Compra por Cliente
**Objetivo:** Identificar la compra más reciente de cada cliente.
**Técnicas:** DISTINCT ON, ORDER BY fecha DESC, agregación
**Uso:** Análisis de frecuencia de compra y retención de clientes.

### Consulta 11: Top 2 por Categoría
**Objetivo:** Los 2 productos más vendidos en cada categoría.
**Técnicas:** ROW_NUMBER() OVER, PARTITION BY, filtrado
**Uso:** Estrategias de merchandising por categoría.

### Consulta 12: Ventas Mensuales
**Objetivo:** Resumen mensual de compras y ventas totales.
**Técnicas:** DATE_TRUNC, COUNT DISTINCT, SUM
**Uso:** Reportes ejecutivos y análisis de tendencias.

### Consulta 13: Productos No Vendidos
**Objetivo:** Identificar productos que nunca se han vendido.
**Técnicas:** Anti-join con NOT EXISTS
**Uso:** Gestión de inventario muerto y estrategias de liquidación.

### Consulta 14: Análisis de Comportamiento
**Objetivo:** Clientes que compran café y pan en la misma compra.
**Técnicas:** ILIKE, subconsulta correlacionada con EXISTS
**Uso:** Análisis de patrones de compra y cross-selling.

### Consulta 15: Margen Simulado
**Objetivo:** Calcular margen porcentual simulado de productos.
**Técnicas:** Operadores aritméticos, ROUND()
**Uso:** Análisis de rentabilidad y estrategias de precios.

### Consulta 16: Filtrado por Dominio de Email
**Objetivo:** Clientes con correos de un dominio específico.
**Técnicas:** Expresiones regulares (~*), TRIM()
**Uso:** Segmentación de clientes y marketing por dominio.

### Consulta 17: Normalización de Nombres
**Objetivo:** Formatear nombres y apellidos con capitalización.
**Técnicas:** TRIM(), INITCAP()
**Uso:** Limpieza de datos y presentación estandarizada.

### Consulta 18: Productos con ID Par
**Objetivo:** Seleccionar productos con ID de producto par.
**Técnicas:** Operador módulo (%)
**Uso:** Ejemplos de filtrado matemático y casos especiales.

### Consulta 19: Vista de Ventas por Compra
**Objetivo:** Vista consolidada de ventas por compra.
**Técnicas:** CREATE OR REPLACE VIEW, JOIN USING
**Uso:** Simplificación de consultas frecuentes y reportes.

### Consulta 20: Vista Materializada Mensual
**Objetivo:** Vista materializada para análisis mensual de ventas.
**Técnicas:** CREATE MATERIALIZED VIEW, DATE_TRUNC
**Uso:** Optimización de consultas complejas y reportes ejecutivos.

### Consulta 21: UPSERT de Productos
**Objetivo:** Insertar o actualizar productos por código de barras.
**Técnicas:** INSERT ... ON CONFLICT ... DO UPDATE
**Uso:** Sincronización de catálogos y actualización de productos.

### Consulta 22: Recalculo de Stock
**Objetivo:** Actualizar stock descontando ventas realizadas.
**Técnicas:** UPDATE ... FROM, COALESCE(), GREATEST()
**Uso:** Mantenimiento automático de inventario.

### Consulta 23: Función PL/pgSQL
**Objetivo:** Función para calcular total de una compra.
**Técnicas:** CREATE FUNCTION, COALESCE(), RETURNS NUMERIC
**Uso:** Lógica de negocio reutilizable y encapsulada.

### Consulta 24: Trigger de Stock
**Objetivo:** Trigger que descuenta stock automáticamente.
**Técnicas:** CREATE TRIGGER, función RETURNS TRIGGER, NEW
**Uso:** Automatización de procesos de negocio.

### Consulta 25: Ranking de Precios por Categoría
**Objetivo:** Posición de precio de cada producto en su categoría.
**Técnicas:** DENSE_RANK() OVER, PARTITION BY
**Uso:** Análisis competitivo de precios por categoría.

### Consulta 26: Análisis de Evolución de Gasto
**Objetivo:** Gasto por compra, anterior y delta entre compras.
**Técnicas:** LAG() OVER, CTE, PARTITION BY
**Uso:** Análisis de tendencias de gasto por cliente.

## Ejecución de las Consultas

### Opción 1: Ejecutar Todo el Archivo
```sql
\i Consultas_Taller.sql
```

### Opción 2: Ejecutar Consultas Individuales
```sql
-- Copiar y pegar cada consulta individualmente en psql
```

### Opción 3: Ejecutar desde Aplicación
```bash
# Desde línea de comandos
psql -d nombre_base_datos -f Consultas_Taller.sql
```

## Notas Importantes

### 1. Esquema de Base de Datos
- Todas las consultas asumen que se ejecutan en el esquema `miscompras`
- El `search_path` se establece automáticamente en `Data.sql`

### 2. Dependencias
- Las consultas 19-24 crean objetos de base de datos (vistas, funciones, triggers)
- Ejecutar en el orden correcto para evitar errores de dependencias

### 3. Rendimiento
- Las vistas materializadas (consulta 20) requieren refrescarse manualmente
- Usar `REFRESH MATERIALIZED VIEW` cuando los datos cambien

### 4. Funciones y Triggers
- Las consultas 23-24 crean funciones y triggers que modifican el comportamiento de la BD
- Verificar permisos antes de ejecutar

## Solución de Problemas

### Error: Esquema no existe
```sql
-- Verificar que el esquema se creó
\dn

-- Si no existe, ejecutar Data.sql primero
\i Data.sql
```

### Error: Permisos insuficientes
```sql
-- Verificar usuario actual
SELECT current_user;

-- Conectar como superusuario si es necesario
\c - nombre_superusuario
```

### Error: Función ya existe
```sql
-- Las consultas usan CREATE OR REPLACE, no debería haber problemas
-- Si persiste, eliminar manualmente:
DROP FUNCTION IF EXISTS miscompras.fn_total_compra(INT);
```

## Recursos Adicionales

### Documentación PostgreSQL
- [Funciones de Ventana](https://www.postgresql.org/docs/current/tutorial-window.html)
- [CTE (WITH)](https://www.postgresql.org/docs/current/queries-with.html)
- [PL/pgSQL](https://www.postgresql.org/docs/current/plpgsql.html)

### Próximos Pasos
1. Ejecutar todas las consultas para verificar funcionamiento
2. Modificar parámetros según necesidades específicas
3. Crear índices adicionales para optimizar consultas frecuentes
4. Implementar monitoreo de rendimiento para consultas complejas

---

**Autor:** Taller de Diseño de Base de Datos  
**Fecha:** 2025  
**Versión:** 1.0
