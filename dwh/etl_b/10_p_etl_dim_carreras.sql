/* Requisito 7, ETL 10 (volatil): dimension de carreras con su departamento y facultad aplanados en una sola fila */
CREATE OR REPLACE PROCEDURE C##DWH.P_ETL_DIM_CARRERAS AS
    v_start_time DATE := SYSDATE;
    v_filas NUMBER;
BEGIN
    DELETE FROM TBL_DIM_CARRERAS;
    INSERT INTO TBL_DIM_CARRERAS (COD_CARRERA, CARRERA, GRADO, COD_DEPARTAMENTO, DEPARTAMENTO, FACULTAD, DURACION_ANIOS) SELECT a."cod_carrera", a."nombre", CASE WHEN TO_CHAR(a."nombre") LIKE 'Ingenieria%' THEN 'Ingenieria' ELSE 'Licenciatura' END, a."cod_departamento", a."departamento", a."facultad", a."duracion_anios" FROM "public"."v_dwh_carrera"@LNK_MATRICULA a;
    v_filas := SQL%ROWCOUNT;
    COMMIT;
    P_LOG($$PLSQL_UNIT, 'SUCCESS', v_start_time, SYSDATE, 'ETL executed successfully. Filas: ' || v_filas);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        P_LOG($$PLSQL_UNIT, 'ERROR', v_start_time, SYSDATE, 'ETL execution failed: ' || SQLERRM);
END;
/
