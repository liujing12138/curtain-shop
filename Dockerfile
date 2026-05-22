# 构建后端
FROM maven:3.9-eclipse-temurin-21 AS build-backend
WORKDIR /app
COPY backend/pom.xml .
RUN mvn dependency:go-offline -B
COPY backend/src ./src
RUN mvn package -DskipTests -B

# 构建前端
FROM node:21-alpine AS build-frontend
WORKDIR /app
COPY frontend/package.json frontend/package-lock.json* ./
RUN npm ci
COPY frontend/ .
RUN npm run build

# 运行环境
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# 从构建阶段复制产物
COPY --from=build-backend /app/target/*.jar app.jar
COPY --from=build-frontend /app/dist /app/dist

# 前端静态资源由后端提供服务
EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
