cmake_minimum_required(VERSION 3.24)
project(Pulso VERSION 1.0.0 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(Qt6 6.12 REQUIRED COMPONENTS Core Gui Widgets Svg Qml Quick QuickControls2 Test)
qt_standard_project_setup(REQUIRES 6.12)
# Una raíz propia: «build/qml» se confunde con el módulo interno QML donde no se distinguen mayúsculas.
set(QT_QML_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/modulos)
set(LIQUIDGLASS_SOURCE "${CMAKE_CURRENT_SOURCE_DIR}/../terceros/LiquidGlass" CACHE PATH "Fuente de LiquidGlass")
add_subdirectory(${LIQUIDGLASS_SOURCE} liquidglass EXCLUDE_FROM_ALL)

# El núcleo en Rust sale como biblioteca estática.
set(CARGO "cargo" CACHE STRING "Ejecutable de cargo")
set(OBJETIVO_RUST "" CACHE STRING "Destino de Rust; vacío para este mismo equipo")
set(RAIZ ${CMAKE_CURRENT_SOURCE_DIR}/..)
set(NUCLEO ${CMAKE_BINARY_DIR}/rust/${OBJETIVO_RUST}/release/libpulso_nucleo.a)
file(GLOB_RECURSE FUENTES_RUST CONFIGURE_DEPENDS ${RAIZ}/nucleo/src/*.rs)
add_custom_command(OUTPUT ${NUCLEO}
    COMMAND ${CMAKE_COMMAND} -E env CARGO_TARGET_DIR=${CMAKE_BINARY_DIR}/rust ${CARGO} build --release --locked
            -p pulso-nucleo --lib "$<$<BOOL:${OBJETIVO_RUST}>:--target;${OBJETIVO_RUST}>"
    WORKING_DIRECTORY ${RAIZ} DEPENDS ${FUENTES_RUST} ${RAIZ}/Cargo.lock ${RAIZ}/nucleo/Cargo.toml
    COMMAND_EXPAND_LISTS VERBATIM)
add_custom_target(nucleo_rust DEPENDS ${NUCLEO})

qt_add_library(pulso_ui STATIC src/nucleo.cpp src/dibujo.cpp src/tema.cpp src/panel.cpp src/ubicar.cpp src/aplicacion.cpp)
qt_add_qml_module(pulso_ui URI Pulso VERSION 1.0
    QML_FILES qml/Panel.qml qml/Ficha.qml qml/Programas.qml qml/Medidor.qml DEPENDENCIES QtQuick)
target_include_directories(pulso_ui PUBLIC src)
add_dependencies(pulso_ui nucleo_rust)
target_link_libraries(pulso_ui PUBLIC ${NUCLEO} Qt6::Widgets Qt6::Svg Qt6::Quick Qt6::QuickControls2 LiquidGlass::Ui)
target_compile_options(pulso_ui PRIVATE -Wall -Wextra -Wshadow)
target_compile_definitions(pulso_ui PUBLIC PULSO_VERSION="${PROJECT_VERSION}")

if(WIN32)
    target_sources(pulso_ui PRIVATE src/ubicar_windows.cpp src/franja.cpp src/barra_windows.cpp src/vigia_windows.cpp)
    target_link_libraries(pulso_ui PUBLIC pdh psapi powrprof ntdll userenv ws2_32 iphlpapi netapi32 secur32 bcrypt advapi32 ole32 oleaut32 shell32)
else()
    target_sources(pulso_ui PRIVATE src/ubicar_unix.cpp)
    if(APPLE)
        target_link_libraries(pulso_ui PUBLIC "-framework IOKit" "-framework CoreFoundation")
    else()
        find_package(Qt6 REQUIRED COMPONENTS DBus WaylandClient GuiPrivate WaylandClientPrivate)
        qt6_generate_wayland_protocol_client_sources(pulso_ui FILES ${CMAKE_CURRENT_SOURCE_DIR}/protocolos/plasma-shell.xml)
        target_link_libraries(pulso_ui PUBLIC Qt6::DBus Qt6::WaylandClient Qt6::GuiPrivate dl m pthread)
        target_compile_definitions(pulso_ui PUBLIC PULSO_WAYLAND PULSO_DBUS)
    endif()
endif()

qt_add_executable(pulso WIN32 src/main.cpp)
if(UNIX AND NOT APPLE)
    target_sources(pulso PRIVATE src/servicio_dbus.h)
elseif(WIN32)
    target_sources(pulso PRIVATE recursos/pulso.rc)
endif()
target_link_libraries(pulso PRIVATE pulso_ui pulso_uiplugin)

enable_testing()
qt_add_executable(pruebas pruebas/pruebas.cpp)
target_link_libraries(pruebas PRIVATE pulso_ui pulso_uiplugin Qt6::Test)
add_test(NAME interfaz COMMAND pruebas)
