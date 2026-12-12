/* Requisito 7, ETL 12 (incremental): matriculas desde el dia siguiente a la ultima cargada hasta ayer. Si el DWH esta vacio empieza en la fecha minima de la fuente. Se filtra por el dia como numero AAAAMMDD para no perder las filas del ultimo dia que tienen hora */
CREATE OR REPLACE PROCEDURE C##DWH.P_ETL_FACT_MATRICULA AS
    v_start_time DATE := SYSDATE;
    v_fecha_inicio DATE;
    v_fecha_fin DATE := TRUNC(SYSDATE - 1);
    v_dia_inicio NUMBER;
    v_dia_fin NUMBER;
    v_filas NUMBER;
BEGIN
    SELECT TRUNC(MAX(FECHA_MATRICULA)) + 1 INTO v_fecha_inicio FROM TBL_FACT_MATRICULA;

    IF v_fecha_inicio IS NULL THEN
        SELECT TO_DATE(TO_CHAR(MIN(a."dia")), 'YYYYMMDD') INTO v_fecha_inicio FROM "public"."v_dwh_matricula"@LNK_MATRICULA a;
    END IF;

    v_dia_inicio := TO_NUMBER(TO_CHAR(v_fecha_inicio, 'YYYYMMDD'));
    v_dia_fin := TO_NUMBER(TO_CHAR(v_fecha_fin, 'YYYYMMDD'));
    INSERT INTO TBL_FACT_MATRICULA (ID_MATRICULA, CUENTA_ESTUDIANTE, COD_CARRERA, COD_ASIGNATURA, NUM_EMPLEADO, ID_SECCION, COD_PERIODO, FECHA, FECHA_MATRICULA, ESTADO, UNIDADES_VALORATIVAS, CANTIDAD) SELECT a."id_matricula", a."cuenta_estudiante", a."cod_carrera", a."cod_asignatura", a."num_empleado", a."id_seccion", a."cod_periodo", TRUNC(a."fecha_matricula"), a."fecha_matricula", a."estado", a."unidades_valorativas", 1 FROM "public"."v_dwh_matricula"@LNK_MATRICULA a WHERE a."dia" BETWEEN v_dia_inicio AND v_dia_fin;
    v_filas := SQL%ROWCOUNT;
    COMMIT;
    P_LOG($$PLSQL_UNIT, 'SUCCESS', v_start_time, SYSDATE, 'ETL executed successfully. Filas: ' || v_filas || ', del ' || TO_CHAR(v_fecha_inicio, 'YYYY-MM-DD') || ' al ' || TO_CHAR(v_fecha_fin, 'YYYY-MM-DD'));
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        P_LOG($$PLSQL_UNIT, 'ERROR', v_start_time, SYSDATE, 'ETL execution failed: ' || SQLERRM);
END;
/
