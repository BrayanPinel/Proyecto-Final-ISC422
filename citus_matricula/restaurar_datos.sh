#!/usr/bin/env bash
# Deja la BD de matricula con los datos exactos del respaldo (los mismos de los CSV de Mongo).
# Uso (Git Bash, desde esta carpeta), con las tablas ya creadas (00, 01 y 02):  bash restaurar_datos.sh
set -euo pipefail
cd "$(dirname "$0")"
export MSYS_NO_PATHCONV=1
PSQL="docker exec -i citus-coordinator psql -U postgres -d matricula -q -v ON_ERROR_STOP=1"
$PSQL -c "TRUNCATE calificacion, pago, matricula, estudiante, seccion, periodo, asignatura, carrera, departamento CASCADE" 2>/dev/null
gunzip -c respaldo/matricula_datos.sql.gz | $PSQL > /dev/null
$PSQL -c "ANALYZE"
$PSQL -At -c "SELECT (SELECT SUM(monto) FROM pago) || '|' || (SELECT COUNT(*) FROM matricula) || '|' || (SELECT SUM(nota) FROM calificacion)" > /tmp/huella_actual.txt
if diff -q <(tr -d '\r' < respaldo/huella.txt) <(tr -d '\r' < /tmp/huella_actual.txt) > /dev/null; then echo "Datos restaurados y verificados"; else echo "ERROR: los datos no coinciden con el respaldo"; exit 1; fi
