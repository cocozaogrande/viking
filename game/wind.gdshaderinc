uniform vec2 direction=vec2(.94,.34);
uniform float wind_clock=0.;
vec2 breeze(vec2 p){
 vec2 phase=(p-direction*wind_clock*6.1)/122.;
 float front=smoothstep(.35,.75,fbm(phase));
 return direction*(.38+.85*front)+curl(p*.047+wind_clock*.057)*.18;
}
