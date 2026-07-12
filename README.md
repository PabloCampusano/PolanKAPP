# PolanKAPP - Sistema Analítico y Pipeline ETL

Este repositorio contiene la Prueba de Concepto (PoC) para el sistema de inteligencia de negocios de **PolanKAPP**. El proyecto abarca desde la extracción de datos desde el sistema transaccional de origen hasta la carga en un Data Warehouse bajo un modelo estrella.

## 🚀 Estructura del Proyecto

* **/informe-tecnico**: Contiene la documentación oficial y el informe con las evidencias de funcionamiento.
* **/scripts-sql**: Contiene los scripts DDL utilizados para la creación de las tablas de dimensiones (`DIM_`) y de hechos (`FACT_`) en SQL Server.
* **/codigo-etl**: Contiene el script en Python (`etl_pipeline.py`) encargado de automatizar las fases de Extracción, Transformación y Carga (ETL).
* **/datalake**: Carpetas locales (`bronze`, `silver`, `gold`) que simulan el almacenamiento intermedio de los datos.

## 🛠️ Tecnologías Utilizadas

* **Python 3.x** (Pandas, SQLAlchemy) para el pipeline ETL.
* **MySQL** como base de datos transaccional de origen (ERP/POS simulado).
* **Microsoft SQL Server** como motor del Data Warehouse de destino.
* **draw.io** y **Erwin / Data Modeler** para los diagramas de arquitectura y modelo de datos.

## 👥 Integrantes del Equipo
* Pablo Campusano
* Víctor Vicencio
* Josue Molina