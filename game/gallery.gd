extends RefCounted
const ART=preload("res://coasts.png")
const HOME=preload("res://sky.png")
const FACE=preload("res://fonts/Cinzel.ttf")
const GOLD=Color("eac58a")
const IVORY=Color("fff5dd")
static func art(canvas,id,rect):
	var tex=ART if id else HOME
	var h=410. if id else 716.
	var w=minf(tex.get_width(),rect.size.x/rect.size.y*h)
	var src=Rect2((tex.get_width()-w)*(.79 if id==1 else .53),4+maxi(0,id-1)*418,w,h)
	canvas.draw_texture_rect_region(tex,rect,src)

static func shade(canvas,rect,left,right,vertical=false):
	var pts=PackedVector2Array([rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)])
	var colors=[left,left,right,right] if vertical else [left,right,right,left]
	canvas.draw_polygon(pts,PackedColorArray(colors))

static func crest(canvas,at,r,color=GOLD):
	for s in [-1,1]:
		var pts=PackedVector2Array()
		for p in [Vector2(0,-1),Vector2(.81,.08),Vector2(.36,.71),Vector2(.36,-.21),Vector2(0,.18),Vector2(.36,.71)]:
			pts.append(at+Vector2(p.x*s,p.y)*r)
		canvas.draw_polyline(pts,color,maxf(1.6,r*.08),true)
	canvas.draw_line(at-Vector2.UP*r*.18,at-Vector2.UP*r,color,r*.085,true)

static func backdrop(canvas,id):
	art(canvas,id,Rect2(0,0,1280,720))
	shade(canvas,Rect2(0,0,1280,720),Color("060e16f2"),Color("07121a04"))
	shade(canvas,Rect2(0,170,1280,550),Color("07111a00"),Color("050d13ff"),true)

static func loading(canvas,id,description):
	backdrop(canvas,id)
	shade(canvas,Rect2(0,0,1280,720),Color("06101762"),Color("0610179b"))
	crest(canvas,Vector2(640,274),48)
	canvas.draw_string(FACE,Vector2(0,406),"SKJALDBORG",1,1280,63,IVORY)
	canvas.draw_line(Vector2(440,451),Vector2(840,451),GOLD,1)
	canvas.draw_string(ThemeDB.fallback_font,Vector2(0,508),description,1,1280,21,IVORY)
