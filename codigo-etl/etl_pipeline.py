import pandas as pd
import json
import os
from sqlalchemy import create_engine

# ==============================================================================
# CONFIGURACION DE CREDENCIALES Y CONEXIONES
# ==============================================================================

# Credenciales MySQL
MYSQL_USER = 'root'
MYSQL_PASS = 'root'
MYSQL_HOST = 'localhost'
MYSQL_DB   = 'polankapp_oltp'
mysql_connection_string = f'mysql+pymysql://{MYSQL_USER}:{MYSQL_PASS}@{MYSQL_HOST}/{MYSQL_DB}'

# Credenciales SQL Server (Ojo con la r antes de las comillas)
SQLSERVER_NAME = r'DESKTOP-SDFFAS0\MSSQLSERVER01'
SQLSERVER_DB   = 'PolanKAPP_DWH'
sqlserver_connection_string = f'mssql+pyodbc://@{SQLSERVER_NAME}/{SQLSERVER_DB}?driver=ODBC+Driver+17+for+SQL+Server&Trusted_Connection=yes'

# OBLIGAMOS AL SCRIPT A BUSCAR EN SU PROPIA CARPETA
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
PATH_JSON_CLIENTES = os.path.join(BASE_DIR, 'clientes_crm.json')
PATH_CSV_INVENTARIO = os.path.join(BASE_DIR, 'inventario.csv')

# ==============================================================================
# FASE 1: EXTRACCION (EXTRACT)
# ==============================================================================
print("--- INICIANDO FASE DE EXTRACCION ---")

# 1. Extraer desde API/JSON (CRM)
print(f"1. Extrayendo Clientes desde JSON (Ruta: {PATH_JSON_CLIENTES})...")
try:
    with open(PATH_JSON_CLIENTES, 'r', encoding='utf-8') as f:
        data_clientes = json.load(f)
    df_clientes = pd.DataFrame(data_clientes)
    print(f"   Exito: {len(df_clientes)} clientes extraidos.")
except Exception as e:
    print(f"   [!] Error fatal leyendo JSON: {e}")
    raise SystemExit("Deteniendo el script porque falló la carga del JSON.")

# 2. Extraer desde CSV (Inventario)
print(f"2. Extrayendo Inventario desde CSV (Ruta: {PATH_CSV_INVENTARIO})...")
try:
    df_inventario = pd.read_csv(PATH_CSV_INVENTARIO)
    print(f"   Exito: {len(df_inventario)} productos extraidos.")
except Exception as e:
    print(f"   [!] Error fatal leyendo CSV: {e}")
    raise SystemExit("Deteniendo el script porque falló la carga del CSV.")

# 3. Extraer desde Base de Datos MySQL (Ventas POS)
print("3. Extrayendo Ventas desde MySQL...")
try:
    engine_mysql = create_engine(mysql_connection_string)
    df_ventas = pd.read_sql('SELECT * FROM ventas_erp', engine_mysql)
    print(f"   Exito: {len(df_ventas)} ventas extraidas.")
except Exception as e:
    print(f"   [!] Error conectando a MySQL: {e}")
    raise SystemExit("Deteniendo el script porque falló la carga de MySQL.")


# ==============================================================================
# FASE 2: TRANSFORMACION (TRANSFORM)
# ==============================================================================
print("\n--- INICIANDO FASE DE TRANSFORMACION ---")

# Transformar Clientes
print("Transformando tabla de Clientes...")
df_clientes['nombre_completo'] = df_clientes['nombre'] + ' ' + df_clientes['apellido']
df_dim_cliente = df_clientes[['id', 'nombre_completo', 'ciudad', 'region', 'canal_preferido']].copy()
df_dim_cliente.rename(columns={'id': 'id_cliente_origen'}, inplace=True)
df_dim_cliente['key_cliente'] = range(1, len(df_dim_cliente) + 1)

# Transformar Productos
print("Transformando tabla de Productos...")
df_dim_producto = df_inventario[['id_producto', 'nombre_producto', 'categoria', 'proveedor']].copy()
df_dim_producto.rename(columns={'id_producto': 'id_producto_origen'}, inplace=True)
df_dim_producto['key_producto'] = range(1, len(df_dim_producto) + 1) 

# Transformar Ventas (Hechos)
print("Transformando tabla de Ventas...")
df_ventas['monto_total'] = df_ventas['cantidad'] * df_ventas['precio_unitario']

# JOIN
df_fact_ventas = df_ventas.merge(df_dim_cliente, left_on='id_cliente', right_on='id_cliente_origen', how='left')
df_fact_ventas = df_fact_ventas.merge(df_dim_producto, left_on='id_producto', right_on='id_producto_origen', how='left')

# Limpiar columnas
df_fact_ventas = df_fact_ventas[['key_cliente', 'key_producto', 'id_sucursal', 'fecha', 'cantidad', 'precio_unitario', 'monto_total']]
df_fact_ventas.rename(columns={'id_sucursal': 'key_sucursal'}, inplace=True)

# Llave de fecha YYYYMMDD
df_fact_ventas['fecha'] = pd.to_datetime(df_fact_ventas['fecha'])
df_fact_ventas['key_fecha'] = df_fact_ventas['fecha'].dt.strftime('%Y%m%d').astype(int)

df_fact_ventas = df_fact_ventas[['key_cliente', 'key_producto', 'key_fecha', 'key_sucursal', 'cantidad', 'precio_unitario', 'monto_total']]

print("Transformaciones completadas.")
print("Muestra de Fact Ventas listas:")
print(df_fact_ventas.head(3))


# ==============================================================================
# DATA LAKE (GUARDADO EN PARQUET/CSV)
# ==============================================================================
print("\n--- GUARDANDO EN DATA LAKE LOCAL ---")
dir_bronze = os.path.join(BASE_DIR, 'datalake', 'bronze')
dir_silver = os.path.join(BASE_DIR, 'datalake', 'silver')
dir_gold = os.path.join(BASE_DIR, 'datalake', 'gold')

os.makedirs(dir_bronze, exist_ok=True)
os.makedirs(dir_silver, exist_ok=True)
os.makedirs(dir_gold, exist_ok=True)

df_ventas.to_csv(os.path.join(dir_bronze, 'ventas_raw.csv'), index=False)
df_dim_cliente.to_parquet(os.path.join(dir_gold, 'dim_cliente.parquet'), index=False)
df_fact_ventas.to_parquet(os.path.join(dir_gold, 'fact_ventas.parquet'), index=False)
print("Guardado en carpetas locales de datalake exitoso.")


# ==============================================================================
# FASE 3: CARGA AL DWH (LOAD)
# ==============================================================================
print("\n--- INICIANDO FASE DE CARGA A SQL SERVER (DWH) ---")

try:
    engine_sqlserver = create_engine(sqlserver_connection_string)
    
    # Cargar a SQL Server
    print("Cargando DIM_CLIENTE...")
    df_dim_cliente.to_sql('DIM_CLIENTE', engine_sqlserver, if_exists='append', index=False)
    
    print("Cargando DIM_PRODUCTO...")
    df_dim_producto.to_sql('DIM_PRODUCTO', engine_sqlserver, if_exists='append', index=False)
    
    print("Cargando FACT_VENTAS...")
    df_fact_ventas.to_sql('FACT_VENTAS', engine_sqlserver, if_exists='append', index=False)
    
    print("✅ PROCESO ETL COMPLETADO Y CARGADO EN SQL SERVER EXITOSAMENTE.")

except Exception as e:
    print(f"\n[!] Error conectando a SQL Server: {e}")
    print("[!] Asegurate de haber configurado las credenciales y tener la base de datos PolanKAPP_DWH creada en SQL Server.")
