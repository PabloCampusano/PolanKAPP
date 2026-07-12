-- =========================================================
-- SCRIPT DE SIMULACION: DATA WAREHOUSE (SQL Server / MySQL)
-- Este script crea el Esquema Estrella e inserta datos 
-- simulados (resultado del ETL) para sacar capturas rapidas.
-- =========================================================

-- NOTA: Si usas SQL Server, descomenta estas dos lineas:
-- CREATE DATABASE PolanKAPP_DWH;
-- USE PolanKAPP_DWH;

-- ==========================================
-- 1. CREACION DE TABLAS (DDL)
-- ==========================================

-- Tabla Dimension: Cliente
CREATE TABLE DIM_CLIENTE (
    key_cliente INT PRIMARY KEY,      -- Llave Subrogada (Generada en ETL)
    id_cliente_origen INT,            -- ID del sistema origen (CRM)
    nombre_completo VARCHAR(150),
    ciudad VARCHAR(100),
    region VARCHAR(100),
    canal_preferido VARCHAR(50)
);

-- Tabla Dimension: Producto
CREATE TABLE DIM_PRODUCTO (
    key_producto INT PRIMARY KEY,
    id_producto_origen INT,
    nombre_producto VARCHAR(150),
    categoria VARCHAR(100),
    proveedor VARCHAR(100)
);

-- Tabla Dimension: Sucursal
CREATE TABLE DIM_SUCURSAL (
    key_sucursal INT PRIMARY KEY,
    nombre_sucursal VARCHAR(100)
);

-- Tabla Dimension: Fecha
CREATE TABLE DIM_FECHA (
    key_fecha INT PRIMARY KEY,       -- Formato YYYYMMDD
    fecha_completa DATE,
    dia INT,
    mes INT,
    anio INT
);

-- Tabla de Hechos: Ventas
CREATE TABLE FACT_VENTAS (
    key_cliente INT,
    key_producto INT,
    key_fecha INT,
    key_sucursal INT,
    cantidad INT,
    precio_unitario DECIMAL(10,2),
    monto_total DECIMAL(12,2),
    
    FOREIGN KEY (key_cliente) REFERENCES DIM_CLIENTE(key_cliente),
    FOREIGN KEY (key_producto) REFERENCES DIM_PRODUCTO(key_producto),
    FOREIGN KEY (key_fecha) REFERENCES DIM_FECHA(key_fecha),
    FOREIGN KEY (key_sucursal) REFERENCES DIM_SUCURSAL(key_sucursal)
);

-- Tabla de Hechos: Inventario Snapshot
CREATE TABLE FACT_INVENTARIO (
    key_producto INT,
    key_fecha INT,
    key_sucursal INT,
    stock_disponible INT,
    
    FOREIGN KEY (key_producto) REFERENCES DIM_PRODUCTO(key_producto),
    FOREIGN KEY (key_fecha) REFERENCES DIM_FECHA(key_fecha),
    FOREIGN KEY (key_sucursal) REFERENCES DIM_SUCURSAL(key_sucursal)
);

-- ==========================================
-- 2. INSERCION DE DATOS DE PRUEBA (SIMULANDO SALIDA DEL ETL)
-- ==========================================

-- Llenar Dimensiones
INSERT INTO DIM_CLIENTE (key_cliente, id_cliente_origen, nombre_completo, ciudad, region, canal_preferido) VALUES
(1, 1001, 'Juan Gonzalez', 'Santiago', 'Metropolitana', 'Online'),
(2, 1002, 'Maria Rodriguez', 'Valparaiso', 'Valparaiso', 'Tienda Fisica'),
(3, 1003, 'Pedro Lopez', 'Concepcion', 'Biobio', 'App Movil'),
(4, 1004, 'Ana Martinez', 'Maipu', 'Metropolitana', 'Telefono'),
(5, 1005, 'Carlos Garcia', 'Providencia', 'Metropolitana', 'Online');

INSERT INTO DIM_PRODUCTO (key_producto, id_producto_origen, nombre_producto, categoria, proveedor) VALUES
(1, 1, 'Laptop HP Pavilion', 'Computadores', 'HP'),
(2, 2, 'Mouse Inalambrico Logitech', 'Perifericos', 'Logitech'),
(3, 3, 'Teclado Mecanico Corsair', 'Perifericos', 'Corsair'),
(4, 4, 'Monitor LG 24 Pulgadas', 'Monitores', 'LG'),
(5, 5, 'Auriculares Sony WH-1000XM4', 'Audio', 'Sony');

INSERT INTO DIM_SUCURSAL (key_sucursal, nombre_sucursal) VALUES
(1, 'Sucursal Santiago Centro'),
(2, 'Sucursal Providencia'),
(3, 'Sucursal Maipu');

INSERT INTO DIM_FECHA (key_fecha, fecha_completa, dia, mes, anio) VALUES
(20260601, '2026-06-01', 1, 6, 2026),
(20260602, '2026-06-02', 2, 6, 2026),
(20260603, '2026-06-03', 3, 6, 2026),
(20260604, '2026-06-04', 4, 6, 2026),
(20260605, '2026-06-05', 5, 6, 2026);

-- Llenar Hechos
INSERT INTO FACT_VENTAS (key_cliente, key_producto, key_fecha, key_sucursal, cantidad, precio_unitario, monto_total) VALUES
(1, 5, 20260601, 2, 1, 250000.00, 250000.00),
(3, 2, 20260602, 1, 2, 15000.00, 30000.00),
(2, 4, 20260603, 3, 1, 110000.00, 110000.00),
(5, 1, 20260603, 1, 1, 450000.00, 450000.00),
(4, 3, 20260604, 2, 2, 85000.00, 170000.00);

INSERT INTO FACT_INVENTARIO (key_producto, key_fecha, key_sucursal, stock_disponible) VALUES
(1, 20260605, 1, 12),
(2, 20260605, 1, 45),
(5, 20260605, 2, 8);

-- ==========================================
-- 3. CONSULTAS ANALITICAS PARA LAS CAPTURAS
-- ==========================================

-- Captura A: Ventas totales por sucursal
SELECT s.nombre_sucursal, SUM(v.monto_total) AS Ventas_Totales
FROM FACT_VENTAS v
JOIN DIM_SUCURSAL s ON v.key_sucursal = s.key_sucursal
GROUP BY s.nombre_sucursal;

-- Captura B: Top 3 Productos mas vendidos
SELECT p.nombre_producto, SUM(v.cantidad) AS Unidades_Vendidas
FROM FACT_VENTAS v
JOIN DIM_PRODUCTO p ON v.key_producto = p.key_producto
GROUP BY p.nombre_producto
ORDER BY Unidades_Vendidas DESC
LIMIT 3; 
-- (Si usas SQL Server cambia 'LIMIT 3' por 'SELECT TOP 3 p.nombre_producto...')

-- Captura C: Stock actual por sucursal
SELECT s.nombre_sucursal, p.nombre_producto, i.stock_disponible
FROM FACT_INVENTARIO i
JOIN DIM_PRODUCTO p ON i.key_producto = p.key_producto
JOIN DIM_SUCURSAL s ON i.key_sucursal = s.key_sucursal
WHERE i.key_fecha = 20260605;
