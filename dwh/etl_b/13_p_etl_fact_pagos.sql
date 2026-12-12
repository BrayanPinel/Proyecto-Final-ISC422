/* Requisito 7, ETL 13 (incremental): pagos desde el dia siguiente al ultimo cargado hasta ayer. Si el DWH esta vacio empieza en la fecha minima de la fuente. Se filtra por el dia como numero AAAAMMDD para no perder las filas del ultimo dia que tienen hora */
CREATE OR REPLACE PROCEDURE C##DWH.P_ETL_FACT_PAGOS AS
    v_start_time DATE := SYSDATE;
    v_fecha_inicio DATE;
    v_fecha_fin DATE := TRUNC(SYSDATE - 1);
    v_dia_inicio NUMBER;
    v_dia_fin NUMBER;
    v_filas NUMBER;
BEGIN
    SELECT TRUNC(MAX(FECHA_PAGO)) + 1 INTO v_fecha_inicio FROM TBL_FACT_PAGOS;

    IF v_fecha_inicio IS NULL THEN
        SELECT TO_DATE(TO_CHAR(MIN(a."dia")), 'YYYYMMDD') INTO v_fecha_inicio FROM "public"."v_dwh_pago"@LNK_MATRICULA a;
    END IF;

    v_dia_inicio := TO_NUMBER(TO_CHAR(v_fecha_inicio, 'YYYYMMDD'));
    v_dia_fin := TO_NUMBER(TO_CHAR(v_fecha_fin, 'YYYYMMDD'));
    INSERT INTO TBL_FACT_PAGOS (ID_PAGO, CUENTA_ESTUDIANTE, COD_CARRERA, COD_PERIODO, FECHA, FECHA_PAGO, CONCEPTO, METODO, ESTADO, MONTO) SELECT a."id_pago", a."cuenta_estudiante", a."cod_carrera", a."cod_periodo", TRUNC(a."fecha_pago"), a."fecha_pago", a."concepto", a."metodo", a."estado", a."monto" FROM "public"."v_dwh_pago"@LNK_MATRICULA a WHERE a."dia" BETWEEN v_dia_inicio AND v_dia_fin;
    v_filas := SQL%ROWCOUNT;
    COMMIT;
    P_LOG($$PLSQL_UNIT, 'SUCCESS', v_start_time, SYSDATE, 'ETL executed successfully. Filas: ' || v_filas || ', del ' || TO_CHAR(v_fecha_inicio, 'YYYY-MM-DD') || ' al ' || TO_CHAR(v_fecha_fin, 'YYYY-MM-DD'));
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        P_LOG($$PLSQL_UNIT, 'ERROR', v_start_time, SYSDATE, 'ETL execution failed: ' || SQLERRM);
END;
/
