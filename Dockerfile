# Cross compile example package

FROM arm64v8/ros:humble AS base-packages

RUN --mount=target=/var/lib/apt/lists,type=cache,sharing=locked \
    --mount=target=/var/cache/apt,type=cache,sharing=locked \
    apt-get update && apt-get -y --no-install-recommends install \
        git cmake build-essential

WORKDIR /ws
# Update to mount all your package.xml's to install build time dependencies
RUN --mount=type=bind,source=./micro-ROS-Agent/micro_ros_agent/package.xml,target=./micro-ROS-Agent/micro_ros_agent/package.xml,readonly \
    apt-get update && \
    rosdep update && \
    rosdep install --from-paths . --ignore-src -y && \
    apt-get -y --no-install-recommends install ros-humble-fastcdr

# Emulated build (not cross compile)
FROM base-packages AS build

RUN --mount=type=bind,source=.,target=.,rw \
    . /opt/ros/humble/setup.sh && colcon build