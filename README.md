# Proyecto-Final-ISC422

Mini Data Warehouse. Proyecto final de Administración de Bases de Datos (ISC-422), sección 1800, III periodo 2026, Universidad Nacional Autónoma de Honduras.

Catedrático: Ing. Erick Vladimir Reyes Marín.

## Integrantes

| Nombre | Número de cuenta |
|---|---|
| Brayan Natanael Pinel Pavón | 20231031488 |
| Javier Eduardo Flores Valladares | 20221002840 |

## Descripción

Tres bases transaccionales del mismo contexto alimentan un Data Warehouse en Oracle. Los ETL en PL/SQL extraen los datos por Database Links, los transforman y los cargan en el DWH. Los Jobs de Oracle los ejecutan según un calendario, y los reportes se hacen en Power BI.

## Contexto propuesto

Sistemas de una universidad:

| Base | Gestor | Sistema |
|---|---|---|
| Transaccional 1 | Oracle 21c XE (Windows) | Planilla docente |
| Transaccional 2 | PostgreSQL + Citus (Docker, 1 coordinador y 2 workers) | Matrícula y pagos de estudiantes |
| Base pequeña | MongoDB 7 (Docker) | Evaluación docente |
| Data Warehouse | Oracle 21c XE (Docker) | Histórico universitario |

## Arquitectura

```text
Oracle planilla  ── DB Link (Oracle a Oracle) ──────────┐
Citus matrícula  ── DB Link (dg4odbc + ODBC Postgres) ──┼──> DWH Oracle (Docker) ──> Power BI
Mongo evaluación ── tabla externa (mongoexport) ────────┘         │
                                                         24x7 Scheduler (Oracle Jobs)
```

## Estructura del repositorio

```text
docker-compose.yml   Citus, Mongo y el DWH en una sola red
oracle_planilla/     DDL, datos y CRUD de la base de planilla
citus_matricula/     DDL, distribución y datos de matrícula
mongo_evaluaciones/  colecciones, datos y documento de ejemplo
dwh/                 Dockerfile, gateway, Mongo, modelo, log, DB Links, ETL y jobs
powerbi/             archivo .pbix con los 5 reportes
docs/                diagramas, documentacion y manual de instalación
```

Para levantar todo desde cero, ver [docs/manual_instalacion.md](docs/manual_instalacion.md).
