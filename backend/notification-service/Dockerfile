FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY backend/ backend/
RUN mvn -f backend/pom.xml -pl notification-service -am package -DskipTests

FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /app/backend/notification-service/target/notification-service-0.0.1-SNAPSHOT.jar app.jar
EXPOSE 8083
ENTRYPOINT ["java", "-jar", "app.jar"]
