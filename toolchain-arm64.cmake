# Install on host:
# sudo apt-get install gcc-aarch64-linux-gnu g++-aarch64-linux-gnu



# Tell CMake we’re cross compiling for Linux on aarch64
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)

# Path to the cross compilers on your host
# (install with: sudo apt install gcc-aarch64-linux-gnu g++-aarch64-linux-gnu)
set(CMAKE_C_COMPILER   aarch64-linux-gnu-gcc)
set(CMAKE_CXX_COMPILER aarch64-linux-gnu-g++)

# Path to sysroot (adjust to where you mounted/extracted your ARM64 rootfs)
# If building inside the container, you can set this to "/"
if(DEFINED ENV{CMAKE_SYSROOT})
    set(CMAKE_SYSROOT $ENV{CMAKE_SYSROOT})
else()
    message(FATAL_ERROR "Set CMAKE_SYSROOT environment variable")
endif()


# Ensure headers and libs are found inside the sysroot
set(CMAKE_FIND_ROOT_PATH "${CMAKE_SYSROOT}")

# Search order settings:
# - Don’t look in the host paths for headers/libs, only in the sysroot
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

# Optional: specify the linker explicitly (sometimes needed)
# set(CMAKE_LINKER aarch64-linux-gnu-ld)

# Optional: pass additional flags to compiler
set(CMAKE_C_FLAGS   "--sysroot=${CMAKE_SYSROOT} -O2 -g" CACHE STRING "" FORCE)
set(CMAKE_CXX_FLAGS "--sysroot=${CMAKE_SYSROOT} -O2 -g" CACHE STRING "" FORCE)
