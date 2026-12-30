# RetailPro: análisis de datos comerciales

![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?logo=mysql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Power%20Query%20%7C%20DAX-F2C811)
![Estado](https://img.shields.io/badge/estado-en%20desarrollo-orange)

Proyecto integral de análisis de datos para **RetailPro**, una empresa distribuidora de productos de tecnología. Abarca desde la definición del brief estratégico y el modelado relacional en 3NF hasta la creación de la base en MySQL 8.0, consultas SQL de negocio, pipeline ETL en Power Query, modelado analítico con DAX y diseño del dashboard ejecutivo.

## Contenido

- [Descripción](#descripción)
- [Herramientas](#herramientas)
- [Estructura del repositorio](#estructura-del-repositorio)
- [Modelo de datos](#modelo-de-datos)
- [Cómo ejecutar los scripts SQL](#cómo-ejecutar-los-scripts-sql)
- [Consultas y resultados](#consultas-y-resultados)
- [Archivo de Power BI](#archivo-de-power-bi)
- [Limitaciones conocidas](#limitaciones-conocidas)
- [Próximos pasos](#próximos-pasos)
- [Autora y nota de documentación](#autora-y-nota-de-documentación)

## Descripción

RetailPro busca pasar de registros dispersos a un sistema de análisis estructurado que permita diagnosticar el desempeño comercial por período, producto, categoría, cliente y región, y respaldar decisiones estratégicas mediante un dashboard ejecutivo.

Los scripts SQL de este repositorio responden preguntas clave de tres áreas:

| Área | Preguntas |
|---|---|
| Comercial | ¿Cuánto se facturó? ¿Cuál es el ticket promedio? ¿Qué productos generan más ingresos? |
| CRM | ¿Qué clientes volvieron a comprar? ¿Hay clientes registrados sin compras? |
| Producto | ¿Qué productos superan el promedio de facturación? ¿Hay productos sin ventas? |

El proyecto se construye de forma incremental por módulos (Brief analítico en M1, Modelo ER en 3NF en M2, SQL en M3–M5, ETL en Power Query en M6, Boceto en Figma en M7 y Modelado/DAX en M8).

## Herramientas

| Herramienta | Uso en el proyecto |
|---|---|
| **MySQL 8.0 / Workbench** | Creación de la base `Ventas_Tech_DB`, carga inicial de datos y consultas analíticas (adaptadas de SQL Server usando `TINYINT(1)` y `LIMIT`) |
| **Power BI: Power Query (Lenguaje M)** | Extracción, limpieza de duplicados/nulos, tipado estricto y enriquecimiento de `Fact_Ventas` (Módulo 6) |
| **Power BI: Modelado y DAX** | Modelo estrella (4 relaciones 1:N), tabla calendario `Dim_Fechas` y tabla `_Medidas` con 5 medidas DAX (`Total Ventas`, `Ventas Online`, `Ventas YTD`, `Ventas LY`, `% Crecimiento Anual`), desarrollados en la evolución del Módulo 8 (`Alegre_Paula_Checkpoint2.pbix`) |
| **Figma** | Diseño del boceto/wireframe del dashboard ejecutivo con jerarquía visual en patrón Z (Módulo 7) |
| **GitHub** | Control de versiones y documentación técnica |

## Estructura del repositorio

```text
RetailPro/
├── README.md                        # Documentación general del proyecto
├── ventas_tech_db.sql               # Módulo 3: crea la base Ventas_Tech_DB y carga 25 registros
├── m4_consultas_negocio.sql         # Módulo 4: métricas agregadas, ranking Top 5, HAVING y CTE
├── m5_consultas_joins.sql           # Módulo 5: vista base con INNER JOIN, gaps con LEFT JOIN y UNION ALL
└── Pipeline_ETL_Alegre_Paula.pbix   # Módulo 6: pipeline ETL documentado en Power Query
