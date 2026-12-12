# Modelo de la BD de matrícula (Citus)

Base `matricula`: 1 coordinador (`citus-coordinator`) y 2 workers (`citus-worker1`, `citus-worker2`).

- **Tablas de referencia** (copia completa en cada nodo): `departamento`, `carrera`, `asignatura`, `periodo` y `seccion`.
- **Tablas distribuidas** por `cuenta_estudiante`, en 32 shards y co-ubicadas: `estudiante`, `matricula`, `pago` y `calificacion`. Así, todo lo de un estudiante queda en el mismo worker y los JOIN entre ellas no viajan por la red.

`departamento` viene de `departamentos.csv` de la BD de planilla, y `seccion.num_empleado` de `docentes.csv` (docentes 10001 a 20500, siempre del departamento de la asignatura).

```mermaid
erDiagram
  departamento ||--o{ carrera : tiene
  departamento ||--o{ asignatura : imparte
  periodo ||--o{ seccion : ofrece
  asignatura ||--o{ seccion : "se abre en"
  carrera ||--o{ estudiante : inscribe
  estudiante ||--o{ matricula : realiza
  seccion ||--o{ matricula : recibe
  estudiante ||--o{ pago : hace
  periodo ||--o{ pago : corresponde
  matricula ||--o| calificacion : obtiene

  departamento { varchar cod_departamento PK
    varchar nombre
    varchar facultad }
  carrera { varchar cod_carrera PK
    varchar nombre
    varchar cod_departamento FK
    smallint duracion_anios }
  asignatura { varchar cod_asignatura PK
    varchar nombre
    varchar cod_departamento FK
    smallint unidades_valorativas }
  periodo { varchar cod_periodo PK
    smallint anio
    smallint numero
    date fecha_inicio
    date fecha_fin }
  seccion { integer id_seccion PK
    varchar cod_periodo FK
    varchar cod_asignatura FK
    integer num_empleado "docente de planilla"
    varchar codigo_seccion
    smallint cupo
    varchar estado }
  estudiante { varchar cuenta_estudiante PK "distribucion"
    varchar nombres
    varchar apellidos
    char sexo
    varchar cod_carrera FK
    smallint anio_ingreso
    varchar estado
    timestamp fecha_registro }
  matricula { varchar cuenta_estudiante PK "distribucion"
    bigint id_matricula PK
    integer id_seccion FK
    timestamp fecha_matricula
    varchar estado }
  pago { varchar cuenta_estudiante PK "distribucion"
    bigint id_pago PK
    varchar cod_periodo FK
    varchar concepto
    numeric monto
    varchar metodo
    varchar estado
    timestamp fecha_pago }
  calificacion { varchar cuenta_estudiante PK "distribucion"
    bigint id_matricula PK
    numeric nota
    varchar resultado
    timestamp fecha_registro }
```

| Tabla | Filas |
|---|---|
| departamento | 20 |
| carrera | 8 |
| asignatura | 60 |
| periodo | 9 (2024-1 a 2026-3) |
| seccion | 13 500 |
| estudiante | 20 000 |
| matricula | 142 545 |
| pago | 62 126 |
| calificacion | 121 563 (2026-3 todavía sin notas) |
