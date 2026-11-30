import streamlit as st
import pandas as pd
from snowflake.snowpark.context import get_active_session

# Configuración general de la página
st.set_page_config(page_title="BI CSV Agent Dashboard", layout="wide")
session = get_active_session()

st.title("BI Executive Dashboard — Snowflake + CSV Agent")
st.caption("Visualización de métricas clave y análisis asistido por IA")

# 1. Consultar los datos de la tabla cargada desde el CSV
query = """
    SELECT
        FECHA,
        REGION,
        CATEGORIA,
        INGRESOS,
        COSTO,
        (INGRESOS - COSTO) AS UTILIDAD,
        UNIDADES
    FROM BI_AGENT_LAB.PUBLIC.VENTAS_CSV
"""
df = session.sql(query).to_pandas()

# Validación por si la tabla está vacía
if df.empty:
    st.warning("La tabla VENTAS_CSV no tiene registros todavía. Carga tu CSV primero.")
    st.stop()

# Asegurar que FECHA sea tipo fecha para ordenar y graficar bien
df["FECHA"] = pd.to_datetime(df["FECHA"])

# 2. Filtros en la barra lateral izquierda
st.sidebar.header("Filtros de análisis")
regiones = ["Todas"] + sorted(df["REGION"].dropna().unique().tolist())
categorias = ["Todas"] + sorted(df["CATEGORIA"].dropna().unique().tolist())

sel_region = st.sidebar.selectbox("Región", regiones)
sel_cat = st.sidebar.selectbox("Categoría", categorias)

# Aplicar filtros seleccionados
filtered = df.copy()
if sel_region != "Todas":
    filtered = filtered[filtered["REGION"] == sel_region]
if sel_cat != "Todas":
    filtered = filtered[filtered["CATEGORIA"] == sel_cat]

if filtered.empty:
    st.info("No hay datos para esa combinación de filtros.")
    st.stop()

# 3. Calcular y mostrar los 4 KPIs principales
total_ing = filtered["INGRESOS"].sum()
total_cost = filtered["COSTO"].sum()
total_util = filtered["UTILIDAD"].sum()
margen = (total_util / total_ing * 100) if total_ing != 0 else 0.0

c1, c2, c3, c4 = st.columns(4)
c1.metric("Ingresos Totales", f"${total_ing:,.2f}")
c2.metric("Costos Totales", f"${total_cost:,.2f}")
c3.metric("Utilidad Bruta", f"${total_util:,.2f}")
c4.metric("Margen Bruto", f"{margen:.1f}%")

st.divider()

# 4. Gráficos lado a lado
col_left, col_right = st.columns(2)

with col_left:
    st.subheader("Ingresos y Utilidad por Región")
    by_region = (
        filtered.groupby("REGION", as_index=False)[["INGRESOS", "UTILIDAD"]]
        .sum()
        .sort_values("INGRESOS", ascending=False)
    )
    st.bar_chart(by_region.set_index("REGION"))

with col_right:
    st.subheader("Evolución de Ingresos en el Tiempo")
    by_date = (
        filtered.groupby("FECHA", as_index=False)["INGRESOS"]
        .sum()
        .sort_values("FECHA")
    )
    st.line_chart(by_date.set_index("FECHA"))

# 5. Tabla resumen por categoría
st.subheader("Detalle por Categoría")
by_cat = (
    filtered.groupby("CATEGORIA", as_index=False)
    .agg(
        Ingresos=("INGRESOS", "sum"),
        Costos=("COSTO", "sum"),
        Utilidad=("UTILIDAD", "sum"),
        Unidades=("UNIDADES", "sum"),
    )
    .sort_values("Ingresos", ascending=False)
)
st.dataframe(by_cat, use_container_width=True)

# 6. Interpretación automática de BI
st.subheader("Interpretación Automática de BI")
top_region = by_region.iloc[0]
top_cat = by_cat.iloc[0]
st.info(
    f"Con el filtro actual, la región con mayores ingresos es **{top_region['REGION']}** "
    f"(**${top_region['INGRESOS']:,.2f}** en ingresos y **${top_region['UTILIDAD']:,.2f}** de utilidad), "
    f"y la categoría líder es **{top_cat['CATEGORIA']}** con **${top_cat['Ingresos']:,.2f}**."
)