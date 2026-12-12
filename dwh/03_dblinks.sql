/* DB Link homogeneo hacia la base de planilla en el Oracle de Windows (ejecutar como C##DWH) */
CREATE DATABASE LINK LNK_PLANILLA CONNECT TO "C##PLANILLA" IDENTIFIED BY "oracle" USING '//host.docker.internal:1521/XE';
/* DB Link heterogeneo hacia Citus por el gateway dg4odbc (antes correr dwh/gateway/configurar_gateway.sh) */
CREATE DATABASE LINK LNK_MATRICULA CONNECT TO "postgres" IDENTIFIED BY "Admin123" USING 'PG_MATRICULA';
/* Prueba de los dos links */
SELECT COUNT(*) CANTIDAD FROM TBL_DOCENTES@LNK_PLANILLA;
SELECT COUNT(*) CANTIDAD FROM "public"."v_dwh_carrera"@LNK_MATRICULA;
