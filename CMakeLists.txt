# This GeoModulesConfig.cmake is for VolumeBuilder
# It defines a static library for VolumeBuilder, including its source files,
# its headers, and its necessary Geant4 dependencies.
# --- VolumeBuilders/CMakeLists.txt ---

# The "Pragma Once" Guard
get_property(VB_LOADED GLOBAL PROPERTY VB_LIBRARY_LOADED)
if(VB_LOADED)
    return()
endif()
set_property(GLOBAL PROPERTY VB_LIBRARY_LOADED TRUE)
include(ExternalProject)

# Ensure minimum CMake version consistent with your main project
cmake_minimum_required(VERSION 3.15)

# Define a project for this sub-component
project(VolumeBuilders LANGUAGES CXX)

#-----------------------------------------------------------------------------#
#CPM package management
#To use this in your code, copy only the CPM folder from www.github.com/DSLeonard-coding/DSLeonard-cmake
# into your cmake/ directory. If you use the rest, it's better to pull it in with dsl_get_repo
# so you can get updates.
#-----------------------------------------------------------------------------#
include(cmake/DSLGetRepos/DSLGetRepo.cmake)

#-----------------------------------------------------------------------------#
#Configure cmake helpers
#-----------------------------------------------------------------------------#
# Get the helpers.
dsl_get_repo( DSLeonard-cmake https://github.com/DSLeonard-coding/DSLeonard-cmake master)
set(DSL_CMAKE_PATH "${DSLeonard-cmake_SOURCE_DIR}/cmake/DSL/")

dsl_get_repo( DLG4Units https://github.com/DSLeonard-coding/DLG4Units master DIR "deps/DLG4Units")

dsl_get_repo( DLG4GeoModules https://github.com/DSLeonard-coding/DLG4GeoModules master DIR "GeoModules")

dsl_get_repo( VBDemo https://github.com/DSLeonard-coding/VBDemo master DIR "demo")
if(NOT VOLUMEBUILDERS_NO_DEMO)
    ExternalProject_Add(
            VBDemo
            SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/demo"
            BINARY_DIR "${CMAKE_CURRENT_BINARY_DIR}/demo-build"
            DOWNLOAD_COMMAND ""
            INSTALL_COMMAND ${CMAKE_COMMAND} -E copy_if_different "<BINARY_DIR>/bin/VBDemo" "${CMAKE_CURRENT_SOURCE_DIR}/demo/bin/VBDemo"
            BUILD_COMMAND ${CMAKE_COMMAND} --build <BINARY_DIR>
            CONFIGURE_COMMAND
            ${CMAKE_COMMAND} -E env --unset=CPM_VolumeBuilders_SOURCE
            ${CMAKE_COMMAND}
            -G "${CMAKE_GENERATOR}"
            -S "${CMAKE_CURRENT_SOURCE_DIR}/demo"
            -B "${CMAKE_CURRENT_BINARY_DIR}/demo-build"
            -UCPM_LOCK_FILE
            -UCPM_INCLUDE_ALL_IN_PACKAGE_LOCK
            -UDGR_REPOS_DIR
            -UDGR_LINK_RELATIVE
            -DCMAKE_RUNTIME_OUTPUT_DIRECTORY=${CMAKE_CURRENT_SOURCE_DIR}/demo/bin
            -DCMAKE_BUILD_TYPE=${CMAKE_BUILD_TYPE}
            -DCMAKE_CXX_STANDARD=17
            -DCMAKE_CXX_STANDARD_REQUIRED=ON
            USES_TERMINAL_DOWNLOAD  TRUE
            USES_TERMINAL_CONFIGURE TRUE
            USES_TERMINAL_BUILD     TRUE
            BUILD_ALWAYS            TRUE
    )
endif()
#
#if(NOT VOLUMEBUILDERS_NO_DEMO)
#    ExternalProject_Add(
#            VBDemo
#            SOURCE_DIR "${CMAKE_SOURCE_DIR}/demo"
#            BINARY_DIR "${CMAKE_BINARY_DIR}/demo-build"
#            BUILD_COMMAND ${CMAKE_COMMAND} --build <BINARY_DIR>
#            DOWNLOAD_COMMAND ""
#            CONFIGURE_COMMAND
#            ${CMAKE_COMMAND} -E env --unset=CPM_VolumeBuilders_SOURCE
#            ${CMAKE_COMMAND}
#            -G "${CMAKE_GENERATOR}"
#            -S "${CMAKE_SOURCE_DIR}/demo"
#            -B "${CMAKE_BINARY_DIR}/demo-build"
#            -UCPM_LOCK_FILE
#            -UCPM_INCLUDE_ALL_IN_PACKAGE_LOCK
#            -UDGR_REPOS_DIR
#            -UDGR_LINK_RELATIVE
#            -DCMAKE_CXX_STANDARD=17
#            -DCMAKE_CXX_STANDARD_REQUIRED=ON
#            USES_TERMINAL_DOWNLOAD  TRUE
#            USES_TERMINAL_CONFIGURE TRUE
#            USES_TERMINAL_BUILD     TRUE
#    )
#endif()


# Set C++ standard consistent with your main project
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if(NOT SETUP_FILE)
set(SETUP_FILE "vb_user_setup.sh")
endif()
set(SETUP_SCRIPT "$ENV{HOME}/${SETUP_FILE}")
include("${DSL_CMAKE_PATH}/utils/Setup_Paths.cmake")
include("${DSL_CMAKE_PATH}/cern/Geant4_Target.cmake")
include("${DSL_CMAKE_PATH}/cern/ROOT_Target.cmake")
include("${DSL_CMAKE_PATH}/utils/dsl_package_export.cmake")

# --- Source files for VolumeBuilder ---
file(GLOB_RECURSE VOLUMEBUILDERS_SRC_CC "${CMAKE_CURRENT_SOURCE_DIR}/src/*.cc")
file(GLOB_RECURSE VOLUMEBUILDERS_SRC_CPP "${CMAKE_CURRENT_SOURCE_DIR}/src/*.cpp")
list(APPEND VOLUMEBUILDERS_SRC ${VOLUMEBUILDERS_SRC_CC} ${VOLUMEBUILDERS_SRC_CPP})

# --- Define the VolumeBuilder static library ---
add_library(VolumeBuilders STATIC ${VOLUMEBUILDERS_SRC}
        include/BuilderFactories.hh
        include/DLG4Units.hh
        include/VolumeBuildersUnitTypes.hh)
add_library(DLG4::VolumeBuilders ALIAS VolumeBuilders)

# --- Include directories for VolumeBuilder ---
# including Geant4
# --- Include directories for VolumeBuilder ---
target_include_directories(VolumeBuilders PUBLIC
        # Use the absolute path ONLY during the build phase
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
        # Use the relative path once it is installed in vcpkg_installed/
        $<INSTALL_INTERFACE:include>
)



# --- Link Libraries for VolumeBuilder ---
# Link to Geant4 libraries.
target_link_libraries(VolumeBuilders PRIVATE
    ROOT_Target
    Geant4_Target
)

target_compile_options(VolumeBuilders PRIVATE
        -mfpmath=sse
        -fPIC
#        ${OPTIONS}
        -fno-trapping-math
        -ftree-vectorize
        -O0
        -g
        -fno-math-errno
)

target_compile_options(VolumeBuilders PRIVATE
        $<$<CONFIG:Debug>:-g -O0>
        $<$<CONFIG:Release>:-O0 -DNDEBUG>
)

dsl_package_export(
        TARGET VolumeBuilders
        NAMESPACE DLG4
        DEPS ""  # empty for now
)

