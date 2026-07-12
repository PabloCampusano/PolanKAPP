
CREATE TABLE DIM_PRODUCTO
(
	key_producto         INTEGER NOT NULL,
	id_producto_origen   VARCHAR(50) NULL,
	nombre_producto      VARCHAR(200) NULL,
	categoria            VARCHAR(100) NULL,
	proveedor            VARCHAR(150) NULL,
	PRIMARY KEY (key_producto)
);



CREATE TABLE DIM_FECHA
(
	key_fecha            INTEGER NOT NULL,
	fecha_completa       DATE NULL,
	dia                  TINYINT NULL,
	mes                  TINYINT NULL,
	PRIMARY KEY (key_fecha)
);



CREATE TABLE DIM_SUCURSAL
(
	key_sucursal         INTEGER NOT NULL,
	nombre_sucursal      VARCHAR(150) NULL,
	PRIMARY KEY (key_sucursal)
);



CREATE TABLE FACT_INVENTARIO
(
	stock_disponible     INTEGER NULL,
	key_producto         INTEGER NOT NULL,
	key_fecha            INTEGER NOT NULL,
	key_sucursal         INTEGER NOT NULL,
	PRIMARY KEY (key_producto,key_fecha,key_sucursal),
	FOREIGN KEY R_5 (key_producto) REFERENCES DIM_PRODUCTO (key_producto),
	FOREIGN KEY R_6 (key_fecha) REFERENCES DIM_FECHA (key_fecha),
	FOREIGN KEY R_7 (key_sucursal) REFERENCES DIM_SUCURSAL (key_sucursal)
);



CREATE TABLE DIM_CLIENTE
(
	key_cliente          INTEGER NOT NULL,
	id_cliente_origen    VARCHAR(50) NULL,
	nombre_completo      VARCHAR(200) NULL,
	ciudad               VARCHAR(100) NULL,
	region               VARCHAR(100) NULL,
	canal_preferido      VARCHAR(50) NULL,
	PRIMARY KEY (key_cliente)
);



CREATE TABLE FACT_VENTAS
(
	cantidad             INTEGER NULL,
	precio_unitario      DECIMAL(18,2) NULL,
	monto_total          DECIMAL(18,2) NULL,
	key_producto         INTEGER NOT NULL,
	key_cliente          INTEGER NOT NULL,
	key_fecha            INTEGER NOT NULL,
	key_sucursal         INTEGER NOT NULL,
	PRIMARY KEY (key_producto,key_cliente,key_fecha,key_sucursal),
	FOREIGN KEY R_1 (key_producto) REFERENCES DIM_PRODUCTO (key_producto),
	FOREIGN KEY R_2 (key_cliente) REFERENCES DIM_CLIENTE (key_cliente),
	FOREIGN KEY R_3 (key_fecha) REFERENCES DIM_FECHA (key_fecha),
	FOREIGN KEY R_4 (key_sucursal) REFERENCES DIM_SUCURSAL (key_sucursal)
);


