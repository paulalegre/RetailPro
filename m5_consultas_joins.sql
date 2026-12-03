-- Motor utilizado: MySQL 8.0
-- ============================================================================
-- Pre-entrega 5: Consultas con JOINs para el proyecto
-- Autor: Paula Alegre
-- Descripción: Cruce de tablas sobre Ventas_Tech_DB para armar la vista base
-- de Power BI y responder las preguntas de CRM y Producto.
-- ============================================================================

USE Ventas_Tech_DB;

-- === CONSULTA 1: Vista base del proyecto (INNER JOIN) ===
-- Propósito: juntar en una sola vista cada venta con su cliente, ciudad, producto y categoría para usarla como base en Power BI.
SELECT
    v.id_venta,
    v.fecha_venta,
    c.nombre AS cliente,
    c.ciudad,
    p.nombre_producto AS producto,
    cat.nombre_categoria AS categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM ventas v
INNER JOIN clientes c ON v.id_cliente = c.id_cliente
INNER JOIN productos p ON v.id_producto = p.id_producto
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
-- Hallazgo: las 10 ventas suman $6,444 y Computación concentra el 76.8% ($4,950), sobre todo por la Laptop Pro 15 y el Monitor 4K 27. Las ciudades que más facturan son Buenos Aires ($2,640) y Tucumán ($2,100).

-- === CONSULTA 2: Clientes sin ventas (LEFT JOIN) ===
-- Propósito: ver qué clientes registrados todavía no hicieron ninguna compra, para pasárselos a CRM.
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;
-- Hallazgo: devolvió 0 registros, porque los 5 clientes registrados ya compraron al menos una vez. Para CRM esto significa que no hay clientes inactivos por contactar, así que conviene apuntar a que vuelvan a comprar.

-- === CONSULTA 3: Productos sin ventas (LEFT JOIN) ===
-- Propósito: detectar qué productos del catálogo no tienen ventas cargadas, para que el área de Producto los revise.
SELECT
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio
FROM productos p
LEFT JOIN categorias cat ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas v ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL;
-- Hallazgo: devolvió 0 registros, es decir que los 6 productos del catálogo tuvieron ventas. Para el área de Producto muestra que todo el catálogo está rotando y no hay artículos frenados.

-- === CONSULTA 4: Consolidado por canal (UNION ALL) ===
-- Propósito: comparar lo facturado entre dos canales ('Online' y 'Presencial') usando un corte de fechas como criterio y uniéndolos con UNION ALL para no perder filas repetidas.
SELECT
    canal,
    SUM(total) AS total_canal
FROM (
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Online' AS canal
    FROM ventas
    WHERE fecha_venta <= '2024-03-10'
    UNION ALL
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Presencial' AS canal
    FROM ventas
    WHERE fecha_venta > '2024-03-10'
) AS consolidado
GROUP BY canal;
-- Hallazgo: Online facturó $3,620 (56.2%) y Presencial $2,824 (43.8%), una diferencia de $796 a favor de Online aunque ambos canales tienen 5 ventas cada uno.