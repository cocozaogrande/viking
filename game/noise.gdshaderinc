// Periodic unit-domain fields baked by tools/fields.py.
uniform sampler2D field : repeat_enable,filter_linear_mipmap;
uniform sampler2D eddies : repeat_enable,filter_linear_mipmap;
float value_noise(vec2 uv){return texture(field,uv).r;}
float perlin(vec2 uv){return texture(field,uv).g*2.-1.;}
float worley(vec2 uv){return texture(field,uv).b;}
float fbm(vec2 uv){return texture(field,uv).a;}
vec2 curl(vec2 uv){return texture(eddies,uv).rg*2.-1.;}
float billow(vec2 uv){return texture(eddies,uv).b;}
float ridged(vec2 uv){return texture(eddies,uv).a;}
vec2 warp(vec2 uv){return uv+.085*(texture(field,uv).ga-.5);}
