/* Horarios: volatiles a las 20:00, incrementales a la 01:00 (cargan hasta ayer completo) y cada minuto para la evidencia */
BEGIN
    DBMS_SCHEDULER.CREATE_SCHEDULE(schedule_name => 'INTERVALO_DIARIO', start_date => SYSDATE, repeat_interval => 'FREQ=DAILY;BYDAY=MON,TUE,WED,THU,FRI,SAT,SUN;BYHOUR=20;BYMINUTE=0;BYSECOND=0', comments => 'Ejecucion: todos los dias a las 20:00');
    DBMS_SCHEDULER.CREATE_SCHEDULE(schedule_name => 'INTERVALO_DIARIO_0100', start_date => SYSDATE, repeat_interval => 'FREQ=DAILY;BYHOUR=1;BYMINUTE=0;BYSECOND=0', comments => 'Ejecucion: todos los dias a la 01:00');
    DBMS_SCHEDULER.CREATE_SCHEDULE(schedule_name => 'INTERVALO_CADA_1_MINUTOS', start_date => SYSDATE, repeat_interval => 'FREQ=MINUTELY;INTERVAL=1', comments => 'Ejecucion: cada 1 minuto');
END;
/
/* Programas: que se ejecuta en cada job */
BEGIN
    DBMS_SCHEDULER.CREATE_PROGRAM(program_name => 'PROG_ETL_VOLATILES', program_type => 'PLSQL_BLOCK', program_action => 'BEGIN P_ETL_DIM_DEPARTAMENTOS; P_ETL_DIM_DOCENTES; P_ETL_DIM_CATEGORIAS_DOCENTE; P_ETL_DIM_TIEMPO; P_ETL_DIM_ESTUDIANTES; P_ETL_DIM_CARRERAS; P_ETL_DIM_ASIGNATURAS; P_ETL_AGG_COSTO_PLANILLA_DEPTO; P_ETL_AGG_EVALUACION_DOCENTE; P_ETL_AGG_MATRICULA_PERIODO_CARRERA; END;', enabled => TRUE, comments => 'ETL volatiles: 7 dimensiones y 3 agregados');
    DBMS_SCHEDULER.CREATE_PROGRAM(program_name => 'PROG_ETL_INCREMENTALES', program_type => 'PLSQL_BLOCK', program_action => 'BEGIN P_ETL_FACT_PLANILLA; P_ETL_FACT_EVALUACION_DOCENTE; P_ETL_FACT_MATRICULA; P_ETL_FACT_PAGOS; P_ETL_FACT_CALIFICACIONES; END;', enabled => TRUE, comments => 'ETL incrementales: 5 hechos');
    DBMS_SCHEDULER.CREATE_PROGRAM(program_name => 'PROG_ETL_MAESTRO', program_type => 'PLSQL_BLOCK', program_action => 'BEGIN P_ETL_MAESTRO; END;', enabled => TRUE, comments => 'Los 15 ETL en orden');
END;
/
/* Jobs: unen programa y horario. JOB_ETL_MAESTRO_MINUTO queda apagado y solo se enciende un rato para la captura */
BEGIN
    DBMS_SCHEDULER.CREATE_JOB(job_name => 'JOB_ETL_VOLATILES', program_name => 'PROG_ETL_VOLATILES', schedule_name => 'INTERVALO_DIARIO', enabled => TRUE, auto_drop => FALSE, comments => 'Carga diaria de dimensiones y agregados a las 20:00');
    DBMS_SCHEDULER.CREATE_JOB(job_name => 'JOB_ETL_INCREMENTALES', program_name => 'PROG_ETL_INCREMENTALES', schedule_name => 'INTERVALO_DIARIO_0100', enabled => TRUE, auto_drop => FALSE, comments => 'Carga diaria de hechos a la 01:00');
    DBMS_SCHEDULER.CREATE_JOB(job_name => 'JOB_ETL_MAESTRO_MINUTO', program_name => 'PROG_ETL_MAESTRO', schedule_name => 'INTERVALO_CADA_1_MINUTOS', enabled => FALSE, auto_drop => FALSE, comments => 'Los 15 ETL cada minuto, solo para la evidencia');
END;
/
/* Consultas de verificacion */
SELECT SCHEDULE_NAME, REPEAT_INTERVAL FROM ALL_SCHEDULER_SCHEDULES WHERE OWNER = 'C##DWH';
SELECT PROGRAM_NAME, ENABLED, COMMENTS FROM ALL_SCHEDULER_PROGRAMS WHERE OWNER = 'C##DWH';
SELECT JOB_NAME, PROGRAM_NAME, SCHEDULE_NAME, ENABLED, STATE, NEXT_RUN_DATE FROM ALL_SCHEDULER_JOBS WHERE OWNER = 'C##DWH';
