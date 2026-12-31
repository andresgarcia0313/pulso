#include "pipewire_frame.h"
#include "pipewire_grab.h"

#include <QCoreApplication>
#include <QTimer>

#include <spa/param/buffers.h>
#include <spa/param/video/format-utils.h>

#include <string>

using namespace lgpipewire::detail;

// SPA's pod builder macros are C99 compound literals and GNU statement expressions.
#pragma GCC diagnostic ignored "-Wpedantic"

namespace {

constexpr int kTimeoutMs = 1000;

// Packed 8-bit RGB formats only: they map onto QImage without conversion.
const spa_pod *videoFormat(spa_pod_builder *b)
{
    spa_rectangle size{1920, 1080}, minSize{1, 1}, maxSize{16384, 16384};
    spa_fraction rate{0, 1}, minRate{0, 1}, maxRate{1000, 1};
    return static_cast<const spa_pod *>(spa_pod_builder_add_object(b,
        SPA_TYPE_OBJECT_Format, SPA_PARAM_EnumFormat,
        SPA_FORMAT_mediaType, SPA_POD_Id(SPA_MEDIA_TYPE_video),
        SPA_FORMAT_mediaSubtype, SPA_POD_Id(SPA_MEDIA_SUBTYPE_raw),
        SPA_FORMAT_VIDEO_format, SPA_POD_CHOICE_ENUM_Id(5, SPA_VIDEO_FORMAT_BGRx, SPA_VIDEO_FORMAT_BGRx,
                                                        SPA_VIDEO_FORMAT_BGRA, SPA_VIDEO_FORMAT_RGBx,
                                                        SPA_VIDEO_FORMAT_RGBA),
        SPA_FORMAT_VIDEO_size, SPA_POD_CHOICE_RANGE_Rectangle(&size, &minSize, &maxSize),
        SPA_FORMAT_VIDEO_framerate, SPA_POD_CHOICE_RANGE_Fraction(&rate, &minRate, &maxRate)));
}

} // namespace

// Shared memory only: one CPU copy of one frame is cheaper than importing a DMA-BUF for it.
const spa_pod *lgpipewire::detail::sharedMemoryBuffers(uint8_t *storage, uint32_t size)
{
    spa_pod_builder b = SPA_POD_BUILDER_INIT(storage, size);
    return static_cast<const spa_pod *>(spa_pod_builder_add_object(&b,
        SPA_TYPE_OBJECT_ParamBuffers, SPA_PARAM_Buffers,
        SPA_PARAM_BUFFERS_dataType, SPA_POD_Int((1 << SPA_DATA_MemFd) | (1 << SPA_DATA_MemPtr))));
}

void lgpipewire::grabFrame(uint64_t objectSerial, std::function<void(QImage)> done)
{
    [[maybe_unused]] static const bool initialized = (pw_init(nullptr, nullptr), true);
    static uint64_t nextId = 0;
    auto grab = std::make_shared<Grab>();
    grab->id = ++nextId;
    grab->done = std::move(done);
    grab->loop = pw_thread_loop_new("lg-backdrop", nullptr);
    grab->pwContext = pw_context_new(pw_thread_loop_get_loop(grab->loop), nullptr, 0);
    pending().push_back(grab);
    QTimer::singleShot(kTimeoutMs, qApp, [id = grab->id] { finish(id, {}); });

    grab->core = pw_context_connect(grab->pwContext, nullptr, 0);
    if (!grab->core)
        return finish(grab->id, {});
    const std::string target = std::to_string(objectSerial);
    grab->stream = pw_stream_new(grab->core, "liquidglass-backdrop",
                                 pw_properties_new(PW_KEY_MEDIA_TYPE, "Video", PW_KEY_MEDIA_CATEGORY, "Capture",
                                                   PW_KEY_MEDIA_ROLE, "Screen", PW_KEY_TARGET_OBJECT,
                                                   target.c_str(), nullptr));
    pw_stream_add_listener(grab->stream, &grab->listener, &streamEvents, grab.get());
    uint8_t buffer[1024];
    spa_pod_builder b = SPA_POD_BUILDER_INIT(buffer, sizeof buffer);
    const spa_pod *format = videoFormat(&b);
    pw_stream_connect(grab->stream, PW_DIRECTION_INPUT, PW_ID_ANY,
                      pw_stream_flags(PW_STREAM_FLAG_AUTOCONNECT | PW_STREAM_FLAG_MAP_BUFFERS), &format, 1);
    pw_thread_loop_start(grab->loop);
}
