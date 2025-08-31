# x-ros
Cross compile toolchain for ROS 2 using a CMake sysroot

## Methodology

It is common for ROS 2 developers to write code on an amd64 architecture computer and target ARM64 platforms (Raspberry Pi or Nvidia Jetson).
C++ code needs to be cross compiled for these platforms usually because compilation on target is either not supported in by CI environments,
the packages take up too much memory to compile on the target.

The approach used here is as follows:

1. Install QEMU using docker
1. Use docker QEMU to invoke rosdep to install build dependencies for packages which creates a sysroot. This sysroot changes when you add/change your package.xml files
1. Export the docker container as a sysroot to the host
1. Install the arm64 compiler
1. Use the arm64 compiler and a CMake toolchain file to cross compile the application
1. Use rosdep on the target to install runtime binary dependencies
1. Copy the cross compiled binaries on to the target

## Instructions

First, install [QEMU](https://docs.docker.com/build/building/multi-platform/#install-qemu-manually)

```bash
docker run --privileged --rm tonistiigi/binfmt --install all
```
Then, check flags
```bash
 cat /proc/sys/fs/binfmt_misc/qemu-arm | grep flags
```

Check there is an "F"

Now build the dockerfile for arm64 using a [multiplatform build command](https://docs.docker.com/build/building/multi-platform/#build-multi-platform-images).
```bash
docker buildx build . --platform linux/arm64 --target base-packages -t micro_ros_agent
```

Create the sysroot from the docker images filesystem.
```bash
docker create --platform linux/arm64 --name dummy micro_ros_agent
docker cp dummy:/ sysroot
docker rm -f dummy
```

Now, configure the sysroot and use it to build.
```
export CMAKE_SYSROOT="$(pwd)/sysroot"
cmake -B build -S micro-ROS-Agent/micro_ros_agent/ -DCMAKE_TOOLCHAIN_FILE=$(pwd)/toolchain-arm64.cmake
cmake --build build/ --parallel $(nproc)
```

TODO: Try using colcon with cmake-args and toolchain.


## Alternatives

* Using a distcss server to distribute compilation tasks across architectures
* Using QEMU and the archived ros-cross-compile toolchain which is 10-20x slower than true cross compilation

## Expected Issues

Many packages do not support cross compilation due to hard-coded absolute filepaths in the build system
that break sysroot usage. It is recommended to report these bugs upstream and work with maintainers to fix issues.

Examples include:

* https://github.com/micro-ROS/micro-ROS-Agent/issues/178

## References

* https://github.com/ros-infrastructure/rosdep/issues/1005
* https://stackoverflow.com/a/51186557

