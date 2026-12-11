/* DB Link homogeneo hacia la base de planilla en el Oracle de Windows (ejecutar como C##DWH) */
CREATE DATABASE LINK LNK_PLANILLA CONNECT TO "C##PLANILLA" IDENTIFIED BY "oracle" USING '//host.docker.internal:1521/XE';
/* Prueba del link a planilla */
SELECT COUNT(*) CANTIDAD FROM TBL_DOCENTES@LNK_PLANILLA;
