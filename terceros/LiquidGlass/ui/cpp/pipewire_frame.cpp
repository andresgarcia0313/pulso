#include "pipewire_grab.h"

#include <QCoreApplication>

#include <spa/param/video/format-utils.h>

#include <algorithm>

using namespace lgpipewire::detail;

std::vector<std::shared_ptr<Grab>> &lgpipewire::detail::pending()
{
    static std::vector<std::shared_ptr<Grab>> grabs;
    return grabs;
}

void lgpipewire::detail::finish(uint64_t id, const QImage &image)
{
    auto &grabs = pending();
    const auto it = std::find_if(grabs.begin(), grabs.end(), [id](const auto &g) { return g->id == id; });
    if (it == grabs.end())
        return;   // already ended (frame and timeout raced)
    const std::shared_ptr<Grab> grab = *it;
    grabs.erase(it);
    pw_thread_loop_stop(grab->loop);
    if (grab->stream)
        pw_stream_destroy(grab->stream);
    if (grab->core)
        pw_core_disconnect(grab->core);
    pw_context_destroy(grab->pwContext);
    pw_thread_loop_destroy(grab->loop);
    grab->done(image);
}

namespace {

void finishLater(const Grab *grab, QImage image = {})
{
    QMetaObject::invokeMethod(qApp, [id = grab->id, image] { finish(id, image); }, Qt::QueuedConnection);
}

QImage::Format toQt(uint32_t format)
{
    switch (format) {
    case SPA_VIDEO_FORMAT_BGRx: return QImage::Format_RGB32;
    case SPA_VIDEO_FORMAT_BGRA: return QImage::Format_ARGB32;
    case SPA_VIDEO_FORMAT_RGBx: return QImage::Format_RGBX8888;
    case SPA_VIDEO_FORMAT_RGBA: return QImage::Format_RGBA8888;
    default: return QImage::Format_Invalid;
    }
}

void onStateChanged(void *data, pw_stream_state, pw_stream_state state, const char *)
{
    if (state == PW_STREAM_STATE_ERROR)
        finishLater(static_cast<Grab *>(data));
}

void onParamChanged(void *data, uint32_t id, const spa_pod *param)
{
    auto *grab = static_cast<Grab *>(data);
    if (!param || id != SPA_PARAM_Format || spa_format_video_raw_parse(param, &grab->format) < 0)
        return;
    uint8_t buffer[128];
    const spa_pod *buffers = sharedMemoryBuffers(buffer, sizeof buffer);
    pw_stream_update_params(grab->stream, &buffers, 1);
}

void onProcess(void *data)
{
    auto *grab = static_cast<Grab *>(data);
    pw_buffer *buffer = pw_stream_dequeue_buffer(grab->stream);
    if (!buffer)
        return;
    const spa_data &d = buffer->buffer->datas[0];
    const QImage::Format format = toQt(grab->format.format);
    const auto &size = grab->format.size;
    const int64_t stride = d.chunk->stride ? d.chunk->stride : int64_t(size.width) * 4;
    const bool fits = stride >= int64_t(size.width) * 4
                      && d.chunk->offset + stride * size.height <= d.maxsize;
    if (!grab->captured && d.data && d.chunk->size > 0 && fits && format != QImage::Format_Invalid) {
        const auto *bits = static_cast<const uchar *>(d.data) + d.chunk->offset;
        grab->captured = true;
        finishLater(grab, QImage(bits, int(size.width), int(size.height), qsizetype(stride), format).copy());
    }
    pw_stream_queue_buffer(grab->stream, buffer);
}

} // namespace

const pw_stream_events lgpipewire::detail::streamEvents = [] {
    pw_stream_events events{};
    events.version = PW_VERSION_STREAM_EVENTS;
    events.state_changed = onStateChanged;
    events.param_changed = onParamChanged;
    events.process = onProcess;
    return events;
}();
