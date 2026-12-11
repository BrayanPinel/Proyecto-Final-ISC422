FROM gvenzl/oracle-xe:21-full
USER root
RUN microdnf install -y unixODBC postgresql-odbc krb5-libs openssl && microdnf clean all
RUN curl -fsSL https://fastdl.mongodb.org/tools/db/mongodb-database-tools-rhel88-x86_64-100.20.1.tgz | tar -xz -C /tmp && cp /tmp/mongodb-database-tools-*/bin/mongoexport /usr/bin/ && rm -rf /tmp/mongodb-database-tools-* && /usr/bin/mongoexport --version
USER oracle
