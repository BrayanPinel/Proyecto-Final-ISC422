/* Prueba del formulario 1: departamentos */
DECLARE
    v_mensaje VARCHAR2(4000);
    v_codigo NUMBER;
BEGIN
    C##PLANILLA.PKG_DEPARTAMENTOS.P_GUARDAR_DEPARTAMENTO('AR', 'Arquitectura', 1, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Guardar AR: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_DEPARTAMENTOS.P_GUARDAR_DEPARTAMENTO('AR', 'Arquitectura', 1, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Guardar AR otra vez: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_DEPARTAMENTOS.P_ACTUALIZAR_DEPARTAMENTO('AR', 'Arquitectura y Diseno', 1, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Actualizar AR: ' || v_codigo || ' - ' || v_mensaje);
    DBMS_OUTPUT.PUT_LINE('Consultar AR: ' || C##PLANILLA.PKG_DEPARTAMENTOS.F_OBTENER_DEPARTAMENTO('AR'));
    C##PLANILLA.PKG_DEPARTAMENTOS.P_ELIMINAR_DEPARTAMENTO('AR', v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Eliminar AR: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_DEPARTAMENTOS.P_ELIMINAR_DEPARTAMENTO('IS', v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Eliminar IS: ' || v_codigo || ' - ' || v_mensaje);
END;
/

/* Prueba del formulario 2: docentes */
DECLARE
    v_num_empleado NUMBER;
    v_num_empleado_2 NUMBER;
    v_mensaje VARCHAR2(4000);
    v_codigo NUMBER;
BEGIN
    C##PLANILLA.PKG_DOCENTES.P_GUARDAR_DOCENTE(v_num_empleado, 'Laura', 'Mejia Zelaya', '0801-1990-90001', 'F', TO_DATE('1990-05-10', 'YYYY-MM-DD'), TO_DATE('2020-01-15', 'YYYY-MM-DD'), 'IS', 4, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Guardar Laura: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_DOCENTES.P_GUARDAR_DOCENTE(v_num_empleado_2, 'Pedro', 'Cruz Reyes', '0801-2010-90002', 'M', TO_DATE('2010-03-01', 'YYYY-MM-DD'), TO_DATE('2024-01-15', 'YYYY-MM-DD'), 'MM', 2, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Guardar Pedro (menor de edad): ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_DOCENTES.P_GUARDAR_DOCENTE(v_num_empleado_2, 'Pedro', 'Cruz Reyes', '0801-1985-90002', 'M', TO_DATE('1985-03-01', 'YYYY-MM-DD'), TO_DATE('2015-01-15', 'YYYY-MM-DD'), 'MM', 2, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Guardar Pedro: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_DOCENTES.P_ACTUALIZAR_DOCENTE(v_num_empleado, 'Laura', 'Mejia Zelaya', 'IS', 5, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Actualizar Laura a Titular II: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_DOCENTES.P_DESACTIVAR_DOCENTE(v_num_empleado_2, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Desactivar Pedro: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_DOCENTES.P_DESACTIVAR_DOCENTE(v_num_empleado_2, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Desactivar Pedro otra vez: ' || v_codigo || ' - ' || v_mensaje);
    DBMS_OUTPUT.PUT_LINE('Consultar Laura: ' || C##PLANILLA.PKG_DOCENTES.F_OBTENER_DOCENTE(v_num_empleado));
    DBMS_OUTPUT.PUT_LINE('Consultar Pedro: ' || C##PLANILLA.PKG_DOCENTES.F_OBTENER_DOCENTE(v_num_empleado_2));
END;
/

/* Prueba del formulario 3: contratos */
DECLARE
    v_num_empleado NUMBER;
    v_num_empleado_2 NUMBER;
    v_codigo_contrato NUMBER;
    v_codigo_contrato_2 NUMBER;
    v_mensaje VARCHAR2(4000);
    v_codigo NUMBER;
BEGIN
    SELECT NUM_EMPLEADO INTO v_num_empleado FROM C##PLANILLA.TBL_DOCENTES WHERE IDENTIDAD = '0801-1990-90001';
    SELECT NUM_EMPLEADO INTO v_num_empleado_2 FROM C##PLANILLA.TBL_DOCENTES WHERE IDENTIDAD = '0801-1985-90002';
    C##PLANILLA.PKG_CONTRATOS.P_GUARDAR_CONTRATO(v_codigo_contrato, v_num_empleado, '2026-3', 'Permanente', TO_DATE('2026-09-01', 'YYYY-MM-DD'), TO_DATE('2026-12-31', 'YYYY-MM-DD'), 40000, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Guardar contrato 2026-3: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_CONTRATOS.P_GUARDAR_CONTRATO(v_codigo_contrato_2, v_num_empleado, '2026-3', 'Permanente', TO_DATE('2026-09-01', 'YYYY-MM-DD'), TO_DATE('2026-12-31', 'YYYY-MM-DD'), 40000, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Guardar contrato 2026-3 otra vez: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_CONTRATOS.P_GUARDAR_CONTRATO(v_codigo_contrato_2, v_num_empleado, '2027-1', 'Permanente', TO_DATE('2027-04-30', 'YYYY-MM-DD'), TO_DATE('2027-01-01', 'YYYY-MM-DD'), 42000, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Guardar contrato con fechas al reves: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_CONTRATOS.P_GUARDAR_CONTRATO(v_codigo_contrato_2, v_num_empleado_2, '2026-3', 'Temporal', TO_DATE('2026-09-01', 'YYYY-MM-DD'), TO_DATE('2026-12-31', 'YYYY-MM-DD'), 22000, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Guardar contrato a docente inactivo: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_CONTRATOS.P_ACTUALIZAR_CONTRATO(v_codigo_contrato, 'Permanente', TO_DATE('2026-12-31', 'YYYY-MM-DD'), 41000, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Actualizar salario: ' || v_codigo || ' - ' || v_mensaje);
    DBMS_OUTPUT.PUT_LINE('Consultar: ' || C##PLANILLA.PKG_CONTRATOS.F_OBTENER_CONTRATO(v_codigo_contrato));
    C##PLANILLA.PKG_CONTRATOS.P_GUARDAR_CONTRATO(v_codigo_contrato_2, v_num_empleado, '2027-1', 'Permanente', TO_DATE('2027-01-01', 'YYYY-MM-DD'), TO_DATE('2027-04-30', 'YYYY-MM-DD'), 42000, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Guardar contrato 2027-1: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_CONTRATOS.P_ELIMINAR_CONTRATO(v_codigo_contrato_2, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Eliminar contrato 2027-1: ' || v_codigo || ' - ' || v_mensaje);
END;
/

/* Prueba del formulario 4: generacion de planilla (la generacion real de diciembre se hace aparte para el incremental) */
DECLARE
    v_cantidad NUMBER;
    v_monto NUMBER;
    v_mensaje VARCHAR2(4000);
    v_codigo NUMBER;
BEGIN
    C##PLANILLA.PKG_PLANILLAS.P_GENERAR_PLANILLA(TO_DATE('2026-11-20', 'YYYY-MM-DD'), v_cantidad, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Generar noviembre 2026: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_PLANILLAS.P_GENERAR_PLANILLA(TO_DATE('2030-01-20', 'YYYY-MM-DD'), v_cantidad, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Generar enero 2030: ' || v_codigo || ' - ' || v_mensaje);
    DBMS_OUTPUT.PUT_LINE('Consultar planilla 1: ' || C##PLANILLA.PKG_PLANILLAS.F_OBTENER_PLANILLA(1));
    SELECT MONTO INTO v_monto FROM C##PLANILLA.TBL_PLANILLA_DETALLE WHERE CODIGO_PLANILLA = 1 AND CODIGO_CONCEPTO = 4;
    C##PLANILLA.PKG_PLANILLAS.P_ACTUALIZAR_DETALLE(1, 4, v_monto, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Actualizar IHSS de la planilla 1: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_PLANILLAS.P_ACTUALIZAR_DETALLE(1, 4, -100, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Actualizar con monto negativo: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_PLANILLAS.P_ANULAR_PLANILLA(99999999, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Anular planilla que no existe: ' || v_codigo || ' - ' || v_mensaje);
END;
/

/* Prueba del formulario 5: conceptos de pago */
DECLARE
    v_codigo_concepto NUMBER;
    v_codigo_concepto_2 NUMBER;
    v_mensaje VARCHAR2(4000);
    v_codigo NUMBER;
BEGIN
    C##PLANILLA.PKG_CONCEPTOS_PAGO.P_GUARDAR_CONCEPTO(v_codigo_concepto, 'Bono por antiguedad', 'I', 5, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Guardar bono: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_CONCEPTOS_PAGO.P_GUARDAR_CONCEPTO(v_codigo_concepto_2, 'Concepto malo', 'X', 5, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Guardar con tipo X: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_CONCEPTOS_PAGO.P_ACTUALIZAR_CONCEPTO(v_codigo_concepto, 'Bono por antiguedad', 4, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Actualizar porcentaje: ' || v_codigo || ' - ' || v_mensaje);
    DBMS_OUTPUT.PUT_LINE('Consultar: ' || C##PLANILLA.PKG_CONCEPTOS_PAGO.F_OBTENER_CONCEPTO(v_codigo_concepto));
    C##PLANILLA.PKG_CONCEPTOS_PAGO.P_DESACTIVAR_CONCEPTO(v_codigo_concepto, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Desactivar bono: ' || v_codigo || ' - ' || v_mensaje);
    C##PLANILLA.PKG_CONCEPTOS_PAGO.P_DESACTIVAR_CONCEPTO(v_codigo_concepto, v_mensaje, v_codigo);
    DBMS_OUTPUT.PUT_LINE('Desactivar bono otra vez: ' || v_codigo || ' - ' || v_mensaje);
END;
/
