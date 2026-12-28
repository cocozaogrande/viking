#include "gdextension_interface.h"
#include <cstdio>

#ifdef _WIN32
#define EXPORT __declspec(dllexport)
#else
#define EXPORT __attribute__((visibility("default")))
#endif

static void start(void *, GDExtensionInitializationLevel level) {
    if (level == GDEXTENSION_INITIALIZATION_SCENE) {
        std::puts("SKJALDBORG native scene initialized");
        std::fflush(stdout);
    }
}
static void stop(void *, GDExtensionInitializationLevel) {}

extern "C" EXPORT GDExtensionBool skjald_init(
    GDExtensionInterfaceGetProcAddress api, GDExtensionClassLibraryPtr,
    GDExtensionInitialization *init) {
    if (!api || !init) return false;
    auto version = reinterpret_cast<GDExtensionInterfaceGetGodotVersion>(
        api("get_godot_version"));
    if (!version) return false;
    GDExtensionGodotVersion engine{};
    version(&engine);
    if (engine.major != 4 || engine.minor != 7) return false;
    *init = {GDEXTENSION_INITIALIZATION_SCENE, nullptr, start, stop};
    return true;
}
