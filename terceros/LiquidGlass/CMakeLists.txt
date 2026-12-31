cmake_minimum_required(VERSION 3.21)
project(LiquidGlass VERSION 1.2.0 DESCRIPTION "Sistema de interfaz Liquid Glass en Qt Quick" LANGUAGES CXX)

# As a subproject (add_subdirectory or FetchContent) only the framework is built.
option(LIQUIDGLASS_BUILD_APP "Build the demo application" ${PROJECT_IS_TOP_LEVEL})
option(LIQUIDGLASS_BUILD_TESTS "Build the tests" ${PROJECT_IS_TOP_LEVEL})
option(LIQUIDGLASS_BUILD_RUNNER "Build liquidglass-run for backends in any language" ${PROJECT_IS_TOP_LEVEL})

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(Qt6 6.12 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2 ShaderTools)
qt_standard_project_setup(REQUIRES 6.12)
# One import root for every QML module keeps qmllint and the tests on the same layout.
set(QT_QML_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/qml)

function(liquidglass_warnings target)
    if(MSVC)
        target_compile_options(${target} PRIVATE /W4 /permissive-)
    else()
        target_compile_options(${target} PRIVATE -Wall -Wextra -Wpedantic -Wshadow)
    endif()
endfunction()

add_subdirectory(ui)
if(LIQUIDGLASS_BUILD_RUNNER)
    include(GNUInstallDirs)
    add_subdirectory(runner)
endif()
if(LIQUIDGLASS_BUILD_APP)
    add_subdirectory(showcase)
    add_subdirectory(app)
endif()

if(LIQUIDGLASS_BUILD_TESTS AND LIQUIDGLASS_BUILD_APP)
    include(CTest)
    add_subdirectory(tests)
endif()
