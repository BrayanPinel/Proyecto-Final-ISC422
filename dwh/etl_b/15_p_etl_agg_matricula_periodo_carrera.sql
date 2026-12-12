/* Requisito 7, ETL 15 (volatil): resumen de matricula e ingresos por periodo y carrera, calculado en Citus */
CREATE OR REPLACE PROCEDURE C##DWH.P_ETL_AGG_MATRICULA_PERIODO_CARRERA AS
    v_start_time DATE := SYSDATE;
    v_filas NUMBER;
BEGIN
    DELETE FROM TBL_AGG_MATRICULA_PERIODO_CARRERA;
    INSERT INTO TBL_AGG_MATRICULA_PERIODO_CARRERA (COD_PERIODO, COD_CARRERA, CARRERA, ESTUDIANTES, MATRICULAS, RETIROS, UNIDADES_VALORATIVAS, INGRESOS) SELECT a."cod_periodo", a."cod_carrera", a."carrera", a."estudiantes", a."matriculas", a."retiros", a."uv", a."ingresos" FROM "public"."v_dwh_agg_matricula"@LNK_MATRICULA a;
    v_filas := SQL%ROWCOUNT;
    COMMIT;
    P_LOG($$PLSQL_UNIT, 'SUCCESS', v_start_time, SYSDATE, 'ETL executed successfully. Filas: ' || v_filas);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        P_LOG($$PLSQL_UNIT, 'ERROR', v_start_time, SYSDATE, 'ETL execution failed: ' || SQLERRM);
END;
/
