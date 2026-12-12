# Docker and Podman Image-Building Exercises

Work through these six exercises in order. You will build images from files you create or edit, run containers from those images, publish images to Docker Hub, and build an application with a multi-stage Dockerfile.

## What you will learn

- An **image** is a packaged template. A **container** is a running instance of an image.
- A **Dockerfile** describes how to build an image.
- A **registry** such as Docker Hub stores images so other computers can download them.
- A **multi-stage build** uses one stage to build an application and another stage to run it. The build tools do not need to be copied into the final image.

## Before you start

- Start Docker Desktop (or Docker Engine) and install Podman.
- Sign up for a Docker Hub account.
- Create two **public** Docker Hub repositories named `student-hello` and `student-web`. Replace `YOUR_DOCKERHUB_USERNAME` in commands with your Docker Hub username.
- For pushing images, create a Docker Hub access token with permission to write to your repositories. Use the token when a login command asks for your password. Do not put the token in a Dockerfile, command history, or this repository.
- Run the commands from the project root unless a step says otherwise.

Check that the tools are ready:

```bash
docker info
podman info
```

If either command cannot connect to its engine, start Docker Desktop or the Podman machine before continuing.

---

# Docker

## Exercise 1: Create and run your own image

### Goal

Change the sample app, build your own image, and run a container from it.

### Steps

1. Open `Docker-sample/app.js` and change the response text to a message of your choice. Save the file.
2. Read `Docker-sample/Dockerfile`. Notice the base image, working directory, files copied into the image, exposed port, and startup command.
3. From the project root, build your image:

```bash
docker build -t student-hello:1.0 ./Docker-sample
```

4. Confirm the image was created:

```bash
docker images
```

5. Start a container from your image:

```bash
docker run -d --name student-hello-container -p 3000:3000 student-hello:1.0
```

6. Visit <http://localhost:3000> or check the response in your terminal:

```bash
curl http://localhost:3000
```

7. Check the container and its logs:

```bash
docker ps
docker logs student-hello-container
```

### Check your understanding

- Which command built the image, and which command created the container?
- Which side of `3000:3000` is the computer's port?
- Does changing `app.js` update an already-built image? What would you need to do?

## Exercise 2: Publish your image to Docker Hub and run the published copy

### Goal

Tag your image with your Docker Hub account, push it to a registry, then pull and run that published image.

### Steps

1. Make sure Exercise 1 works. Replace `YOUR_DOCKERHUB_USERNAME` below with your actual Docker Hub username.
2. Add a Docker Hub name and tag to the image. The tag `1.0` is a version label:

```bash
docker tag student-hello:1.0 YOUR_DOCKERHUB_USERNAME/student-hello:1.0
```

3. Sign in. When prompted, use your Docker Hub username and access token:

```bash
docker login --username YOUR_DOCKERHUB_USERNAME
```

4. Upload the image:

```bash
docker push YOUR_DOCKERHUB_USERNAME/student-hello:1.0
```

5. Confirm that the `1.0` tag appears in your `student-hello` repository on Docker Hub.
6. Remove the local container and image tags to prove that the next run uses the registry copy:

```bash
docker stop student-hello-container
docker rm student-hello-container
docker image rm student-hello:1.0 YOUR_DOCKERHUB_USERNAME/student-hello:1.0
```

7. Download the image from Docker Hub and start a container from it:

```bash
docker pull YOUR_DOCKERHUB_USERNAME/student-hello:1.0
docker run -d --name student-hello-pulled -p 3001:3000 YOUR_DOCKERHUB_USERNAME/student-hello:1.0
```

8. Visit <http://localhost:3001> and confirm that your custom message appears.
9. When finished, stop and remove the container and sign out:

```bash
docker stop student-hello-pulled
docker rm student-hello-pulled
docker logout
```

### Check your understanding

- Why does an image name include your username when you push it?
- What is the difference between `docker push` and `docker pull`?
- What does the `1.0` tag help you identify?

## Exercise 3: Write and run a multi-stage Java image

### Goal

Create a multi-stage image for this project's Spring Boot application. Maven builds the JAR in the first stage; the smaller Java runtime image runs it in the final stage.

### Steps

1. Create a file named `Docker-sample/Dockerfile.multistage`.
2. Add the following Dockerfile:

```dockerfile
FROM maven:3.9.9-eclipse-temurin-21 AS build

WORKDIR /workspace
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
RUN mvn -B -q clean package -DskipTests

FROM eclipse-temurin:21-jre

WORKDIR /app
COPY --from=build /workspace/target/address-book.jar /app/address-book.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/address-book.jar"]
```

3. Build from the project root. The final `.` is important: it makes the project root (which contains `pom.xml` and `src/`) the build context.

```bash
docker build -f Docker-sample/Dockerfile.multistage -t address-book-multistage:1.0 .
```

4. Inspect the built image and its layers:

```bash
docker images address-book-multistage:1.0
docker history address-book-multistage:1.0
```

5. The address book needs PostgreSQL. If you have not already configured the project, copy the example environment file and replace the example password with a local-only password. Use the same password for both PostgreSQL and the app:

```bash
cp .env.example .env
```

6. Start the project's database and wait until it is healthy:

```bash
docker compose up -d --wait addressbook-db
```

7. Run your image on the Compose network so it can reach PostgreSQL by the name `addressbook-db`:

```bash
docker run -d --name addressbook-multistage-container \
  --network addressbook-compose-network \
  --env-file .env \
  -e SPRING_PROFILES_ACTIVE=docker \
  -e SPRING_DATASOURCE_URL=jdbc:postgresql://addressbook-db:5432/addressbook \
  -p 8080:8080 \
  address-book-multistage:1.0
```

8. Check the app health:

```bash
curl http://localhost:8080/actuator/health
```

9. Stop and remove the app container when finished. The database and its data volume are managed separately by Compose:

```bash
docker stop addressbook-multistage-container
docker rm addressbook-multistage-container
docker compose down
```

### Check your understanding

- Which stage installs and runs Maven?
- What does `COPY --from=build` copy, and where does it copy it?
- Why does the final stage use a JRE rather than the Maven image?
- Why does the app connect to `addressbook-db`, not `localhost`?

---

# Podman

Podman uses Dockerfile syntax too. The commands below use the `podman` command and a different sample app and host ports so they can be practiced separately from the Docker exercises.

## Exercise 4: Create and run your own Podman image

### Goal

Customize the sample web page, build an image with Podman, and run a container from it.

### Steps

1. Open `podman-sample/index.html` and change its heading and paragraph to your own text. Save the file.
2. Read `podman-sample/Dockerfile`. It copies your page into an Nginx image.
3. From the project root, build your image:

```bash
podman build -t student-web:1.0 ./podman-sample
```

4. Confirm that it exists:

```bash
podman images
```

5. Run a container:

```bash
podman run -d --name student-web-container -p 8081:80 student-web:1.0
```

6. Visit <http://localhost:8081> or inspect the response:

```bash
curl http://localhost:8081
```

7. List the running container and check its logs:

```bash
podman ps
podman logs student-web-container
```

### Check your understanding

- Which files from `podman-sample` are included in the image?
- What does `-p 8081:80` connect?
- What would you do after editing the HTML if you want the change in a new container?

## Exercise 5: Publish your Podman image to Docker Hub

### Goal

Push your image to Docker Hub and then pull and run the registry copy.

### Steps

1. Replace `YOUR_DOCKERHUB_USERNAME` with your Docker Hub username.
2. Tag your image with your Docker Hub account and repository:

```bash
podman tag student-web:1.0 docker.io/YOUR_DOCKERHUB_USERNAME/student-web:1.0
```

3. Sign in. Use your Docker Hub access token when prompted for a password:

```bash
podman login --username YOUR_DOCKERHUB_USERNAME docker.io
```

4. Push your image:

```bash
podman push docker.io/YOUR_DOCKERHUB_USERNAME/student-web:1.0
```

5. Confirm the tag appears in your `student-web` repository on Docker Hub.
6. Remove the running container and local image tags:

```bash
podman stop student-web-container
podman rm student-web-container
podman rmi student-web:1.0 docker.io/YOUR_DOCKERHUB_USERNAME/student-web:1.0
```

7. Pull the published image and run it using a different host port:

```bash
podman pull docker.io/YOUR_DOCKERHUB_USERNAME/student-web:1.0
podman run -d --name student-web-pulled -p 8082:80 docker.io/YOUR_DOCKERHUB_USERNAME/student-web:1.0
```

8. Visit <http://localhost:8082> and confirm your custom page appears.
9. Stop and remove the container, then sign out:

```bash
podman stop student-web-pulled
podman rm student-web-pulled
podman logout docker.io
```

### Check your understanding

- How does the registry-qualified image name identify the account and repository?
- Why did you remove the local image before pulling it?
- Can someone else pull this image if your Docker Hub repository is public?

## Exercise 6: Create and run a multi-stage Podman image

### Goal

Create a multi-stage image where one stage prepares a web page and the final Nginx stage serves only the prepared page.

### Steps

1. Create `podman-sample/Dockerfile.multistage`.
2. Add these instructions:

```dockerfile
FROM alpine:3.21 AS build

WORKDIR /site
COPY index.html .
RUN sed 's/Podman V2/Podman Multi-stage/g' index.html > index-built.html

FROM docker.io/library/nginx:alpine

COPY --from=build /site/index-built.html /usr/share/nginx/html/index.html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

3. Build the image from the project root:

```bash
podman build -f podman-sample/Dockerfile.multistage -t student-web-multistage:1.0 podman-sample
```

4. Inspect the image and its build history:

```bash
podman images student-web-multistage:1.0
podman history student-web-multistage:1.0
```

5. Start a container:

```bash
podman run -d --name student-web-multistage-container -p 8083:80 student-web-multistage:1.0
```

6. Visit <http://localhost:8083>. The heading and page text should say `Podman Multi-stage`.
7. Stop and remove the container:

```bash
podman stop student-web-multistage-container
podman rm student-web-multistage-container
```

### Check your understanding

- Which stage changes the page?
- Which stage serves the page?
- Why does the final stage copy only `index-built.html` instead of copying the entire build stage?

---

## Command comparison

| Task | Docker | Podman |
|---|---|---|
| Build an image | `docker build -t name:tag .` | `podman build -t name:tag .` |
| List images | `docker images` | `podman images` |
| Run a container | `docker run ... image` | `podman run ... image` |
| Push to Docker Hub | `docker push account/repository:tag` | `podman push docker.io/account/repository:tag` |
| Pull from Docker Hub | `docker pull account/repository:tag` | `podman pull docker.io/account/repository:tag` |
| List containers | `docker ps` | `podman ps` |
| Stop a container | `docker stop name` | `podman stop name` |
| Remove a container | `docker rm name` | `podman rm name` |
