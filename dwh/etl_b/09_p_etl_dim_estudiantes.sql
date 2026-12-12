/* Requisito 7, ETL 9 (volatil): dimension de estudiantes desde Citus. Se borra y se vuelve a cargar completa */
CREATE OR REPLACE PROCEDURE C##DWH.P_ETL_DIM_ESTUDIANTES AS
    v_start_time DATE := SYSDATE;
    v_filas NUMBER;
BEGIN
    DELETE FROM TBL_DIM_ESTUDIANTES;
    INSERT INTO TBL_DIM_ESTUDIANTES (CUENTA_ESTUDIANTE, NOMBRE_COMPLETO, SEXO, FECHA_NACIMIENTO, COD_CARRERA, CARRERA, ANIO_INGRESO, ESTADO) SELECT a."cuenta_estudiante", a."nombres" || ' ' || a."apellidos", CASE TO_CHAR(a."sexo") WHEN 'M' THEN 'Masculino' ELSE 'Femenino' END, a."fecha_nacimiento", a."cod_carrera", a."carrera", a."anio_ingreso", a."estado" FROM "public"."v_dwh_estudiante"@LNK_MATRICULA a;
    v_filas := SQL%ROWCOUNT;
    COMMIT;
    P_LOG($$PLSQL_UNIT, 'SUCCESS', v_start_time, SYSDATE, 'ETL executed successfully. Filas: ' || v_filas);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        P_LOG($$PLSQL_UNIT, 'ERROR', v_start_time, SYSDATE, 'ETL execution failed: ' || SQLERRM);
END;
/
