#!/bin/bash
# Configura el gateway dg4odbc del DWH hacia Citus. Ejecutar como root y despues recargar el listener como oracle:
#   docker cp dwh/gateway/configurar_gateway.sh dwh:/tmp/configurar_gateway.sh
#   docker exec -u root dwh bash /tmp/configurar_gateway.sh
#   docker exec dwh lsnrctl reload
# Se puede correr varias veces. Repetirlo si se recrea el contenedor dwh.
# HS_LANGUAGE va en WE8ISO8859P1: con AL32UTF8, dg4odbc le pasa el nombre del DSN mal codificado a unixODBC (error IM002).
set -e
cat > /etc/odbc.ini <<'EOF'
[PG_MATRICULA]
Driver     = /usr/lib64/psqlodbcw.so
Servername = citus-coordinator
Port       = 5432
Database   = matricula
Username   = postgres
Password   = Admin123
EOF
sed -i '/^\[ODBC\]/,$d' /etc/odbcinst.ini
for d in /opt/oracle/product/21c/dbhomeXE/hs/admin /opt/oracle/homes/OraDBHome21cXE/hs/admin; do
cat > "$d/initPG_MATRICULA.ora" <<'EOF'
HS_FDS_CONNECT_INFO = PG_MATRICULA
HS_FDS_SHAREABLE_NAME = /usr/lib64/libodbc.so
HS_FDS_TRACE_LEVEL = OFF
HS_LANGUAGE = AMERICAN_AMERICA.WE8ISO8859P1
HS_NLS_NCHAR = UCS2
set ODBCINI = /etc/odbc.ini
EOF
chown oracle:oinstall "$d/initPG_MATRICULA.ora"
done
CFG=/opt/oracle/oradata/dbconfig/XE
grep -q "SID_NAME = PG_MATRICULA" "$CFG/listener.ora" || cat >> "$CFG/listener.ora" <<'EOF'

SID_LIST_LISTENER =
  (SID_LIST =
    (SID_DESC =
      (SID_NAME = PG_MATRICULA)
      (ORACLE_HOME = /opt/oracle/product/21c/dbhomeXE)
      (PROGRAM = dg4odbc)
      (ENVS = "LD_LIBRARY_PATH=/usr/lib64:/opt/oracle/product/21c/dbhomeXE/lib,ODBCINI=/etc/odbc.ini,ODBCSYSINI=/etc")
    )
  )
EOF
grep -q "^PG_MATRICULA" "$CFG/tnsnames.ora" || cat >> "$CFG/tnsnames.ora" <<'EOF'

PG_MATRICULA =
  (DESCRIPTION =
    (ADDRESS = (PROTOCOL = TCP)(HOST = localhost)(PORT = 1521))
    (CONNECT_DATA = (SID = PG_MATRICULA))
    (HS = OK)
  )
EOF
echo "Gateway configurado. Falta: docker exec dwh lsnrctl reload"
