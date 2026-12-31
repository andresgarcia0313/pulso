# Design system: tokens, materials, components and showcase as the QML module "LiquidGlass".
qt_add_library(liquidglass_ui STATIC)

file(GLOB theme_files CONFIGURE_DEPENDS RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} theme/*.qml)
file(GLOB qml_files CONFIGURE_DEPENDS RELATIVE ${CMAKE_CURRENT_SOURCE_DIR}
     materials/*.qml materials/*.js components/*.qml)
set_source_files_properties(${theme_files} PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(liquidglass_ui
    URI LiquidGlass
    VERSION 1.0
    QML_FILES ${theme_files} ${qml_files}
    SOURCES cpp/windowcapture.h cpp/windowcapture.cpp cpp/systembackdrop.h cpp/systembackdrop.cpp
            cpp/backdrop_platform.h cpp/desktopcapture.h cpp/desktopcapture.cpp cpp/capturenode.h cpp/capturenode.cpp cpp/capture_platform.h
    DEPENDENCIES QtQuick QtQuick.Controls.Basic QtQuick.Effects QtQuick.Shapes QtCore
)

qt_add_shaders(liquidglass_ui "liquidglass_shaders"
    PREFIX "/qt/qml/LiquidGlass"
    FILES shaders/glass.frag
)

# Compositor blur behind translucent windows (SystemBackdrop): DWM on Windows, KWin on Wayland.
if(WIN32)
    target_sources(liquidglass_ui PRIVATE cpp/backdrop_windows.cpp cpp/capture_windows.cpp)
    target_link_libraries(liquidglass_ui PRIVATE dwmapi)
else()
    if(NOT APPLE)
        find_package(Qt6 QUIET COMPONENTS WaylandClient GuiPrivate)
        find_package(PkgConfig QUIET)
        if(PkgConfig_FOUND)
            pkg_check_modules(PIPEWIRE QUIET IMPORTED_TARGET GLOBAL libpipewire-0.3)
        endif()
    endif()
    if(TARGET Qt6::WaylandClient AND TARGET Qt6::GuiPrivate)
        enable_language(C)   # wayland-scanner emits the protocol tables as C
        qt6_generate_wayland_protocol_client_sources(liquidglass_ui
            FILES ${CMAKE_CURRENT_SOURCE_DIR}/cpp/protocols/ext-background-effect-v1.xml
                  ${CMAKE_CURRENT_SOURCE_DIR}/cpp/protocols/kde-blur.xml)
        target_sources(liquidglass_ui PRIVATE cpp/wayland_blur.h cpp/backdrop_wayland.cpp)
        target_link_libraries(liquidglass_ui PRIVATE Qt6::WaylandClient Qt6::GuiPrivate)
    else()
        target_sources(liquidglass_ui PRIVATE cpp/backdrop_none.cpp)
    endif()
    # KDE Plasma: what lies behind the window through KWin's capture, one PipeWire frame at a time.
    if(TARGET Qt6::WaylandClient AND TARGET PkgConfig::PIPEWIRE)
        qt6_generate_wayland_protocol_client_sources(liquidglass_ui
            FILES ${CMAKE_CURRENT_SOURCE_DIR}/cpp/protocols/zkde-screencast-unstable-v1.xml
                  ${CMAKE_CURRENT_SOURCE_DIR}/cpp/protocols/plasma-window-management.xml)
        target_sources(liquidglass_ui PRIVATE cpp/kwin_capture.h cpp/kwin_windows.h cpp/kwin_windows.cpp cpp/capture_kwin.cpp
                       cpp/pipewire_frame.h cpp/pipewire_grab.h cpp/pipewire_frame.cpp cpp/pipewire_stream.cpp)
        target_link_libraries(liquidglass_ui PRIVATE PkgConfig::PIPEWIRE)
    else()
        target_sources(liquidglass_ui PRIVATE cpp/capture_none.cpp)
    endif()
endif()

target_include_directories(liquidglass_ui PRIVATE cpp)
target_link_libraries(liquidglass_ui PRIVATE Qt6::Quick Qt6::QuickControls2)
liquidglass_warnings(liquidglass_ui)

# Public entry point for applications: link LiquidGlass::Ui and add
# Q_IMPORT_QML_PLUGIN(LiquidGlassPlugin) to main.cpp, then `import LiquidGlass` in QML.
add_library(LiquidGlass::Ui ALIAS liquidglass_uiplugin)
