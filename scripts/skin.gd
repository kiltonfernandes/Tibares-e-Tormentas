extends "res://scripts/combat.gd"

# Theme for 1280 x 720. The renderer measures every string in the active font.
const INK = Color("091722")
const DARK = Color("0c2029")
const PANEL = Color("122d34")
const RIM = Color("627773")
const GOLD = Color("ffd077")
const COPPER = Color("b0783b")
const CREAM = Color("fff1cf")
const MINT = Color("80ead1")
const MUTED = Color("b5c7c1")
const RED = Color("ff967d")
const SKY = Color("8ad6f7")
const BODY = preload("res://assets/fonts/body.ttf")
const BOLD = preload("res://assets/fonts/bold.ttf")
const DISPLAY = preload("res://assets/fonts/title.ttf")
const PIXEL = preload("res://assets/fonts/pixel.ttf")
const LOGO = preload("res://assets/branding/logo.png")
const HERO = preload("res://assets/branding/hero-landscape.png")
const SCREEN = Rect2(0,0,1280,720)
var art = preload("res://scripts/actors.gd").new()
var board = preload("res://scripts/board.gd").new()
var audio = preload("res://scripts/music.gd").new()
var roster = preload("res://scripts/roster.gd").new()
var clock := 0.0
var elapsed := 0.0
var fade := 0.0
var fonts_title:FontVariation
var backgrounds := {}
var icons: Texture2D
var notice := ""
var notice_left := 0.0
var slow_motion := false
var mouse_mode := false
var over := ""
var gamepad := false
var pause_page := ""
var blocked := false
var mv := 6
var sv := 8
var standalone := false

func init_skin():
	fonts_title = FontVariation.new()
	fonts_title.base_font = DISPLAY
	fonts_title.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("weight"):800}
	for k in ["market","port","warehouse","tavern","map","ending","icons","districts"]:
		var path = "res://assets/world/"+k+".png"
		if ResourceLoader.exists(path):
			backgrounds[k] = load(path)
	icons = backgrounds.get("icons")
	add_child(audio)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func background(key:String) -> Texture2D:
	return backgrounds.get(key,HERO)

func txt(s:String,x:float,y:float,sz:int=20,col:Color=CREAM,w:float=-1,align:int=0,f:Font=BODY):
	if s.is_empty():return
	var fs=sz
	if w>0:
		while fs>14 and f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>w:fs-=1
	var ww:float=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	if w>0:ww=minf(ww,w)
	draw_string(f,Vector2(roundf(x-ww*align/2.0),roundf(y)),s,HORIZONTAL_ALIGNMENT_LEFT,w,fs,col)

func _label(s:String,pos:Vector2,sz:int=18,col:Color=CREAM,align:int=0,w:float=-1):
	txt(s,pos.x,pos.y,sz,col,w,align)

func title(s:String,x:float,y:float,sz:int=42,col:Color=CREAM,w:float=-1,align:int=0):
	txt(s,x+1,y+2,sz,Color("030e18"),w,align,fonts_title)
	txt(s,x,y,sz,col,w,align,fonts_title)

func tag(s:String,x:float,y:float,sz:int=17,col:Color=GOLD,w:float=-1,align:int=0):
	txt(s,x,y,sz,col,w,align,BOLD)

func lines(s:String,w:float,sz:int,f:Font=BODY)->Array:
	var out=[]
	for para in s.split("\n"):
		var line=""
		for word in para.split(" ",false):
			var next=word if line.is_empty() else line+" "+word
			if not line.is_empty() and f.get_string_size(next,0,-1,sz).x>w:
				out.append(line)
				line=word
			else:line=next
		out.append(line)
	return out

func prose(s:String,x:float,y:float,w:float,sz:int=21,col:Color=CREAM,maxlines:int=3,step:int=0):
	var parts=lines(s,w,sz)
	while parts.size()>maxlines and sz>15:
		sz-=1
		parts=lines(s,w,sz)
	for i in mini(parts.size(),maxlines):
		var unit=parts[i]
		if i==maxlines-1 and parts.size()>maxlines:unit+="…"
		txt(unit,x,y+i*(step if step>0 else sz+5),sz,col,w)

func diamond(p:Vector2,r:float,c:Color):
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),c)

func line_gold(x:float,y:float,w:float):
	draw_rect(Rect2(x,y,w,1),COPPER)
	for a in [x,x+w]:
		diamond(Vector2(a,y),3,GOLD)

func panel(r:Rect2,col:Color=DARK,stroke:Color=RIM,ornate:bool=false):
	var a=r.position
	var b=r.end
	draw_rect(Rect2(a+Vector2(1,5),r.size),Color(0.01,0.035,0.055,0.62))
	draw_rect(r,col)
	draw_rect(r.grow(-1),stroke,false,2)
	draw_rect(Rect2(a.x+3,a.y+3,r.size.x-6,2),Color(1,1,1,0.06))
	if ornate:
		draw_rect(r.grow(-6),Color(stroke,.55),false,1)
		for x in [a.x+6,b.x-6]:
			for y in [a.y+6,b.y-6]:
				diamond(Vector2(x,y),6,INK)
				diamond(Vector2(x,y),4,GOLD)

func icon(id:int,x:float,y:float,sz:float=38,dim:bool=false):
	if id<0 or not icons:return
	var step=icons.get_size()/4.0
	var r=Rect2(Vector2(id%4,floori(id/4.0))*step,step)
	draw_texture_rect_region(icons,Rect2(x,y,sz,sz),r,Color(1,1,1,.45 if dim else 1.0))

func active(action:String)->bool:
	return not blocked and not grid_focus and ((mouse_mode and over==action) or (not mouse_mode and clickable_buttons.size()==focus))

func hot(r:Rect2,action:String,enabled:bool=true)->bool:
	var on=enabled and active(action)
	if enabled and not blocked:clickable_buttons.append({"rect":r,"action":action})
	return on

func button(r:Rect2,s:String,act:String,id:int=-1,primary:bool=false,enabled:bool=true):
	var on=hot(r,act,enabled)
	var fill=Color("23575a") if primary else Color("183740")
	var edge=Color("68908a") if primary else Color("486468")
	if on:
		fill=Color("1f6265")
		edge=GOLD
	if not enabled:
		fill=Color("15242c")
		edge=Color("34444a")
	panel(r,fill,edge)
	if on or primary:
		draw_rect(Rect2(r.position.x+2,r.position.y+3,4,r.size.y-6),GOLD if on else MINT)
	if on:
		diamond(r.end-Vector2(12,r.size.y/2.0),4,GOLD)
	var xx=r.get_center().x
	var space=r.size.x-32
	if id>=0:
		var side=minf(49,r.size.y-4)
		icon(id,r.position.x+8,r.get_center().y-side/2,side,not enabled)
		xx+=side*.41
		space-=side
	txt(s,xx,r.get_center().y+7,21 if r.size.y>42 else 18,(GOLD if on else CREAM) if enabled else Color("899596"),space,1,BOLD)

func bar(x:float,y:float,w:float,h:float,v:float,maxv:float,col:Color):
	draw_rect(Rect2(x-1,y-1,w+2,h+2),Color("060f17"))
	var fill=roundf(w*clampf(v/maxf(1,maxv),0,1))
	if fill>0:
		draw_rect(Rect2(x,y,fill,h),col.darkened(.25))
		draw_rect(Rect2(x,y,fill,h*.58),col)

func face(u:Dictionary,r:Rect2,stroke:Color=GOLD):
	draw_rect(r.grow(3),INK)
	art.portrait(self,u,r)
	draw_rect(r.grow(1),stroke,false,2)

func backdrop(key:String,shade:float=.0,drift:float=6.0):
	var delta=0.0 if slow_motion else drift
	var target=Rect2(-delta+delta*sin(clock*.16),-delta+delta*cos(clock*.12),1280+2*delta,720+2*delta)
	draw_texture_rect(background(key),target,false)
	if shade>0:draw_rect(SCREEN,Color(0.015,0.057,0.098,shade))

func motes(count:int=34):
	if slow_motion:return
	for i in count:
		var p=Vector2(fposmod(217.7*i+clock*(3+i%9),1280),fposmod(329.3*i-clock*(7+i%14)+6*sin(clock+i),720))
		var k=(.5+.5*sin(clock*1.4+i))*.8
		diamond(p,2.4+i%3,Color(1,.67,.16,.2*k))
		draw_rect(Rect2(p,Vector2(2,2)),Color(1,.9,.52,k))

func band(y:float,h:float):
	draw_rect(Rect2(0,y,1280,h),Color("091b26f7"))
	draw_rect(Rect2(0,y+h-2 if y==0 else y,1280,2),COPPER)

func prompt(s:String):
	band(664,56)
	txt(s,640,699,18,MUTED,1220,1,BOLD)

func toast(s:String):
	notice=s
	notice_left=2.4

func die(p:Vector2,n:int,rolling:bool=false,r:float=49):
	var a=clock*5 if (rolling and not slow_motion) else 0.0
	var rim=PackedVector2Array()
	for j in 6:rim.append(p+Vector2.from_angle(a-PI*.5+j*PI/3)*r)
	draw_colored_polygon(rim,Color("a02739"))
	var core=PackedVector2Array()
	for j in 3:core.append(p+Vector2.from_angle(a+PI*.5+j*TAU/3)*r*.69)
	draw_colored_polygon(core,Color("dd4836"))
	for j in 6:
		draw_line(rim[j],rim[(j+1)%6],GOLD,3,true)
		var k=posmod(floori((j+1.0)/2.0)+1,3)
		draw_line(rim[j],core[k],Color("ffb15a"),1.5,true)
	for j in 3:draw_line(core[j],core[(j+1)%3],GOLD,2,true)
	tag(str(1+int(clock*20)%20 if rolling else n),p.x,p.y+7,24,CREAM,r,1)
