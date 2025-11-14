# Docker ROS Base Images

This repository provides Docker base images for two popular ROS distributions and ROS2 Humble with optional CUDA support.

- **ROS Noetic (Ubuntu Focal)**
- **ROS2 Humble (Ubuntu Jammy)**

These images are suitable for building and running ROS applications in isolated, reproducible environments.

## Repository layout

- [Dockerfile_ros_noetic](Dockerfile_ros_noetic) — ROS Noetic (Ubuntu 20.04) base image.
- [Dockerfile_ros2_humble](Dockerfile_ros2_humble) — ROS2 Humble (Ubuntu 22.04) base image.
- [Dockerfile_ros2_with_cuda](Dockerfile_ros2_with_cuda) — ROS2 Humble base image built on NVIDIA CUDA image (configurable via build args).
- `vscode_devcontainer_template/` — VS Code devcontainer template:
  - [vscode_devcontainer_template/.devcontainer/devcontainer.json](vscode_devcontainer_template/.devcontainer/devcontainer.json)
  - [vscode_devcontainer_template/docker/Dockerfile](vscode_devcontainer_template/docker/Dockerfile)
  - [vscode_devcontainer_template/docker/docker-compose.yml](vscode_devcontainer_template/docker/docker-compose.yml)
  - [vscode_devcontainer_template/docker/entrypoint.sh](vscode_devcontainer_template/docker/entrypoint.sh)

## Quick build commands

### ROS2 Humble (Jammy) Full Desktop
```bash
docker build -t my_ros2_humble:full_desktop -f Dockerfile_ros2_humble .
```

If you want the CUDA-based image:
```bash
docker build -t my_ros2_humble:full_desktop_with_cuda \
  --build-arg UBUNTU_MAJOR=22 --build-arg UBUNTU_MINOR=04 \
  --build-arg CUDA_MAJOR=12 --build-arg CUDA_MINOR=8 --build-arg CUDA_PATCH=1 \
  -f Dockerfile_ros2_with_cuda .
```
The CUDA Dockerfile supports build-time arguments: `UBUNTU_MAJOR`, `UBUNTU_MINOR`, `CUDA_MAJOR`, `CUDA_MINOR`, `CUDA_PATCH`. See [Dockerfile_ros2_with_cuda](Dockerfile_ros2_with_cuda).

**Note:** Currently, ROS2 support is for Humble only, so the CUDA image must use Ubuntu 22.04 (UBUNTU_MAJOR=22, UBUNTU_MINOR=04). However, different CUDA versions can be specified via CUDA_MAJOR, CUDA_MINOR, and CUDA_PATCH.

### ROS Noetic (Focal) Full Desktop

```bash
docker build -t my_ros_noetic:full_desktop_focal -f Dockerfile_ros_noetic .
```

## Using the VS Code devcontainer template

1. Copy the template into your project root:
```bash
cp -r vscode_devcontainer_template/* <your-project>/
```
2. Open the project in VS Code and "Reopen in Container". The devcontainer configuration uses:
   - [devcontainer.json](vscode_devcontainer_template/.devcontainer/devcontainer.json) which references the compose file: [docker-compose.yml](vscode_devcontainer_template/docker/docker-compose.yml)
   - The compose service name is `ros2_container` and uses the dockerfile at [vscode_devcontainer_template/docker/Dockerfile](vscode_devcontainer_template/docker/Dockerfile).

3. The devcontainer runs the post create command configured in devcontainer.json:
   - `postCreateCommand`: /home/docker/ros2_ws/docker/entrypoint.sh
   - This file is provided in the template at [vscode_devcontainer_template/docker/entrypoint.sh](vscode_devcontainer_template/docker/entrypoint.sh). It will run `rosdep` install on the workspace `src` (if present) and then execute the passed command.

4. The default non-root user created by the Dockerfiles is `docker` (UID/GID default 1000). See how the user is created in:
   - [Dockerfile_ros2_humble](Dockerfile_ros2_humble)
   - [Dockerfile_ros2_with_cuda](Dockerfile_ros2_with_cuda)
   - [Dockerfile_ros_noetic](Dockerfile_ros_noetic)

5. Recommended VS Code extensions included in the devcontainer config:
   - Python and Pylance, CMake Tools, and RDE pack: see [devcontainer.json](vscode_devcontainer_template/.devcontainer/devcontainer.json).

## Volumes, X11 and GPU notes

- The devcontainer compose mounts the project root into the container workspace:
  - volume mapping: `- ..:/home/docker/ros2_ws/` (see [docker-compose.yml](vscode_devcontainer_template/docker/docker-compose.yml)).

- GUI / X11:
  - The compose file shares `/tmp/.X11-unix` and passes `DISPLAY` environment variable. On the host, you may need to allow the container to connect to X server (e.g., `xhost +local:docker`).

- NVIDIA GPU:
  - To enable GPU support, install NVIDIA Container Toolkit on the host and enable the runtime or use `--gpus` in newer Docker versions.
  - Example env vars in compose (commented): `NVIDIA_VISIBLE_DEVICES`, `NVIDIA_DRIVER_CAPABILITIES`. See [docker-compose.yml](vscode_devcontainer_template/docker/docker-compose.yml).
  - For CUDA-enabled images, build using [Dockerfile_ros2_with_cuda](Dockerfile_ros2_with_cuda) and pass build args as needed.

## Customization & Troubleshooting

- User UID/GID:
  - Default user is `docker` with UID/GID 1000. If your host user has different UID/GID, adjust the Dockerfile ARGs (`USER_UID`, `USER_GID`) and rebuild to avoid permission issues on mounted volumes. See each Dockerfile where these ARGs are used:
    - [Dockerfile_ros2_humble](Dockerfile_ros2_humble)
    - [Dockerfile_ros2_with_cuda](Dockerfile_ros2_with_cuda)
    - [Dockerfile_ros_noetic](Dockerfile_ros_noetic)

- If VS Code cannot attach:
  - Check `docker-compose.yml` service name matches devcontainer.json `"service": "ros2_container"` (see [devcontainer.json](vscode_devcontainer_template/.devcontainer/devcontainer.json) and [docker-compose.yml](vscode_devcontainer_template/docker/docker-compose.yml)).
  - Ensure the docker daemon is running and you have permissions to access it.

## Contributing / Extending

- To add other ROS distros or variants, add a Dockerfile at repo root and document it in this README.
- For different CUDA or Ubuntu versions, change build args when building [Dockerfile_ros2_with_cuda](Dockerfile_ros2_with_cuda).
