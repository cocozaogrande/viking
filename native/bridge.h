#include "duel.h"
static duel::Match match;
static GDExtensionInterfaceGetProcAddress get_api;
static GDExtensionClassLibraryPtr library;
static GDExtensionTypeFromVariantConstructorFunc read_int;
static GDExtensionVariantFromTypeConstructorFunc write_number;
static void *class_name;
#define API(type, key) reinterpret_cast<GDExtensionInterface##type>(get_api(key))
static double command(int op) {
    if(op<=-1&&op>=-5){
        match=duel::Match{};
        match.f[0].arena=match.f[1].arena=-op-1;
        return 0;
    }
    if(op>=60&&op<76){
        match.rival=(op-60)%4;match.level=(op-60)/4;
        match.next=40-match.level*8;
        return 0;
    }
    if(op>=76&&op<=77)return match.strike(1,op==77).start;
    if(op>=41&&op<53)return duel::ledges[match.f[0].arena][(op-41)/3][(op-41)%3];
    if(op>=100){match.step(op-100);return match.signal;}
    if(op==20||op==21)return match.f[op-20].y;
    if(op==22||op==23)return match.f[op-22].air;
    if(op==24||op==25)return match.f[op-24].chain;
    if(op==26)return match.f[0].instinct;
    if(op==27)return match.f[0].guard;
    if(op==28)return match.source;
    if(op==29)return match.f[0].punish;
    if(op==30||op==31){match.invulnerable=op==30;return 0;}
    if(op==32)return match.f[0].ammo;
    if(op==33)return match.spear.active;
    if(op>=34&&op<=39){
        auto &p=match.spear;
        double data[]={p.x,p.y,p.z,p.vx,p.vy,p.vz};
        return data[op-34];
    }
    if(op==40)return match.f[0].jumps;
    if(op<0||op>=20)return 0;
    auto &p=match.f[op/10];
    double fields[]={p.x,p.z,double(p.hp),p.stamina/60.,double(p.posture),
                     double(p.fury),double(p.action),double(p.frame),double(match.stop),double(match.tick)};
    return fields[op%10];
}
static void call(void*,void*,const GDExtensionConstVariantPtr *args,GDExtensionInt count,
                 GDExtensionVariantPtr out,GDExtensionCallError *err){
    GDExtensionInt op=0;
    if(count==1)read_int(&op,const_cast<void*>(args[0]));
    double value=command(int(op));
    write_number(out,&value);err->error=GDEXTENSION_CALL_OK;
}
static void bind(){
    auto name=API(StringNameNewWithLatin1Chars,"string_name_new_with_latin1_chars");
    static void *base,*method,*empty;
    name(&class_name,"DuelCore",true);name(&base,"Object",true);
    name(&method,"io",true);name(&empty,"",true);
    GDExtensionClassCreationInfo6 info{};
    info.is_exposed=true;info.is_abstract=true;
    API(ClassdbRegisterExtensionClass6,"classdb_register_extension_class6")(library,&class_name,&base,&info);
    read_int=API(GetVariantToTypeConstructor,"get_variant_to_type_constructor")(GDEXTENSION_VARIANT_TYPE_INT);
    write_number=API(GetVariantFromTypeConstructor,"get_variant_from_type_constructor")(GDEXTENSION_VARIANT_TYPE_FLOAT);
    GDExtensionPropertyInfo result{};
    void *hint=nullptr;result.hint_string=&hint;
    result.type=GDEXTENSION_VARIANT_TYPE_FLOAT;result.name=&empty;result.class_name=&empty;
    GDExtensionClassMethodInfo m{};
    m.name=&method;m.call_func=call;m.has_return_value=true;m.return_value_info=&result;
    m.method_flags=GDEXTENSION_METHOD_FLAG_STATIC|GDEXTENSION_METHOD_FLAG_VARARG|GDEXTENSION_METHOD_FLAG_NORMAL;
    API(ClassdbRegisterExtensionClassMethod,"classdb_register_extension_class_method")(library,&class_name,&m);
}
