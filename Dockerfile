# Cross compile example package

FROM arm64v8/ros:humble AS base-packages

RUN --mount=target=/var/lib/apt/lists,type=cache,sharing=locked \
    --mount=target=/var/cache/apt,type=cache,sharing=locked \
    apt-get update && apt-get -y --no-install-recommends install \
        git cmake build-essential curl

WORKDIR /ws
COPY libmavsdk-dev_3.10.1_debian12_arm64.deb .
RUN dpkg -i ./libmavsdk-dev_3.10.1_debian12_arm64.deb
# Update to mount all your package.xml's to install build time dependencies
# RUN --mount=type=bind,source=./hello_world_package/package.xml,target=./hello_world_package/package.xml,readonly \
#     apt-get update && \
#     rosdep update && \
#     rosdep install --from-paths . --ignore-src -y
# RUN wget https://github.com/mavlink/MAVSDK/releases/download/v3.0.0/libmavsdk-dev_3.0.0_ubuntu24.04_amd64.deb


# Emulated build (not cross compile)
FROM base-packages AS build

RUN --mount=type=bind,source=.,target=.,rw \
    . /opt/ros/humble/setup.sh && colcon build --packages-up-to hello_world_package