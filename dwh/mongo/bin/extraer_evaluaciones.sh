#!/bin/bash
/usr/bin/mongoexport --quiet --uri="mongodb://mongo:27017/evaluacion" --collection=evaluaciones --type=csv --noHeaderLine --fields=id_seccion,cod_periodo,num_empleado,cuenta_estudiante,fecha,promedio
