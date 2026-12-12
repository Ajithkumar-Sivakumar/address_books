# Docker and Podman Image Exercises

These exercises teach the difference between an **image** and a **running container**. An image is a saved application package, while a container is a running instance of that image.

## Prerequisites

- Start Docker Desktop or Docker Engine.
- Install and start Podman.
- Open a terminal in the project root folder:

```bash
cd /Users/official/Documents/address_books
```

Docker and Podman commands are similar. The main difference is the command name: `docker` or `podman`.

---

# Docker Exercises

## Docker Exercise 1: Build and run a Node.js image

### Goal

Understand how Docker builds an image from a Dockerfile and starts a container from that image.

### Steps

1. Change to the Docker sample folder:

```bash
cd Docker-sample
```

2. Build an image named `hello-node` with tag `1.0`:

```bash
docker build -t hello-node:1.0 .
```

3. Confirm that Docker saved the image:

```bash
docker images
```

4. Start a container named `hello-node-container`:

```bash
docker run -d --name hello-node-container -p 3000:3000 hello-node:1.0
```

5. Open <http://localhost:3000> or run:

```bash
curl http://localhost:3000
```

Expected response:

```text
Hello, Ashwin!
```

### What you learned

- `docker build` creates an image.
- `docker run` creates and starts a container.
- `-p 3000:3000` maps host port 3000 to container port 3000.

## Docker Exercise 2: Run the image on a different host port

### Goal

Learn that the container port and host port can be different.

### Steps

1. Run another container from the same image:

```bash
docker run -d --name hello-node-port-8080 -p 8080:3000 hello-node:1.0
```

2. Open <http://localhost:8080> or run:

```bash
curl http://localhost:8080
```

3. List both running containers:

```bash
docker ps
```

### What you learned

- One image can create many containers.
- `-p 8080:3000` sends host port 8080 to container port 3000.
- Containers can run at the same time when their host ports are different.

## Docker Exercise 3: Inspect, stop, and remove a Docker container

### Goal

Learn the basic container lifecycle and cleanup commands.

### Steps

1. View container logs:

```bash
docker logs hello-node-container
```

2. Inspect the container:

```bash
docker inspect hello-node-container
```

3. Stop both containers:

```bash
docker stop hello-node-container hello-node-port-8080
```

4. Remove both containers:

```bash
docker rm hello-node-container hello-node-port-8080
```

5. Confirm that they are removed:

```bash
docker ps -a
```

6. Return to the project root:

```bash
cd ..
```

### What you learned

- `docker logs` shows application output.
- `docker inspect` shows container configuration.
- `docker stop` stops a container.
- `docker rm` deletes a stopped container.
- Removing a container does not remove its image.

---

# Podman Exercises

## Podman Exercise 1: Build and run an nginx image

### Goal

Understand how Podman uses a Docker-compatible Dockerfile to build and run an image.

### Steps

1. Change to the Podman sample folder:

```bash
cd podman-sample
```

2. Build an image named `podman-nginx` with tag `1.0`:

```bash
podman build -t podman-nginx:1.0 .
```

3. Confirm that the image exists:

```bash
podman images
```

4. Start a container named `podman-nginx-container`:

```bash
podman run -d --name podman-nginx-container -p 8081:80 podman-nginx:1.0
```

5. Open <http://localhost:8081> or run:

```bash
curl http://localhost:8081
```

The page should display `Podman V2`.

### What you learned

- `podman build` creates an image from the Dockerfile.
- `podman run` creates and starts a container.
- Podman images contain the full application file set and runtime configuration.

## Podman Exercise 2: Run the Podman image with another name and port

### Goal

Practice creating a second container from the same image.

### Steps

1. Run a second container:

```bash
podman run -d --name podman-nginx-8082 -p 8082:80 podman-nginx:1.0
```

2. Open <http://localhost:8082> or run:

```bash
curl http://localhost:8082
```

3. List running containers:

```bash
podman ps
```

4. Compare the container names and host ports:

```bash
podman ps --format "table {{.Names}}\t{{.Ports}}\t{{.Status}}"
```

### What you learned

- Container names must be unique.
- One Podman image can produce multiple containers.
- Container ports and host ports can be mapped separately.

## Podman Exercise 3: Inspect, stop, and remove Podman containers

### Goal

Learn how to check and clean up Podman containers and images.

### Steps

1. View the logs for the first container:

```bash
podman logs podman-nginx-container
```

2. Inspect the container configuration:

```bash
podman inspect podman-nginx-container
```

3. Stop both containers:

```bash
podman stop podman-nginx-container podman-nginx-8082
```

4. Remove both containers:

```bash
podman rm podman-nginx-container podman-nginx-8082
```

5. Confirm that the containers are gone:

```bash
podman ps -a
```

6. Optionally remove the image:

```bash
podman rmi podman-nginx:1.0
```

7. Return to the project root:

```bash
cd ..
```

### What you learned

- `podman logs` shows container output.
- `podman inspect` shows the container's detailed configuration.
- `podman stop` stops containers.
- `podman rm` removes containers.
- `podman rmi` removes an image when no container is using it.

## Final Docker and Podman comparison

| Task | Docker | Podman |
|---|---|---|
| Build an image | `docker build -t name:tag .` | `podman build -t name:tag .` |
| List images | `docker images` | `podman images` |
| Run a container | `docker run -d --name name -p host:container image` | `podman run -d --name name -p host:container image` |
| List containers | `docker ps` | `podman ps` |
| View logs | `docker logs container-name` | `podman logs container-name` |
| Stop a container | `docker stop container-name` | `podman stop container-name` |
| Remove a container | `docker rm container-name` | `podman rm container-name` |
| Remove an image | `docker rmi image-name:tag` | `podman rmi image-name:tag` |
