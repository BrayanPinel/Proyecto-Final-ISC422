#!/usr/bin/env bash
# Crea la BD de matricula desde cero en el cluster Citus con los datos del respaldo
# (los mismos que usan los CSV de Mongo).
# Uso (Git Bash, desde esta carpeta):  bash cargar_todo.sh
# Para generar datos NUEVOS al azar: copiar los CSV de planilla a /tmp/datos/ del coordinador y correr 03_datos.sql
# en lugar del respaldo. Eso deja desactualizados los CSV de Mongo.
set -euo pipefail
cd "$(dirname "$0")"
export MSYS_NO_PATHCONV=1
PSQL="docker exec -i citus-coordinator psql -U postgres -d matricula -q -v ON_ERROR_STOP=1"
$PSQL -At -c "SELECT COUNT(*) FROM citus_get_active_worker_nodes()" | grep -q 2 || $PSQL < 00_cluster.sql
for f in 01_ddl.sql 02_distribucion.sql; do echo "== $f"; $PSQL < $f; done
echo "== respaldo"; bash restaurar_datos.sh
echo "== 04_vistas_dwh.sql"; $PSQL < 04_vistas_dwh.sql 2>/dev/null
