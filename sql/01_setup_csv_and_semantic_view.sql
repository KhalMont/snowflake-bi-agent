USE ROLE ACCOUNTADMIN;
USE WAREHOUSE COMPUTE_WH;

CREATE DATABASE IF NOT EXISTS BI_AGENT_LAB;
USE SCHEMA BI_AGENT_LAB.PUBLIC;

-- 1. Tabla destino para el CSV
CREATE OR REPLACE TABLE VENTAS_CSV (
    FECHA DATE,
    REGION VARCHAR(100),
    CATEGORIA VARCHAR(100),
    INGRESOS FLOAT,
    COSTO FLOAT,
    UNIDADES NUMBER
);

-- 2. Stage interno
CREATE OR REPLACE STAGE CSV_STAGE
    FILE_FORMAT = (
        TYPE = CSV
        FIELD_DELIMITER = ','
        SKIP_HEADER = 1
        FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    );

-- Datos de ejemplo
INSERT INTO VENTAS_CSV VALUES
    ('2026-01-10', 'Norte', 'Software', 4500.00, 1200.00, 15),
    ('2026-01-18', 'Este', 'Servicios', 3200.00, 1100.00, 8),
    ('2026-02-05', 'Norte', 'Hardware', 6100.00, 3400.00, 20),
    ('2026-02-22', 'Sur', 'Software', 5300.00, 1400.00, 18),
    ('2026-03-12', 'Este', 'Hardware', 2900.00, 1750.00, 10),
    ('2026-03-27', 'Sur', 'Servicios', 4800.00, 1500.00, 12);

-- 3. Vista semántica corregida (la fecha va dentro de DIMENSIONS en SQL DDL)
CREATE OR REPLACE SEMANTIC VIEW VENTAS_SEMANTIC_VIEW
    TABLES (
        ventas AS VENTAS_CSV
            PRIMARY KEY (FECHA, REGION, CATEGORIA)
            COMMENT = 'Datos comerciales cargados desde CSV para análisis de BI'
    )
    DIMENSIONS (
        ventas.fecha AS FECHA
            WITH SYNONYMS = ('dia', 'periodo', 'fecha de venta')
            COMMENT = 'Fecha del registro o transacción',
        ventas.region AS REGION
            WITH SYNONYMS = ('zona', 'territorio', 'sucursal')
            COMMENT = 'Región geográfica de la operación',
        ventas.categoria AS CATEGORIA
            WITH SYNONYMS = ('línea', 'producto', 'rubro')
            COMMENT = 'Categoría del producto o servicio'
    )
    METRICS (
        ventas.total_ingresos AS SUM(ventas.INGRESOS)
            COMMENT = 'Suma total de ingresos generados',
        ventas.total_costo AS SUM(ventas.COSTO)
            COMMENT = 'Suma total de costos asociados',
        ventas.utilidad_bruta AS SUM(ventas.INGRESOS) - SUM(ventas.COSTO)
            COMMENT = 'Ganancia bruta calculada como ingresos menos costo',
        ventas.margen_pct AS ((SUM(ventas.INGRESOS) - SUM(ventas.COSTO)) / NULLIF(SUM(ventas.INGRESOS), 0)) * 100
            COMMENT = 'Porcentaje de margen bruto sobre ingresos',
        ventas.total_unidades AS SUM(ventas.UNIDADES)
            COMMENT = 'Cantidad total de unidades vendidas'
    )
    COMMENT = 'Vista semántica de ventas y márgenes para consultas de BI en lenguaje natural';