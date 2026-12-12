#!/usr/bin/env bash
# Exporta los CSV que necesita Persona A para las evaluaciones de Mongo.
# Uso (Git Bash, desde esta carpeta):  bash exportar_csv.sh
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p export
docker exec citus-coordinator psql -U postgres -d matricula -c "\copy (SELECT id_seccion, cod_periodo, num_empleado, cod_asignatura FROM seccion ORDER BY id_seccion) TO STDOUT WITH CSV HEADER" > export/secciones.csv
docker exec citus-coordinator psql -U postgres -d matricula -c "\copy (SELECT id_seccion, cuenta_estudiante FROM matricula WHERE estado = 'MATRICULADO' ORDER BY id_seccion, cuenta_estudiante) TO STDOUT WITH CSV HEADER" > export/matriculas.csv
wc -l export/*.csv
