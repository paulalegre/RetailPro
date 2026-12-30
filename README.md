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
```

`ventas_tech_db.sql` se ejecuta siempre primero. Los scripts `m4_consultas_negocio.sql` y `m5_consultas_joins.sql` son de solo lectura y no dependen entre sí.

## Modelo de datos

```mermaid
erDiagram
    categorias ||--o{ productos : clasifica
    clientes ||--o{ ventas : realiza
    productos ||--o{ ventas : incluye

    categorias {
        INT id_categoria PK
        VARCHAR nombre_categoria
        VARCHAR descripcion
    }
    clientes {
        INT id_cliente PK
        VARCHAR nombre
        VARCHAR email UK
        VARCHAR ciudad
        DATE fecha_registro
    }
    productos {
        INT id_producto PK
        VARCHAR nombre_producto
        INT id_categoria FK
        DECIMAL precio
        INT stock
        TINYINT activo
    }
    ventas {
        INT id_venta PK
        INT id_cliente FK
        INT id_producto FK
        INT cantidad
        DECIMAL precio_unitario
        DATE fecha_venta
    }
```

| Tabla | Filas | Contenido |
|---|---|---|
| `categorias` | 4 | Categorías de productos |
| `clientes` | 5 | Clientes registrados |
| `productos` | 6 | Catálogo con precio y stock |
| `ventas` | 10 | Ventas del 5 al 15 de marzo de 2024 |

Cada fila de `ventas` corresponde a un producto vendido. El importe total se calcula dinámicamente como `cantidad * precio_unitario`.

## Cómo ejecutar los scripts SQL

### Requisitos y compatibilidad

- **MySQL Server 8.0 o superior:** la Consulta 4 del Módulo 4 utiliza una CTE (`WITH`), incompatible con MySQL 5.7.
- **Adaptaciones de motor:** el esquema está adaptado específicamente a MySQL 8.0 (`TINYINT(1)` en lugar de `BIT` y `LIMIT 5` en lugar de `TOP 5`).
- **Cliente SQL:** MySQL Workbench o cliente `mysql` por línea de comandos con permisos para crear bases y tablas.

### 1. Clonar el repositorio

```bash
git clone [https://github.com/paulalegre/RetailPro.git](https://github.com/paulalegre/RetailPro.git)
cd RetailPro
```

### 2. Crear la base y cargar los datos

> [!WARNING]
> `ventas_tech_db.sql` elimina y vuelve a crear las tablas `ventas`, `productos`, `clientes` y `categorias` (en orden inverso a las claves foráneas para garantizar idempotencia). Si agregaste datos propios, realizá un respaldo antes de ejecutarlo.

**Opción A: MySQL Workbench**

1. Conectate a tu servidor local de MySQL 8.0.
2. Abrí `ventas_tech_db.sql` desde **File > Open SQL Script**.
3. Ejecutá el script completo con el ícono del rayo, sin texto seleccionado.
4. Actualizá el panel **Schemas** y confirmá que aparezca `Ventas_Tech_DB`.

**Opción B: línea de comandos**

Desde la carpeta del repositorio, iniciá sesión con codificación UTF-8:

```bash
mysql -u root -p --default-character-set=utf8mb4
```

Dentro de MySQL ejecutá:

```sql
source ventas_tech_db.sql
```

### 3. Validar la carga completa

El script incluye al final consultas `SELECT *` sobre las 4 tablas. Para confirmar la integridad total de los **25 registros** y la facturación esperada, ejecutá:

```sql
USE Ventas_Tech_DB;

SELECT 'categorias' AS tabla, COUNT(*) AS filas FROM categorias
UNION ALL SELECT 'clientes',  COUNT(*) FROM clientes
UNION ALL SELECT 'productos', COUNT(*) FROM productos
UNION ALL SELECT 'ventas',    COUNT(*) FROM ventas;

SELECT
    COUNT(*)                         AS ventas,
    SUM(cantidad * precio_unitario)  AS total_facturado
FROM ventas;
```

Resultados esperados: **4 categorías, 5 clientes, 6 productos y 10 ventas** (25 registros totales) y **$6.444,00** de total facturado.

### 4. Ejecutar las consultas analíticas

En Workbench, abrí y ejecutá cada script completo o por bloques. Desde consola:

```sql
source m4_consultas_negocio.sql
source m5_consultas_joins.sql
```

### Problemas frecuentes

| Problema | Solución |
|---|---|
| `Unknown database 'Ventas_Tech_DB'` | Ejecutá primero `ventas_tech_db.sql` |
| Las tildes o la ñ se ven mal | Conectate con `--default-character-set=utf8mb4` |
| `source` no encuentra el archivo | Abrí `mysql` desde la carpeta del repositorio o indicá la ruta completa |
| Las consultas 2 y 3 del Módulo 5 devuelven 0 filas | Es el resultado esperado: todos los clientes y productos actuales registran ventas |

## Consultas y resultados

### Módulo 4: `m4_consultas_negocio.sql`

| N.º | Consulta | Resultado (marzo 2024) |
|---|---|---|
| 1 | Resumen ejecutivo mensual | $6.444,00 facturados, 10 pedidos, ticket promedio de $644,40 |
| 2 | Top 5 de productos | El producto 1 (`Laptop Pro 15`) lidera con $3.600,00 |
| 3 | Clientes recurrentes | Los 5 clientes compraron 2 veces |
| 4 | Productos frente al promedio | Solo los productos 1 y 3 superan el promedio de $1.074,00 |

### Módulo 5: `m5_consultas_joins.sql`

| N.º | Consulta | Resultado (marzo 2024) |
|---|---|---|
| 1 | Vista base de ventas con cliente, producto y categoría | 10 filas; Computación concentra el 76,8% de la facturación |
| 2 | Clientes sin ventas | 0 filas |
| 3 | Productos sin ventas | 0 filas |
| 4 | Consolidado por canal (simulado por fecha) | Online $3.620,00 (56,2%) · Presencial $2.824,00 (43,8%) |

### Hallazgos principales (corte: marzo de 2024)

1. **Alta concentración de ingresos por producto:** `Laptop Pro 15` genera el **55,9%** de la facturación ($3.600) con solo 3 unidades vendidas; junto con `Monitor 4K 27` ($1.350) concentran el **76,8%** del mes.
2. **Volumen no equivale a facturación:** `Mouse Inalámbrico` lidera en unidades vendidas (13 unidades), pero aporta apenas el **5,6%** de los ingresos ($364).
3. **Dependencia de pocos clientes:** **María López** ($2.640) y **Laura Torres** ($2.100) explican en conjunto el **73,6%** de la facturación total de marzo.

## Archivo de Power BI

`Pipeline_ETL_Alegre_Paula.pbix` corresponde al entregable del **Módulo 6** y contiene el proceso de extracción, limpieza y transformación documentado en Power Query (Lenguaje M).

> [!IMPORTANT]
> Este archivo **no se conecta a `Ventas_Tech_DB` en MySQL**: toma como origen el archivo `Pipeline_ETL_Dataset.xlsx` (50 ventas entre enero de 2023 y julio de 2024), por lo que sus totales difieren de los $6.444 de los scripts SQL.
> Asimismo, el modelo estrella completo (4 relaciones activas 1:N, tabla calendario `Dim_Fechas` y las 5 medidas DAX en `_Medidas`) ya fue desarrollado en la etapa siguiente (`Alegre_Paula_Checkpoint2.pbix`, Módulo 8) y se integrará a este repositorio en el cierre del proyecto.

| Tabla | Filas | Transformaciones principales |
|---|---|---|
| `Fact_Ventas` | 50 | Tipado estricto y combinación (Merge) con `Dim_Productos` para incorporar `nombre_producto` y `categoria` |
| `Dim_Clientes` | 11 | Eliminación de duplicados por `id_cliente`; reemplazo de nulos en `email` y `ciudad` por `"Sin dato"` |
| `Dim_Productos` | 12 | Eliminación de duplicados por `id_producto`; imputación justificada de categoría y precio faltantes |
| `Dim_Categorias` | 4 | Promoción de encabezados y asignación de tipos de datos |

### Cómo abrirlo

1. Abrí `Pipeline_ETL_Alegre_Paula.pbix` en Power BI Desktop (los datos ya cargados pueden inspeccionarse sin el Excel).
2. Para auditar los pasos y comentarios en Lenguaje M, ingresá en **Inicio > Transformar datos > Editor avanzado**.
3. Para refrescar el origen necesitarás `Pipeline_ETL_Dataset.xlsx` y actualizar su ruta en **Transformar datos > Configuración de origen de datos > Cambiar origen**.

## Limitaciones conocidas

- **Muestra acotada en SQL:** 10 transacciones de un único mes (marzo 2024) sirven para validar la arquitectura y el análisis inicial, pero no permiten inferir tendencias estacionales.
- **Canal simulado en SQL:** la tabla `ventas` de `Ventas_Tech_DB` no incluye columna `canal`; la Consulta 4 del Módulo 5 lo simula por corte de fecha (hasta el 10/03/2024 Online; posterior Presencial). El campo `canal` real ya existe en el dataset de Power BI.
- **Agrupación mensual sin año en M4:** la Consulta 1 agrupa solo por `MONTH(fecha_venta)`; al incorporar varios años deberá ajustarse a año y mes.
- **Versión ETL en este repositorio:** el `.pbix` actualmente alojado aquí corresponde al hito ETL (Módulo 6), sin los visuales del dashboard ni la última versión con relaciones y DAX del Módulo 8.

## Próximos pasos

- [x] Diseñar el boceto del dashboard ejecutivo en Figma (Módulo 7)
- [x] Construir el modelo estrella (4 relaciones 1:N), tabla calendario `Dim_Fechas` y las 5 medidas DAX en `_Medidas` (Módulo 8)
- [ ] Subir al repositorio la versión actualizada del `.pbix` con el modelo completo y el dashboard final
- [ ] Evaluar la incorporación de `Pipeline_ETL_Dataset.xlsx` o un conector unificado entre MySQL y Power BI
- [ ] Evolucionar la Consulta 1 de `m5_consultas_joins.sql` a vista física (`CREATE OR REPLACE VIEW vw_ventas_detalle`) incorporando los IDs de cliente, producto y categoría
- [ ] Ajustar la Consulta 1 de `m4_consultas_negocio.sql` para agrupar por año y mes

### Cómo continuar el proyecto

1. Creá una rama de trabajo: `git checkout -b nombre-del-cambio`.
2. Mantené el estándar de los scripts: encabezado con motor, autora y propósito, más comentarios `-- Hallazgo:` fechados.
3. Si se modifican los datos fuente, actualizá las métricas de este README.
4. Realizá commits con mensajes descriptivos y abrí un pull request.

## Autora y nota de documentación

**Paula Alegre** · [@paulalegre](https://github.com/paulalegre)

> *Nota de transparencia:* El borrador inicial de este `README.md` fue generado con asistencia de IA (Claude.ai) y revisado, corregido y validado manualmente contra los scripts en MySQL 8.0 y el estado real del proyecto RetailPro.
