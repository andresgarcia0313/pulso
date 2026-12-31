#pragma once

#include <QImage>
#include <QRect>

#include <functional>

class QObject;
class QWindow;

// One implementation per platform (capture_windows.cpp, capture_kwin.cpp, capture_none.cpp). The
// screen is captured whole and rarely; moving the window only changes which part of it is shown.
namespace lgcapture {

// True where an app may read what lies behind its own windows.
bool supported();
// `changed` runs on `context` when supported() may have changed (Wayland learns it after connecting).
void whenSupportChanges(QObject *context, std::function<void()> changed);

// The whole screen under `window`, without the app's own windows. `done` runs on `context`, with
// a null image when it was not possible.
void grabScreen(QWindow *window, QObject *context, std::function<void(QImage)> done);

// Where `window` sits on its screen, in logical pixels; null while unknown.
QRect placement(QWindow *window);
// `moved` runs on `context` whenever placement(window) changes.
void whenMoved(QWindow *window, QObject *context, std::function<void()> moved);

} // namespace lgcapture
