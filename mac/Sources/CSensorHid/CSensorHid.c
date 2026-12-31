#include "CSensorHid.h"
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hidsystem/IOHIDEventSystemClient.h>
#include <IOKit/hidsystem/IOHIDServiceClient.h>
#include <math.h>

// Interfaz no documentada de IOKit; es la misma que usan macmon y Stats en Apple Silicon.
typedef struct __IOHIDEvent *EventoHid;
IOHIDEventSystemClientRef IOHIDEventSystemClientCreate(CFAllocatorRef);
int IOHIDEventSystemClientSetMatching(IOHIDEventSystemClientRef, CFDictionaryRef);
EventoHid IOHIDServiceClientCopyEvent(IOHIDServiceClientRef, int64_t, int32_t, int64_t);
double IOHIDEventGetFloatValue(EventoHid, int32_t);

enum { PAGINA_APPLE = 0xff00, USO_TEMPERATURA = 5, EVENTO_TEMPERATURA = 15 };

static IOHIDEventSystemClientRef crear_cliente(void) {
    int pagina = PAGINA_APPLE, uso = USO_TEMPERATURA;
    CFNumberRef p = CFNumberCreate(NULL, kCFNumberIntType, &pagina);
    CFNumberRef u = CFNumberCreate(NULL, kCFNumberIntType, &uso);
    const void *claves[] = {CFSTR("PrimaryUsagePage"), CFSTR("PrimaryUsage")};
    const void *valores[] = {p, u};
    CFDictionaryRef filtro = CFDictionaryCreate(NULL, claves, valores, 2,
        &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    IOHIDEventSystemClientRef cliente = IOHIDEventSystemClientCreate(NULL);
    if (cliente) IOHIDEventSystemClientSetMatching(cliente, filtro);
    CFRelease(filtro); CFRelease(p); CFRelease(u);
    return cliente;
}

static bool es_del_chip(IOHIDServiceClientRef servicio) {
    CFTypeRef nombre = IOHIDServiceClientCopyProperty(servicio, CFSTR("Product"));
    if (!nombre) return false;
    bool si = CFGetTypeID(nombre) == CFStringGetTypeID()
        && CFStringFind(nombre, CFSTR("tdie"), kCFCompareCaseInsensitive).location != kCFNotFound;
    CFRelease(nombre);
    return si;
}

static CFArrayRef sensores_del_chip(void) {
    static IOHIDEventSystemClientRef cliente = NULL;
    if (!cliente) cliente = crear_cliente();
    CFArrayRef todos = cliente ? IOHIDEventSystemClientCopyServices(cliente) : NULL;
    if (!todos) return NULL;
    CFMutableArrayRef utiles = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks);
    for (CFIndex i = 0; i < CFArrayGetCount(todos); i++) {
        const void *s = CFArrayGetValueAtIndex(todos, i);
        if (es_del_chip((IOHIDServiceClientRef)s)) CFArrayAppendValue(utiles, s);
    }
    CFRelease(todos);
    return utiles;
}

double temperatura_chip(void) {
    static CFArrayRef servicios = NULL; // se buscan una vez: hacerlo en cada lectura es lo costoso
    if (!servicios) servicios = sensores_del_chip();
    if (!servicios) return -1;
    double mayor = -1; // el promedio engaña: varios sensores están lejos de los núcleos
    for (CFIndex i = 0; i < CFArrayGetCount(servicios); i++) {
        IOHIDServiceClientRef s = (IOHIDServiceClientRef)CFArrayGetValueAtIndex(servicios, i);
        EventoHid evento = IOHIDServiceClientCopyEvent(s, EVENTO_TEMPERATURA, 0, 0);
        if (!evento) continue;
        double grados = IOHIDEventGetFloatValue(evento, EVENTO_TEMPERATURA << 16);
        CFRelease(evento);
        if (grados > 0 && grados < 130) mayor = fmax(mayor, grados);
    }
    if (mayor < 0) { CFRelease(servicios); servicios = NULL; } // tras un reposo pueden cambiar
    return mayor;
}
