# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
FROM --platform=$BUILDPLATFORM maven:3.9.9-eclipse-temurin-17@sha256:f58d59b6273e785ac0a4477f6e9b5ba1d7731c75b906c0f7b34076f1851318cc AS build
WORKDIR /workspace
COPY pom.xml .
COPY src/ src/
RUN --mount=type=cache,target=/root/.m2 mvn --batch-mode --no-transfer-progress clean verify

FROM eclipse-temurin:17-jre-noble@sha256:b24150f4c4a11f4a8b3cc934f3da3b1b9c575982f3c6fa40eae945ca51bdcf62 AS runtime
WORKDIR /app
RUN install -d -o 10001 -g 10001 -m 0750 /app/data
COPY --from=build /workspace/target/url-shortener.jar ./url-shortener.jar
COPY config/application.properties ./config/application.properties
USER 10001:10001
ENTRYPOINT ["java", "-Djava.awt.headless=true", "-jar", "/app/url-shortener.jar"]
