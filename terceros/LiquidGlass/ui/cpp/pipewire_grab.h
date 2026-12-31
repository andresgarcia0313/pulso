#pragma once

// Shared between the stream set-up (pipewire_stream.cpp) and its callbacks (pipewire_frame.cpp).
#include <QImage>

#include <pipewire/pipewire.h>
#include <spa/param/video/raw.h>

#include <functional>
#include <memory>
#include <vector>

namespace lgpipewire::detail {

struct Grab
{
    uint64_t id = 0;
    std::function<void(QImage)> done;
    pw_thread_loop *loop = nullptr;
    pw_context *pwContext = nullptr;
    pw_core *core = nullptr;
    pw_stream *stream = nullptr;
    spa_hook listener{};
    spa_video_info_raw format{};
    bool captured = false;   // loop thread only
};

// Owned on the GUI thread; the loop thread refers to a grab by address and asks the GUI to end it.
std::vector<std::shared_ptr<Grab>> &pending();
// Tears grab `id` down and hands `image` (null on failure) to its caller, unless it already ended.
// GUI thread only.
void finish(uint64_t id, const QImage &image);
extern const pw_stream_events streamEvents;
// Buffer parameters asking for shared memory, built in `storage`.
const spa_pod *sharedMemoryBuffers(uint8_t *storage, uint32_t size);

} // namespace lgpipewire::detail
