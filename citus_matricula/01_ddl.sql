/* Requisito 1: catalogos de la BD de matricula (tablas de referencia en Citus) */
DROP TABLE IF EXISTS calificacion CASCADE;
DROP TABLE IF EXISTS pago CASCADE;
DROP TABLE IF EXISTS matricula CASCADE;
DROP TABLE IF EXISTS estudiante CASCADE;
DROP TABLE IF EXISTS seccion CASCADE;
DROP TABLE IF EXISTS periodo CASCADE;
DROP TABLE IF EXISTS asignatura CASCADE;
DROP TABLE IF EXISTS carrera CASCADE;
DROP TABLE IF EXISTS departamento CASCADE;
DROP SEQUENCE IF EXISTS seq_seccion;

CREATE TABLE departamento (
    cod_departamento VARCHAR(2) PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL,
    facultad VARCHAR(60) NOT NULL
);

CREATE TABLE carrera (
    cod_carrera VARCHAR(3) PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    cod_departamento VARCHAR(2) NOT NULL,
    duracion_anios SMALLINT NOT NULL
);

CREATE TABLE asignatura (
    cod_asignatura VARCHAR(7) PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    cod_departamento VARCHAR(2) NOT NULL,
    unidades_valorativas SMALLINT NOT NULL CHECK (unidades_valorativas BETWEEN 1 AND 6)
);

CREATE TABLE periodo (
    cod_periodo VARCHAR(6) PRIMARY KEY,
    anio SMALLINT NOT NULL,
    numero SMALLINT NOT NULL CHECK (numero BETWEEN 1 AND 3),
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL
);

CREATE SEQUENCE seq_seccion START WITH 10001;

CREATE TABLE seccion (
    id_seccion INTEGER PRIMARY KEY DEFAULT nextval('seq_seccion'),
    cod_periodo VARCHAR(6) NOT NULL,
    cod_asignatura VARCHAR(7) NOT NULL,
    num_empleado INTEGER NOT NULL,
    codigo_seccion VARCHAR(4) NOT NULL,
    dias VARCHAR(6) NOT NULL,
    aula VARCHAR(10) NOT NULL,
    cupo SMALLINT NOT NULL CHECK (cupo > 0),
    estado VARCHAR(10) NOT NULL CHECK (estado IN ('ABIERTA', 'CERRADA', 'CANCELADA'))
);

/* Requisito 1: tablas transaccionales (distribuidas por cuenta_estudiante, la llave primaria incluye esa columna) */
CREATE TABLE estudiante (
    cuenta_estudiante VARCHAR(11) PRIMARY KEY,
    identidad VARCHAR(13) NOT NULL,
    nombres VARCHAR(60) NOT NULL,
    apellidos VARCHAR(60) NOT NULL,
    sexo CHAR(1) NOT NULL CHECK (sexo IN ('M', 'F')),
    fecha_nacimiento DATE NOT NULL,
    correo VARCHAR(100) NOT NULL,
    telefono VARCHAR(9),
    cod_carrera VARCHAR(3) NOT NULL,
    anio_ingreso SMALLINT NOT NULL,
    estado VARCHAR(10) NOT NULL CHECK (estado IN ('ACTIVO', 'INACTIVO', 'EGRESADO')),
    fecha_registro TIMESTAMP NOT NULL
);

CREATE TABLE matricula (
    id_matricula BIGSERIAL,
    cuenta_estudiante VARCHAR(11) NOT NULL,
    id_seccion INTEGER NOT NULL,
    fecha_matricula TIMESTAMP NOT NULL,
    estado VARCHAR(12) NOT NULL CHECK (estado IN ('MATRICULADO', 'RETIRADO')),
    PRIMARY KEY (cuenta_estudiante, id_matricula),
    UNIQUE (cuenta_estudiante, id_seccion)
);

CREATE TABLE pago (
    id_pago BIGSERIAL,
    cuenta_estudiante VARCHAR(11) NOT NULL,
    cod_periodo VARCHAR(6) NOT NULL,
    concepto VARCHAR(20) NOT NULL CHECK (concepto IN ('MATRICULA', 'LABORATORIO', 'REPOSICION')),
    monto NUMERIC(10,2) NOT NULL CHECK (monto > 0),
    metodo VARCHAR(15) NOT NULL CHECK (metodo IN ('EFECTIVO', 'TARJETA', 'TRANSFERENCIA')),
    estado VARCHAR(10) NOT NULL CHECK (estado IN ('PAGADO', 'PENDIENTE', 'ANULADO')),
    fecha_pago TIMESTAMP NOT NULL,
    PRIMARY KEY (cuenta_estudiante, id_pago)
);

CREATE TABLE calificacion (
    cuenta_estudiante VARCHAR(11) NOT NULL,
    id_matricula BIGINT NOT NULL,
    nota NUMERIC(5,2) CHECK (nota BETWEEN 0 AND 100),
    resultado VARCHAR(3) NOT NULL CHECK (resultado IN ('APR', 'RPB', 'NSP')),
    fecha_registro TIMESTAMP NOT NULL,
    PRIMARY KEY (cuenta_estudiante, id_matricula)
);

/* Requisito 6: indices por fecha para los ETL incrementales */
CREATE INDEX ix_matricula_fecha ON matricula (fecha_matricula);
CREATE INDEX ix_matricula_seccion ON matricula (id_seccion);
CREATE INDEX ix_pago_fecha ON pago (fecha_pago);
CREATE INDEX ix_calificacion_fecha ON calificacion (fecha_registro);
CREATE INDEX ix_estudiante_carrera ON estudiante (cod_carrera);
CREATE INDEX ix_seccion_periodo ON seccion (cod_periodo, cod_asignatura);
