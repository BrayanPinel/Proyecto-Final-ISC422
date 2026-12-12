# Documentación general

Resumen del proyecto final de Administración de Bases de Datos: qué se construyó, cómo se organizó el trabajo y dónde está cada parte. El detalle completo, con todas las evidencias, está en el informe. Los pasos para levantar todo desde cero están en [manual_instalacion.md](manual_instalacion.md).

## Qué se construyó

Un mini Data Warehouse para una universidad. El DWH junta tres sistemas transaccionales del mismo contexto, cada uno en un gestor distinto:

| Sistema | Gestor | Qué guarda |
|---|---|---|
| Planilla docente | Oracle 21c XE (Windows) | Docentes, contratos por periodo y pagos mensuales con su detalle de ingresos y deducciones |
| Matrícula y pagos | PostgreSQL + Citus (Docker, 1 coordinador y 2 workers) | Estudiantes, secciones, matrículas, pagos y calificaciones |
| Evaluación docente | MongoDB 7 (Docker) | Cuestionario y evaluaciones que hacen los estudiantes a sus docentes |
| Data Warehouse | Oracle 21c XE (Docker) | Modelo estrella con el histórico de las tres fuentes |

Las tres bases comparten las mismas llaves de negocio (`num_empleado`, `cod_departamento`, `id_seccion`, `cuenta_estudiante` y `cod_periodo`). Por eso el DWH puede relacionar al mismo docente con su planilla, con las secciones que imparte y con las evaluaciones que recibe.

![Arquitectura](diagramas/arquitectura.png)

## Cómo fluyen los datos

1. Las bases transaccionales reciben los datos. La de planilla tiene cinco formularios CRUD hechos como paquetes PL/SQL: departamentos, docentes, contratos, generación de la planilla mensual y conceptos de pago.
2. Los 15 procedimientos ETL del DWH extraen los datos de cada fuente:
   - De la planilla, por el DB Link `LNK_PLANILLA`.
   - De Citus, por el DB Link heterogéneo `LNK_MATRICULA`, que usa el gateway `dg4odbc` con unixODBC y el driver de PostgreSQL.
   - De MongoDB, con la tabla externa `EXT_EVALUACIONES`, que ejecuta `mongoexport` cada vez que se consulta.
3. Los ETL transforman los datos (pasan códigos a texto, aplanan catálogos y calculan totales) y los cargan en 7 dimensiones, 5 tablas de hechos y 3 agregados. Cinco ETL son incrementales y diez son volátiles, y todos registran su resultado en `ETL_LOG`.
4. Los Jobs de Oracle corren los ETL solos: los incrementales a la 1:00 y los volátiles a las 20:00.
5. Power BI importa el modelo estrella. Ahí están los 5 reportes, y los 2 dashboards se publicaron en Power BI Service.

![Modelo estrella](diagramas/modelo_estrella.png)

## Cómo se trabajó

### Orden de construcción

El trabajo siguió el orden en que dependen las piezas:

1. **Contexto y llaves compartidas.** Primero se acordaron el contexto (una universidad), las llaves que se repiten entre bases y los nombres de los servicios de Docker. Los DB Links y los scripts dependen de esos nombres, así que no se cambiaron después.
2. **Bases transaccionales.** La planilla se creó primero, porque los docentes y departamentos que genera los usa Citus en sus secciones. Después se cargó Citus y, con sus secciones y matrículas reales, se generaron las evaluaciones de Mongo. Así las tres fuentes cruzan en el DWH.
3. **DWH en Docker.** La imagen del DWH se construyó al principio, porque era la pieza con más riesgo: tenía que traer `dg4odbc`, el driver ODBC de PostgreSQL y `mongoexport`.
4. **Conexiones.** Cada conexión se probó por separado y con datos de prueba antes de tener los datos reales: primero el link a la planilla, después el gateway a Citus (con `isql` y luego con el link) y al final la tabla externa de Mongo.
5. **ETL, log y jobs.** Primero las dimensiones, luego los hechos y al final los agregados. `P_ETL_MAESTRO` corre los 15 en ese orden.
6. **Power BI e informe.** Al final, con el DWH cargado.

### Herramientas

| Para qué | Herramienta |
|---|---|
| Contenedores | Docker Desktop y `docker-compose.yml` |
| Scripts de Oracle | SQL*Plus, DBeaver y SQL Developer |
| Citus | `psql` dentro del contenedor, DataGrip y `pgbench` |
| MongoDB | `mongosh` y MongoDB Compass |
| Reportes y dashboards | Power BI Desktop y Power BI Service |
| Código y entrega | Git y GitHub |

### Convenciones

El código sigue el estilo del curso:
- Tablas con prefijo `TBL_` y usuarios comunes `C##`.
- Procedimientos `P_`, funciones `F_` y paquetes `PKG_`.
- Parámetros `PI_` y `PO_`, variables `v_` y excepciones `e_`.
- Un comentario `/* ... */` arriba de cada bloque.
- En los CRUD, `PO_MENSAJE_RESULTADO` y `PO_CODIGO_RESULTADO`, donde 0 es éxito.
- En los ETL, `ETL_LOG` con `P_LOG` en transacción autónoma, como en la clase.

### Decisiones principales

| Tema | Decisión | Por qué |
|---|---|---|
| Dónde corre el DWH | Docker en lugar de una máquina virtual | La definición lo permite, y es más rápido de levantar y de repetir |
| Extracción de Mongo | Tabla externa con `PREPROCESSOR` | No hay un driver ODBC gratuito para MongoDB que sirva con `dg4odbc` |
| Modelo de planilla | Tercera forma normal | Los totales y los textos repetidos se dejan para el DWH |
| Dimensiones del DWH | Desnormalizadas, con texto en lugar de códigos | Power BI las usa directamente, como el modelo desnormalizado de la clase |
| Incrementales | Del día siguiente al último cargado hasta ayer, con `>=` y `<` | No pierde las filas del último día que tienen hora |
| Formularios CRUD | Los 5 en la base de planilla | Un solo lenguaje y el mismo estilo de la clase en los cinco |

### Cómo se comprobó cada parte

- **Conteos.** Toda tabla que no es catálogo pasa de 10 000 registros, y los conteos del DWH coinciden con los de cada fuente.
- **Links.** Cada link y la tabla externa se probaron con una consulta directa.
- **Incremental.** Se generó la planilla de diciembre con el formulario CRUD y el job de la 1:00 la cargó solo: el hecho pasó de 367 500 a 378 001 filas, y el log registró el rango exacto de fechas.
- **Citus.** `pgbench` con 100 usuarios durante 60 segundos dio 540 transacciones por segundo y ninguna falla.
- **Power BI.** Las medidas DAX se compararon con la misma cuenta hecha en SQL sobre el DWH.

![Prueba del incremental](capturas/19c_incremental_despues.png)

## Resultados

| Parte | Resultado |
|---|---|
| Registros en las fuentes | 1.95 millones de líneas de planilla, 142 545 matrículas y 41 075 evaluaciones, entre otras tablas |
| ETL | 15 procedimientos más el maestro. Todas las ejecuciones registradas en `ETL_LOG` terminaron con `SUCCESS` |
| Jobs | Corren solos todos los días. Se comprobó la ejecución automática de la 1:00 |
| Power BI | 5 reportes, Dashboard Académico y Dashboard Financiero |

![Dashboard Financiero](capturas/24b_dashboard_financiero.png)

## Problemas que se resolvieron

| Problema | Solución |
|---|---|
| `LNK_MATRICULA` no encontraba el DSN (`IM002`) | El gateway pasaba mal codificado el nombre del DSN. Se cambió `HS_LANGUAGE` a `WE8ISO8859P1` con `HS_NLS_NCHAR = UCS2` |
| La prueba de carga se quedaba sin conexiones | `max_connections=300` en los nodos de Citus |
| Matrículas de diciembre de 2023 sin día en el calendario | `DIM_TIEMPO` empieza el 1 de diciembre de 2023 |
| MongoDB Compass mostraba 0 documentos | Conectar a `127.0.0.1` en lugar de `localhost`, que entraba a otro MongoDB en WSL |
| Docker se cerraba al reiniciar la PC | Los contenedores tienen `restart: unless-stopped` y vuelven solos al abrir Docker Desktop |

El informe explica cada uno con más detalle.

## Dónde está cada cosa

| Ruta | Contenido |
|---|---|
| [`../oracle_planilla/`](../oracle_planilla/) | Base de planilla: usuario, DDL, datos, CRUD y pruebas |
| [`../citus_matricula/`](../citus_matricula/) | Clúster Citus: DDL, distribución, datos, vistas para el DWH y prueba de carga |
| [`../mongo_evaluaciones/`](../mongo_evaluaciones/) | Colecciones, carga de evaluaciones y documento JSON de ejemplo |
| [`../dwh/`](../dwh/) | Imagen del DWH, gateway, tabla externa, modelo, log, DB Links, ETL y jobs |
| [`../powerbi/`](../powerbi/) | Archivo `.pbix` con el modelo y los reportes |
| [`manual_instalacion.md`](manual_instalacion.md) | Cómo levantar todo desde cero |
| [`diagramas/`](diagramas/) | Arquitectura y modelo estrella |
| [`capturas/`](capturas/) | Las 39 capturas de evidencia, numeradas como en el informe |
