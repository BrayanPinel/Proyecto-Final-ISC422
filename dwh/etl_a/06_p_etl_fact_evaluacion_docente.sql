/* ETL 6 (incremental): evaluaciones docentes de Mongo (tabla externa con mongoexport) desde el dia siguiente a la ultima cargada hasta ayer */
CREATE OR REPLACE PROCEDURE C##DWH.P_ETL_FACT_EVALUACION_DOCENTE AS
    v_start_time DATE := SYSDATE;
    v_fecha_inicio DATE;
    v_fecha_fin DATE := TRUNC(SYSDATE - 1);
BEGIN
    SELECT TRUNC(MAX(FECHA)) + 1 INTO v_fecha_inicio FROM TBL_FACT_EVALUACION_DOCENTE;
    IF v_fecha_inicio IS NULL THEN
        SELECT MIN(TO_DATE(SUBSTR(FECHA, 1, 10), 'YYYY-MM-DD')) INTO v_fecha_inicio FROM EXT_EVALUACIONES;
    END IF;
    INSERT INTO TBL_FACT_EVALUACION_DOCENTE (ID_SECCION, CUENTA_ESTUDIANTE, NUM_EMPLEADO, COD_PERIODO, FECHA, PROMEDIO)
    SELECT ID_SECCION, CUENTA_ESTUDIANTE, NUM_EMPLEADO, COD_PERIODO, TO_DATE(SUBSTR(FECHA, 1, 10), 'YYYY-MM-DD'), PROMEDIO
    FROM EXT_EVALUACIONES
    WHERE TO_DATE(SUBSTR(FECHA, 1, 10), 'YYYY-MM-DD') >= v_fecha_inicio AND TO_DATE(SUBSTR(FECHA, 1, 10), 'YYYY-MM-DD') < v_fecha_fin + 1;
    COMMIT;
    P_LOG($$PLSQL_UNIT, 'SUCCESS', v_start_time, SYSDATE, 'ETL executed successfully: ' || TO_CHAR(v_fecha_inicio, 'YYYY-MM-DD') || ' a ' || TO_CHAR(v_fecha_fin, 'YYYY-MM-DD'));
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        P_LOG($$PLSQL_UNIT, 'ERROR', v_start_time, SYSDATE, 'ETL execution failed: ' || SQLERRM);
END;
/
