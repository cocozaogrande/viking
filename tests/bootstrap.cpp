#include "gdextension_interface.h"
#include <cassert>
#include <cstring>

extern "C" GDExtensionBool skjald_init(GDExtensionInterfaceGetProcAddress,
    GDExtensionClassLibraryPtr, GDExtensionInitialization *);

static unsigned minor = 6;
static void version(GDExtensionGodotVersion *out) {
    out->major = 4;
    out->minor = minor;
}
static GDExtensionInterfaceFunctionPtr resolve(const char *name) {
    if (std::strcmp(name, "get_godot_version") != 0) return nullptr;
    return reinterpret_cast<GDExtensionInterfaceFunctionPtr>(version);
}
int main() {
    GDExtensionInitialization init{};
    assert(!skjald_init(nullptr, nullptr, &init));
    assert(!skjald_init(resolve, nullptr, nullptr));
    assert(!skjald_init(resolve, nullptr, &init));
    minor = 7;
    assert(skjald_init(resolve, nullptr, &init));
    assert(init.minimum_initialization_level == GDEXTENSION_INITIALIZATION_SCENE);
    assert(init.initialize && init.deinitialize);
}
