class_name Glyph
extends RefCounted

## Simple geometric controls, drawn at native resolution. No dependence on an emoji font.
static func draw(c: Ink,name: String,p: Vector2,r: float,color := Color.WHITE) -> void:
	var w:=maxf(2.5,r*0.215)
	match name:
		"right","left","up","down","back","jump","next":
			var v: Vector2 = {"left":Vector2.LEFT,"right":Vector2.RIGHT,"up":Vector2.UP,"down":Vector2.DOWN,"back":Vector2.LEFT,"jump":Vector2.UP,"next":Vector2.RIGHT}[name]
			var cross:=v.orthogonal()
			c.line_strip([p+(-v*0.19+cross*0.5)*r,p+v*r*0.39,p+(-v*0.19-cross*0.5)*r],color,w)
			if name in ["jump","back","next"]:
				c.draw_line(p-v*r*0.55,p+v*r*0.34,color,w,true)
		"play":
			c.triangle(p+Vector2(-0.31,-0.57)*r,p+Vector2(0.61,0)*r,p+Vector2(-0.31,0.57)*r,color)
		"pause":
			for i in [-1,1]:
				c.pill(p+Vector2(i*r*0.23,0),Vector2(w*1.25,1.08*r),color,4)
		"settings":
			for j in 8:
				var v:=Vector2.from_angle(PI*0.25*j)
				c.draw_line(p+v*0.46*r,p+v*0.71*r,color,w*1.16,true)
			c.draw_arc(p,r*0.41,0,TAU,32,color,w,true)
		"info","help","use","plus","minus":
			var s: String = {"info":"i","help":"?","use":"!","plus":"+","minus":"−"}[name]
			c.txt(s,p,roundi(r*1.43),color)
		"list":
			for i in 3:
				c.pill(p+Vector2(0,(i-1)*r*0.4),Vector2(1.13*r,w),color,3)
		"close":
			for i in [-1,1]:
				var v:=Vector2(0.425,i*0.425)*r
				c.draw_line(p-v,p+v,color,w,true)
		"check":
			c.line_strip([p+Vector2(-0.57,0)*r,p+Vector2(-0.11,0.44)*r,p+Vector2(0.59,-0.46)*r],color,w)
		"reload":
			c.draw_arc(p,r*0.51,-0.3*PI,1.34*PI,33,color,w,true)
			c.triangle(p+Vector2(0.49,-0.89)*r,p+Vector2(0.58,-0.17)*r,p+Vector2(-0.09,-0.28)*r,color)
		"stats":
			for i in 3:
				var height:=r*(0.49+0.32*((i*2)%3))
				c.pill(p+Vector2((i-1)*r*0.42,r*0.55-height*0.5),Vector2(r*0.29,height),color,3)
		"home":
			c.line_strip([p+Vector2(-0.72,0)*r,p-Vector2(0,0.65*r),p+Vector2(0.72,0)*r],color,w)
			c.draw_rect(Rect2(p-Vector2(0.48,0.03)*r,Vector2(0.96,0.6)*r),color)
		"audio","mute":
			c.draw_rect(Rect2(p+Vector2(-0.77,-0.21)*r,Vector2(0.32,0.42)*r),color)
			c.triangle(p-Vector2(0.8,0)*r,p+Vector2(-0.05,0.62)*r,p+Vector2(-0.05,-0.62)*r,color)
			if name=="audio":
				for i in [0.37,0.65]:c.draw_arc(p,r*i,-0.87,0.87,10,color,r*0.11,true)
			else:
				c.draw_line(p+Vector2(0.15,-0.22)*r,p+Vector2(0.6,0.22)*r,color,r*0.13,true)
				c.draw_line(p+Vector2(0.6,-0.22)*r,p+Vector2(0.15,0.22)*r,color,r*0.13,true)
		_:
			if name in Ink.TYPE:
				c.icon(name,p,r*1.52,color)
