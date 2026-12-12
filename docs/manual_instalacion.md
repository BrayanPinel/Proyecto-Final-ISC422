# Manual de instalación

Cómo levantar desde cero las tres bases transaccionales, el Data Warehouse, los ETL, los jobs y Power BI.

## Requisitos

- Windows 10 u 11 con Docker Desktop (WSL2) y unos 8 GB de RAM libres.
- Oracle 21c XE instalado en Windows, escuchando en el puerto 1521. Su `sqlplus` debe estar en el PATH.
- Git Bash, para correr los `.sh`.
- Power BI Desktop, para abrir el `.pbix`.

Todos los comandos se corren desde Git Bash, en la raíz del repositorio. Las claves son las del entorno de laboratorio:

| Componente | Dónde | Usuario | Clave |
|---|---|---|---|
| Oracle de planilla (Windows) | `localhost:1521/XE` | `C##PLANILLA` | `oracle` |
| DWH (Docker) | `localhost:1522/XE` | `SYS` / `C##DWH` | `Admin123` / `oracle` |
| Citus (Docker) | `localhost:5432`, base `matricula` | `postgres` | `Admin123` |
| Mongo (Docker) | `127.0.0.1:27017`, base `evaluacion` | sin usuario | sin clave |

## 1. Base de planilla en el Oracle de Windows

Reemplazar `<clave_sys>` por la clave de SYS del Oracle de Windows. La carga de `02_datos.sql` tarda alrededor de 2 minutos.

```bash
echo exit | sqlplus -s "sys/<clave_sys>@localhost:1521/XE as sysdba" @oracle_planilla/00_user.sql
echo exit | sqlplus -s "sys/<clave_sys>@localhost:1521/XE as sysdba" @oracle_planilla/01_ddl.sql
echo exit | sqlplus -s "sys/<clave_sys>@localhost:1521/XE as sysdba" @oracle_planilla/02_datos.sql
echo exit | sqlplus -s "C##PLANILLA/oracle@localhost:1521/XE" @oracle_planilla/03_procedimientos_crud.sql
```

`02_datos.sql` termina con el conteo de filas de cada tabla. `oracle_planilla/04_pruebas_crud.sql` tiene un bloque de prueba por cada formulario.

## 2. Contenedores

```bash
docker compose up -d --build
docker logs -f dwh
```

La primera vez se construye la imagen del DWH. Hay que esperar a que el log del `dwh` diga `DATABASE IS READY TO USE!` y salir con `Ctrl+C`.

## 3. Citus (matrícula)

```bash
cd citus_matricula
bash cargar_todo.sh
cd ..
```

Registra los 2 workers, crea y distribuye las tablas, restaura los datos del respaldo y crea las vistas que leen los ETL. Al final debe decir `Datos restaurados y verificados`.

## 4. Mongo (evaluación docente)

Las evaluaciones se generan a partir de las secciones y matrículas de Citus:

```bash
bash citus_matricula/exportar_csv.sh
export MSYS_NO_PATHCONV=1
docker exec mongo mkdir -p /tmp/t/repo /tmp/t/compartido
docker cp citus_matricula/export/secciones.csv mongo:/tmp/t/compartido/
docker cp citus_matricula/export/matriculas.csv mongo:/tmp/t/compartido/
docker cp mongo_evaluaciones mongo:/tmp/t/repo/
docker exec -w /tmp/t/repo mongo mongosh --quiet mongodb://localhost:27017/evaluacion mongo_evaluaciones/01_colecciones.js
docker exec -w /tmp/t/repo mongo mongosh --quiet mongodb://localhost:27017/evaluacion mongo_evaluaciones/02_datos.js
```

El último comando dice cuántas evaluaciones insertó (más de 40 000).

## 5. Data Warehouse

Usuario, modelo y log:

```bash
echo exit | sqlplus -s "sys/Admin123@localhost:1522/XE as sysdba" @dwh/00_user.sql
echo exit | sqlplus -s "C##DWH/oracle@localhost:1522/XE" @dwh/01_modelo.sql
echo exit | sqlplus -s "C##DWH/oracle@localhost:1522/XE" @dwh/02_etl_log.sql
```

Gateway hacia Citus (`dg4odbc`), DB Links y tabla externa de Mongo:

```bash
export MSYS_NO_PATHCONV=1
docker cp dwh/gateway/configurar_gateway.sh dwh:/tmp/configurar_gateway.sh
docker exec -u root dwh bash /tmp/configurar_gateway.sh
docker exec dwh lsnrctl reload
echo exit | sqlplus -s "C##DWH/oracle@localhost:1522/XE" @dwh/03_dblinks.sql
echo exit | sqlplus -s "sys/Admin123@localhost:1522/XE as sysdba" @dwh/05_mongo_tabla_externa.sql
```

`03_dblinks.sql` termina con una consulta por cada link. Las dos deben devolver un número, no un error.

Tablas de matrícula, los 15 ETL, el ETL maestro y la primera carga:

```bash
echo exit | sqlplus -s "C##DWH/oracle@localhost:1522/XE" @dwh/etl_b/00_tablas_etl_b.sql
for f in dwh/etl_a/0*.sql dwh/etl_b/09*.sql dwh/etl_b/1*.sql dwh/06_p_etl_maestro.sql; do echo exit | sqlplus -s "C##DWH/oracle@localhost:1522/XE" @$f; done
echo "EXEC P_ETL_MAESTRO;" | sqlplus -s "C##DWH/oracle@localhost:1522/XE"
echo "SELECT PROCEDURE_NAME, STATUS, MESSAGE FROM ETL_LOG ORDER BY LOG_ID;" | sqlplus -s "C##DWH/oracle@localhost:1522/XE"
```

Los 15 procedimientos deben aparecer en `ETL_LOG` con `SUCCESS`.

Jobs de Oracle:

```bash
echo exit | sqlplus -s "C##DWH/oracle@localhost:1522/XE" @dwh/07_jobs.sql
```

Quedan programados `JOB_ETL_INCREMENTALES` (todos los días a la 01:00) y `JOB_ETL_VOLATILES` (a las 20:00). `JOB_ETL_MAESTRO_MINUTO` queda apagado. Para verlo correr cada minuto:

```sql
EXEC DBMS_SCHEDULER.ENABLE('JOB_ETL_MAESTRO_MINUTO');
EXEC DBMS_SCHEDULER.DISABLE('JOB_ETL_MAESTRO_MINUTO', TRUE);
```

## 6. Power BI

Abrir `powerbi/proyecto_dwh.pbix` en Power BI Desktop y presionar **Actualizar**. La conexión es Oracle, servidor `localhost:1522/XE`, usuario `C##DWH`.

## Problemas comunes

| Síntoma | Solución |
|---|---|
| `docker` no responde después de reiniciar la PC | Abrir Docker Desktop. Los contenedores vuelven solos (`restart: unless-stopped`). |
| `LNK_MATRICULA` da `ORA-28500` o `IM002` | Se recreó el contenedor `dwh` y se perdió la configuración del gateway. Repetir los cuatro comandos del gateway del paso 5. |
| `LNK_PLANILLA` no conecta | El listener del Oracle de Windows debe aceptar conexiones de fuera de `localhost` y el firewall debe permitir el puerto 1521. |
| `ORA-12514` al conectar al DWH | El servicio es `XE` en el puerto 1522, no `DWH`. |
| MongoDB Compass muestra 0 documentos | Conectar a `mongodb://127.0.0.1:27017`. Con `localhost` puede entrar por IPv6 a otro Mongo, por ejemplo uno instalado en WSL. |
| `ORA-00900` al correr un bloque en DBeaver | Seleccionar desde `DECLARE` hasta `END;` sin el `/` y ejecutar con `Ctrl+Enter`. |
