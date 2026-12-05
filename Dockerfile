# API image for Render (free plan: 0.1 CPU, 512 MB). Tests run in GitHub Actions, not here.
FROM eclipse-temurin:25-jdk AS build
WORKDIR /src
COPY mvnw pom.xml ./
COPY .mvn .mvn
COPY src src
COPY frontend/public/img/cookies frontend/public/img/cookies
RUN ./mvnw -B -q -DskipTests package && cp target/guiltFreeCookie-*.jar /src/app.jar

FROM eclipse-temurin:25-jre
RUN useradd --system --uid 10001 app && mkdir -p /app/uploads && chown -R app /app
WORKDIR /app
COPY --from=build --chown=app /src/app.jar app.jar
USER app
ENV UPLOAD_DIR=/app/uploads \
    JAVA_OPTS="-XX:MaxRAMPercentage=55 -XX:+UseSerialGC -XX:TieredStopAtLevel=1 -XX:ReservedCodeCacheSize=48m -XX:MaxMetaspaceSize=200m -Xss512k -XX:+ExitOnOutOfMemoryError"
EXPOSE 10000
ENTRYPOINT ["sh", "-c", "exec java $JAVA_OPTS -jar app.jar"]
