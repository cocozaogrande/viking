#include "gdextension_interface.h"
#include "bridge.h"

#ifdef _WIN32
#define EXPORT __declspec(dllexport)
#else
#define EXPORT __attribute__((visibility("default")))
#endif

static void start(void *, GDExtensionInitializationLevel level) {
    if (level == GDEXTENSION_INITIALIZATION_SCENE) {
        bind();
    }
}
static void stop(void *, GDExtensionInitializationLevel level) {
    if(level==GDEXTENSION_INITIALIZATION_SCENE) API(ClassdbUnregisterExtensionClass,"classdb_unregister_extension_class")(library,&class_name);
}

extern "C" EXPORT GDExtensionBool skjald_init(
    GDExtensionInterfaceGetProcAddress api, GDExtensionClassLibraryPtr lib,
    GDExtensionInitialization *init) {
    if (!api || !init) return false;
    auto version = reinterpret_cast<GDExtensionInterfaceGetGodotVersion>(
        api("get_godot_version"));
    if (!version) return false;
    GDExtensionGodotVersion engine{};
    version(&engine);
    if (engine.major != 4 || engine.minor != 7) return false;
    get_api=api;library=lib;
    *init = {GDEXTENSION_INITIALIZATION_SCENE, nullptr, start, stop};
    return true;
}

#ifdef __wasm__
extern "C" void *memset(void *dst,int value,size_t size){
    auto *bytes=static_cast<unsigned char*>(dst);
    for(size_t i=0;i<size;++i)bytes[i]=value;
    return dst;
}
extern "C" void *memcpy(void *dst,const void *src,size_t size){
    auto *bytes=static_cast<unsigned char*>(dst);
    auto *from=static_cast<const unsigned char*>(src);
    for(size_t i=0;i<size;++i)bytes[i]=from[i];
    return dst;
}
#endif
