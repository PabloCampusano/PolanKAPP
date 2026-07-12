-- =========================================================
-- SCRIPT DE SIMULACION: BASE DE DATOS DE ORIGEN (MySQL)
-- Este script simula el sistema transaccional (POS/ERP)
-- =========================================================

CREATE DATABASE IF NOT EXISTS polankapp_oltp;
USE polankapp_oltp;

-- 1. Tabla de Ventas (Simula las transacciones del POS / Ecommerce)
CREATE TABLE IF NOT EXISTS ventas_erp (
    id_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT,
    id_producto INT,
    id_sucursal INT,
    fecha DATE,
    cantidad INT,
    precio_unitario DECIMAL(10,2)
);

-- Limpiar datos previos si existen
TRUNCATE TABLE ventas_erp;

-- 2. Insertar Datos de Prueba (Simulacion de 10 transacciones)
INSERT INTO ventas_erp (id_cliente, id_producto, id_sucursal, fecha, cantidad, precio_unitario) VALUES
(1001, 5, 2, '2026-06-01', 1, 250000.00),
(1003, 2, 1, '2026-06-02', 2, 15000.00),
(1002, 7, 3, '2026-06-03', 1, 95000.00),
(1005, 1, 1, '2026-06-03', 1, 450000.00),
(1004, 8, 2, '2026-06-04', 4, 45000.00),
(1001, 10, 3, '2026-06-05', 1, 130000.00),
(1003, 4, 1, '2026-06-05', 2, 110000.00),
(1002, 6, 2, '2026-06-06', 1, 55000.00),
(1005, 3, 3, '2026-06-07', 1, 85000.00),
(1004, 9, 1, '2026-06-08', 2, 180000.00);

-- Verificar datos
SELECT * FROM ventas_erp;
