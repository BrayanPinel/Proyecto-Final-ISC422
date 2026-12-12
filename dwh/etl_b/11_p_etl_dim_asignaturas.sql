/* Requisito 7, ETL 11 (volatil): dimension de asignaturas con su departamento y facultad aplanados en una sola fila */
CREATE OR REPLACE PROCEDURE C##DWH.P_ETL_DIM_ASIGNATURAS AS
    v_start_time DATE := SYSDATE;
    v_filas NUMBER;
BEGIN
    DELETE FROM TBL_DIM_ASIGNATURAS;
    INSERT INTO TBL_DIM_ASIGNATURAS (COD_ASIGNATURA, ASIGNATURA, TIPO, COD_DEPARTAMENTO, DEPARTAMENTO, FACULTAD, UNIDADES_VALORATIVAS) SELECT a."cod_asignatura", a."nombre", CASE WHEN TO_CHAR(a."nombre") LIKE 'Laboratorio%' THEN 'Laboratorio' ELSE 'Teorica' END, a."cod_departamento", a."departamento", a."facultad", a."unidades_valorativas" FROM "public"."v_dwh_asignatura"@LNK_MATRICULA a;
    v_filas := SQL%ROWCOUNT;
    COMMIT;
    P_LOG($$PLSQL_UNIT, 'SUCCESS', v_start_time, SYSDATE, 'ETL executed successfully. Filas: ' || v_filas);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        P_LOG($$PLSQL_UNIT, 'ERROR', v_start_time, SYSDATE, 'ETL execution failed: ' || SQLERRM);
END;
/
