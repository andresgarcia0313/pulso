#pragma once

#include <QImage>

#include <cstdint>
#include <functional>

// Reads a single frame from a PipeWire video node and closes the stream: a still picture costs one
// copy into shared memory, never a running stream. `done` always runs once, on the GUI thread, with
// the frame or with a null image after a second without one.
namespace lgpipewire {

void grabFrame(uint64_t objectSerial, std::function<void(QImage)> done);

} // namespace lgpipewire
