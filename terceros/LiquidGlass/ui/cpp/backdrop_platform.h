#pragma once

#include <QRect>
#include <functional>

class QObject;
class QWindow;

// One implementation per platform (backdrop_windows.cpp, backdrop_wayland.cpp, backdrop_none.cpp).
namespace lgbackdrop {

// Turns the compositor blur on or off for `region` (window coordinates, physical corners of `radius`).
// Returns true when the compositor accepted the blur.
bool apply(QWindow *window, bool on, const QRect &region, int radius, bool dark);

// Forgets anything kept for `window` (it is being destroyed or the blur is no longer wanted).
void release(QWindow *window);

// Calls `retry` (in `context`'s thread) once the platform service shows up, if it was not ready yet.
void whenAvailable(QObject *context, const std::function<void()> &retry);

// True where the platform also draws shadow and corners around the blurred window.
bool drawsFrame();

} // namespace lgbackdrop
