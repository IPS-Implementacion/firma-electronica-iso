FROM quay.io/wildfly/wildfly:35.0.1.Final-jdk17

# Temporary copy driver for offline CLI configuration
COPY --chown=jboss:root postgresql-42.7.2.jar /tmp/postgresql-42.7.2.jar

# Run offline CLI command to register PostgreSQL JDBC driver as a module
RUN /opt/jboss/wildfly/bin/jboss-cli.sh --command="module add --name=org.postgresql --resources=/tmp/postgresql-42.7.2.jar --dependencies=javax.api,javax.transaction.api"

# Copy custom standalone.xml configuration
COPY --chown=jboss:root standalone.xml /opt/jboss/wildfly/standalone/configuration/standalone.xml

# Copy WAR deployments
COPY --chown=jboss:root api.war /opt/jboss/wildfly/standalone/deployments/api.war
COPY --chown=jboss:root servicio.war /opt/jboss/wildfly/standalone/deployments/servicio.war

# Clean up tmp jar
USER root
RUN rm /tmp/postgresql-42.7.2.jar
USER jboss

EXPOSE 8080 9990

CMD ["/opt/jboss/wildfly/bin/standalone.sh", "-b", "0.0.0.0", "-bmanagement", "0.0.0.0"]
