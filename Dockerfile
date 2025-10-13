FROM openjdk:21-jdk

WORKDIR /app

COPY muffin-wallet-server/build/libs/muffin-wallet-server-1.0.0.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java","-jar","app.jar"]
