FROM maven:3.9.6-eclipse-temurin-21-alpine AS builder

WORKDIR /build

# Кэширование Maven-зависимостей
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Копирование исходников и сборка JAR
COPY src ./src
RUN mvn package -DskipTests && rm -f target/original-*.jar

# ==============================================================================
# Stage 2: Runtime (Запуск приложения)
# ==============================================================================
FROM eclipse-temurin:21-jre-alpine

WORKDIR /app

# Настройка безопасности: создание non-root пользователя
RUN addgroup -S appgroup && adduser -S appuser -G appgroup \
  && mkdir -p /app/db \
  && chown -R appuser:appgroup /app

# Копирование артефакта из этапа builder с установкой прав
COPY --from=builder --chown=appuser:appgroup /build/target/*.jar app.jar

# Переключение на непривилегированного пользователя
USER appuser

EXPOSE 8080

# Использование Exec-формы для корректного PID 1
ENTRYPOINT ["java", "-jar", "app.jar"]
