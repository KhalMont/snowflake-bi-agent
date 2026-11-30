USE DATABASE BI_AGENT_LAB;
USE SCHEMA PUBLIC;

CREATE OR REPLACE AGENT BI_CSV_ANALYST_AGENT
    COMMENT = 'Agente de BI para analizar CSV y entregar insights ejecutivos'
    PROFILE = '{"display_name": "Agente BI CSV", "color": "#1E3A8A"}'
    FROM SPECIFICATION $$
    models:
      orchestration: auto

    instructions:
      system: "Eres un analista de Business Intelligence senior. Analiza métricas financieras y operativas con claridad, detecta anomalías, compara regiones y categorías, y resume hallazgos accionables en español."
      orchestration: "Usa la herramienta de análisis de datos sobre VENTAS_SEMANTIC_VIEW para responder preguntas de ingresos, costos, márgenes, unidades y tendencias temporales. Si el usuario no especifica fechas, revisa el rango disponible en los datos."
      response: "Responde en español con un resumen ejecutivo breve, cifras clave formateadas, comparación entre segmentos y 2 o 3 recomendaciones prácticas de negocio."

    tools:
      - tool_spec:
          type: "cortex_analyst_text_to_sql"
          name: "ventas_analyst"
          description: "Convierte preguntas de negocio en SQL sobre la vista semántica de ventas."

    tool_resources:
      ventas_analyst:
        semantic_view: "BI_AGENT_LAB.PUBLIC.VENTAS_SEMANTIC_VIEW"
        execution_environment:
          type: "warehouse"
          warehouse: "COMPUTE_WH"
    $$;