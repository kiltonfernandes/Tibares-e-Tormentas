extends RefCounted
# The stage is painted once, one art pixel per 2 screen units. Animation and
# cell selection share the same raised tile coordinates.
const DIM := 8
const HX := 56
const HY := 28
const LIFT := 14
const BASE := Vector2(486,152)
const SKY := Color("74f6ed")
const SUN := Color("ffdc75")
const FOE := Color("ff856d")
const LEAF := Color("78eda4")
const DARK := Color("151829")
const GROUND := [
	[0x5b4850,0x9b7763,0xa7816c,0xb89174,0xc19a7f,0xd1ad87,0xf1c99b],
	[0x50383d,0x87543c,0x925f44,0x9d6445,0xa96c4d,0xbc8152,0xe6af70],
	[0x34334c,0x65647a,0x737289,0x79798c,0x83859a,0x8b92a4,0xadb3b7],
	[0x37484e,0x677267,0x727f69,0x798473,0x858e77,0x97a27c,0xc2c390],
	[0x3d3546,0x795744,0x79503e,0x845543,0x9b654d,0xab7352,0xce945d],
	[0x40374a,0x73606a,0x7f6c73,0x917d80,0x9a8383,0xa99186,0xc6a597]
]
const TERRAINS := ["market","dock","alley","courtyard","warehouse","stairs"]
const WOODS := [1,4]
const RING := [Vector2(0,-28),Vector2(56,0),Vector2(0,28),Vector2(-56,0)]
var _stage:ImageTexture
var _seed:String=""
var _canvas:Image
var _rand:=RandomNumberGenerator.new()
var _events:Array=[]
var _lanterns:Array[Vector2]=[]
var _terrain:=0
var _time:=0.0
var _sprites:Dictionary={}

func iso(c,cell:Vector2i)->Vector2:
	return BASE + Vector2((cell.x-cell.y)*HX,(cell.x+cell.y)*HY-c._height(cell)*LIFT)

func cell_at(c,p:Vector2)->Vector2i:
	if p.x<0 or p.x>=974 or p.y<66 or p.y>=615:
		return Vector2i(-1,-1)
	var hovered:=Vector2i(-1,-1)
	var closest:=2.0
	# Preserve the frontmost diamond on shared edges.
	for y in range(DIM):
		for x in range(DIM):
			var q:=Vector2i(x,y)
			var d:=p-iso(c,q)
			var score:float=absf(d.x)/HX+absf(d.y)/HY
			if score<=1.0 and score<=closest:
				hovered=q
				closest=score
	# On attack, prioritize the sprite above the tile behind it.
	if not c.selection.is_empty() and c.selection!="move":
		var best:=1.0
		if c.selection=="attack":
			for q in c.obstacles:
				if not c._can_target(q,c.selection): continue
				var top:=iso(c,q)-Vector2(0,20)
				var score:float=((p-top)/Vector2(26,23)).length_squared()
				if score<best:
					best=score
					hovered=q
		for a in c.party+c.enemies:
			if a.hp<=0 or not c._can_target(a.position,c.selection): continue
			var top:=iso(c,a.position)-Vector2(0,27)
			var score:float=((p-top)/Vector2(19,28)).length_squared()
			if score<best:
				best=score
				hovered=a.position
	return hovered

func _rect(x:int,y:int,w:int,h:int,col:int)->void:
	if w<=0 or h<=0: return
	_canvas.fill_rect(Rect2i(x,y,w,h),Color.hex((col<<8)|255))

func _stroke(x:int,y:int,xx:int,yy:int,col:int,thick:int=1)->void:
	var n:=maxi(1,maxi(absi(xx-x),absi(yy-y)))
	for i in range(n+1):
		_rect(x+roundi(float(xx-x)*i/n),y+roundi(float(yy-y)*i/n),thick,thick,col)

func _ell(x:int,y:int,w:int,h:int,col:int)->void:
	for i in range(-h,h+1):
		var a:=roundi(w*sqrt(maxf(0.0,1.0-float(i*i)/(h*h))))
		_rect(x-a,y+i,2*a+1,1,col)

func _diamond(x:int,y:int,half:int,col:int)->void:
	for j in range(-half/2,half/2):
		var a:=half-absi(j*2+1)
		_rect(x-a,y+j,2*a,1,col)

func _green(x:int,y:int,n:int=6,red:bool=true)->void:
	for k in range(n):
		var x1:=x+_rand.randi_range(-7,7)
		var y1:=y+_rand.randi_range(-3,3)
		var a:=_rand.randi_range(2,5)
		var b:=_rand.randi_range(2,4)
		_ell(x1,y1,a,b,0x16393a)
		_ell(x1,y1-1,a-1,b-1,[0x35633d,0x366548,0x547f39][k%3])
		_rect(x1-2,y1-b,3,1,0xa6b841)
		if red and k%4==0:
			_rect(x1-1,y1-2,3,3,0xbb3737)
			_rect(x1-1,y1-2,2,1,0xff8b3a)
			_rect(x1-1,y1-1,1,1,0xffcc49)

func _palm(x:int,y:int,side:int,s:int=6)->void:
	for i in range(s):
		_rect(x-3,y-6,7,8,0x222132)
		_rect(x-2,y-6,5,7,0x613739)
		_rect(x-1,y-5,2,5,0xa36538)
		_rect(x-1,y-4,1,2,0xd59650)
		x+=side if i<4 else 0
		y-=6
	for j in range(9):
		var dx:float=cos(j*TAU/9.0)
		var dy:float=sin(j*TAU/9.0)*0.63
		var length:=_rand.randi_range(23,33)
		for k in range(length):
			var px:=x+roundi(k*dx)
			var py:=y+roundi(k*dy-0.65*k+0.023*k*k)
			var span:=roundi(6.0*sin(float(k)*PI/length))
			_rect(px-1,py-1,3,span+3,0x123438)
			_rect(px,py,2,span+1,[0x256455,0x366a3e,0x699538][j%3])
			if k%5!=0: _rect(px,py+1,2,1,0xbfc043 if dy<0 else 0x88ad41)
			if k%4==1: _rect(px,py+span,1,3,0x184438)
	for i in [-5,1,6]:
		_ell(x+i,y+4,3,4,0x462c2d)
		_rect(x+i-1,y+1,3,3,0xac692e)

func _lamp(x:int,y:int)->void:
	_rect(x-4,y-6,9,13,0x281e2a)
	_rect(x-6,y-5,13,2,0x352433)
	_rect(x-5,y+4,11,2,0x362433)
	_rect(x-3,y-3,7,7,0xe67530)
	_rect(x-2,y-2,4,5,0xffcf4f)
	_rect(x-1,y-2,2,4,0xffffbf)
	_rect(x-4,y-6,8,1,0xb56634)
	_rect(x-1,y-9,3,3,0x291b22)
	_lanterns.append(Vector2(2*x,2*y))

func _awning(x:int,y:int,red:bool)->void:
	var shade:=0x8c2837 if red else 0x154359
	var light:=0xe34637 if red else 0x20848a
	var mid:=0xc03835 if red else 0x266874
	_rect(x-31,y+1,62,27,0x281d29)
	_rect(x-27,y+6,54,15,0x543034)
	for side in [-1,1]:
		var k:int=x+side*30
		_rect(k-2,y-18,5,49,0x231e27)
		_rect(k-1,y-17,2,46,0x78442c)
		_rect(k-1,y-17,1,44,0xce7734)
		_rect(k-3,y-19,7,4,0x452630)
		_rect(k-2,y-19,5,1,0xd9a355)
	_rect(x-31,y+17,63,12,0x342332)
	_rect(x-30,y+19,61,7,0x794029)
	_rect(x-30,y+19,61,2,0xb76937)
	for j in range(4):
		_rect(x-28+15*j,y+13,14,7,0x60352c)
		_rect(x-28+15*j,y+16,13,2,0xe49440)
		for p in range(12):
			var u:=x+j*15-27+_rand.randi_range(0,11)
			var v:=y+_rand.randi_range(11,15)
			_rect(u,v,3,3,[0xa32e31,0xc37b24,0x4c743a,0x952734][j])
			_rect(u,v,2,1,[0xff6838,0xffdb48,0xc8d849,0xfa5550][j])
	for j in range(10):
		var k:=x-35+j*7
		var white:bool=j%2==0
		_rect(k,y-15,7,20,0x3d2529)
		_rect(k,y-14,7,13,0xe9b881 if white else light)
		_rect(k,y-13,7,2,0xffdfaa if white else 0xfc974a if red else 0x63c7b2)
		_rect(k,y-4,7,3,0xf4cf92 if white else mid)
		_rect(k,y-1,7,5,0xae714c if white else shade)
		_rect(k+1,y+2,5,3,0xbe8759 if white else shade)
	_rect(x-35,y-16,70,2,0x472932)
	_rect(x-34,y-16,68,1,0xf1c176)
	_lamp(x+(-30 if red else 30),y+10)

func _barrel(x:int,y:int)->void:
	_ell(x,y,10,4,0x211e26)
	_rect(x-8,y-18,17,18,0x2a2028)
	_rect(x-7,y-17,15,17,0x57312c)
	for j in range(4):
		_rect(x-6+3*j,y-17,2,17,0x8b4729 if j==3 else 0xa25b30)
	for j in [-13,-5]:
		_rect(x-8,y+j,17,3,0x252331)
		_rect(x-7,y+j,13,1,0x646371)
		_rect(x-4,y+j,2,1,0xbab196)
	_ell(x,y-18,8,3,0x35212a)
	_ell(x,y-18,7,2,0xc08548)
	_ell(x,y-18,5,1,0x804430)

func _crate(x:int,y:int)->void:
	_diamond(x,y,19,0x302631)
	for i in range(-16,16):
		var rise:=absi(i)/2
		_rect(x+i,y-27+rise,1,26-rise*2,0x271e2e)
		_rect(x+i,y-24+rise,1,20-rise*2,0x7d4128 if i>=0 else 0xa65732)
		_rect(x+i,y-26+rise,1,14-rise*2,0xca7b3b if i%5 else 0xab5b34)
		var edge:=y-10-rise
		_rect(x+i,edge,1,12,0x4a2a29)
		_rect(x+i,edge+1,1,2,0xe8a34f if i<0 else 0xb6662f)
		_rect(x+i,edge+3,1,7,0xab5e2e if i<0 else 0x85402a)
		_rect(x+i,edge+10,1,1,0xd39247 if i<0 else 0xbd7135)
		if i%4==0: _rect(x+i,edge+3,1,7,0x6b3724)
	for a in [-1,1]:
		var k:int=x+13*a
		_stroke(x,y-11,k,y-17,0xffc76b if a<0 else 0xde8944)
		_stroke(x,y-23,k,y-17,0xf3b769)
		_stroke(x,y-1,k,y-14,0x53282b,3)
		_stroke(x,y-2,k,y-15,0xc88a43 if a<0 else 0xa1572b,2)
		_rect(k,y-16,2,11,0xc68649 if a<0 else 0x9c532b)
		_rect(k,y-15,1,1,0xf6d590)
		_rect(k,y-7,1,1,0xf6d590)
	_rect(x-1,y-10,3,11,0xd48941)
	_rect(x+1,y-10,1,11,0x844126)
	_rect(x-1,y-9,1,1,0xffdf8a)

func _tile(x:int,y:int,seed_num:int,h:int)->void:
	var palette:Array=GROUND[_terrain]
	var wood:=_terrain in WOODS
	# Stone sides are drawn below the floor plane, in back-to-front order.
	for i in range(-28,28):
		var v:=y+13-absi(i*2+1)/4
		var d:=14+h*7
		var edge:bool=i<0
		_rect(x+i,v,1,d+3,0x211e29)
		_rect(x+i,v,1,d-1,0x633f38 if edge else 0x45313a)
		_rect(x+i,v,1,3,0x875941 if edge else 0x704334)
		_rect(x+i,v+4,1,4,0x704639 if edge else 0x53323b)
		_rect(x+i,v+9,1,3,0x59373a if edge else 0x412836)
		_rect(x+i,v+d-2,1,1,0x956042 if edge else 0x66373b)
		if i%13==0:
			_rect(x+i,v+3,1,5,0x362638)
		if (i+6)%13==0:
			_rect(x+i,v+9,1,5,0x302638)
		if (i+4)%13==0:
			_rect(x+i,v+4,4,1,0x936048 if edge else 0x653c3c)
	var tones:Array[Color]=[]
	var brightness:=0.91+float((seed_num*5+seed_num/3)%8)*0.02
	for ink in palette:
		tones.append(Color.hex((ink<<8)|255)*Color(brightness,brightness,brightness,1.0))
	# Inverse isometric mapping. Each paver has bevel highlights, seeded wear,
	# and a half-brick offset. Warehouse planks carry grain and nail marks.
	for j in range(-14,14):
		var w:=28-absi(2*j+1)
		for i in range(-w,w):
			var a:=(i+2*j+56)/2
			var b:=(2*j-i+56)/2
			var uu:=a+(9 if b/7%2==1 else 0)
			var salt:=absi((uu/18)*215+(b/7)*191+(seed_num*139))
			var idx:=2+salt%3
			var grain:=(a*29+b*37+seed_num*11)%47
			if wood:
				idx=2+(b/7+seed_num*11)%3
				if b%7==0: idx=1
				elif b%7==1: idx+=1
				elif (a+3*b+salt)%13<4 and b%4==2: idx-=1
				if (a==16 or a==39) and b%7==3: idx=0
			else:
				if uu%18==0 or b%7==0: idx=1
				elif uu%18==1 or b%7==1: idx+=1
				elif grain==0: idx+=1
				elif grain==2: idx-=1
			if i==-w or i==w-1 or j==-14 or j==13: idx=0
			elif j<0 and (i==-w+1 or i==w-2): idx=6
			elif j>0 and (i==-w+1 or i==w-2): idx=1
			_canvas.set_pixel(x+i,y+j,tones[idx])
	if h>0:
		_stroke(x-25,y,x,y+12,palette[6])
		_stroke(x,y+12,x+25,y,palette[5])
	if not wood and seed_num%11==2:
		for n in range(4):
			_rect(x+n*3-8,y-1+n/2,2,1,0x70604f)
			_stroke(x+n*3-8,y-1+n/2,x+n*3-9,y-randi_seeded(seed_num+n)-1,0x6e7939)

func randi_seeded(i:int)->int:
	return (i*127)%4+1

func _warehouse_wall()->void:
	# Mortised posts, clerestory windows and dangling lamps.
	for x in range(0,490,34):
		var y:=100+absi(x-243)/4
		_rect(x,32,34,y-32,0x251e2a)
		_rect(x+2,32,31,y-35,0x352430)
		for v in range(35,y-4,8):
			_rect(x+2,v,31,2,0x472d2d)
			_rect(x+3+(v%5),v+4,17,1,0x432b31)
		if x%68==0:
			_rect(x+5,36,24,34,0x111829)
			_rect(x+7,39,20,28,0x864034)
			for j in range(4):
				for k in range(3):
					_rect(x+8+k*6,40+j*6,5,5,[0xb46331,0xe88a3c,0xf6ab48,0xffca74][j])
					_rect(x+8+k*6,40+j*6,1,5,0xfbb953)
			_rect(x+3,66,28,4,0x211925)
			_rect(x+4,66,25,1,0xb36634)
		_rect(x-2,32,6,y-32,0x171725)
		_rect(x,32,3,y-35,0x613a32)
		_rect(x,32,1,y-35,0x865237)
	for side in [-1,1]:
		for j in range(4):
			var x:int=243+side*(114+j*30)
			for k in range(1+j/2):
				_crate(x+6*k,108+j*9-k*14)
		_barrel(243+side*182,140)
		_barrel(243+side*197,141)
		for i in range(4):
			var x:int=243+side*(76+48*i)
			for k in range(4+i*2):
				_rect(x-1,33+k*4,3,5,0x201d23)
				_rect(x,33+k*4,1,2,0x856046)
			_lamp(x,57+i*8)

func _dock_details()->void:
	for side in [-1,1]:
		for i in range(4):
			var x:int=243+side*(75+45*i)
			var y:int=65+20*i
			_rect(x-4,y-32,9,37,0x1b2737)
			_rect(x-2,y-34,5,38,0x593940)
			_rect(x-2,y-33,2,34,0x9a5636)
			_ell(x,y-32,5,2,0xc18a4e)
			for k in [1,4]:
				_rect(x-5,y-30+k,11,2,0xe2ae64)
			if i<3:
				for j in range(45):
					var s:=sin(PI*j/45.0)
					var y2:=roundi(y-25+s*8+j*20/45.0)
					_rect(x+side*j,y2,1,2,0x473441)
					_rect(x+side*j,y2,1,1,0xc68f58)
			if i%2==1:
				_lamp(x+6*side,y-14)
			else:
				_barrel(x+21*side,y)
				_crate(x+8*side,y-4)

func _bazaar()->void:
	for side in [-1,1]:
		for i in range(16):
			var x:int=243+side*(75+i*11)
			var y:int=55+i*6
			_green(x,y,7,i%2==0)
		_palm(243+side*208,99,-side,8)
		_palm(243+side*87,82,side)
		_awning(243+side*154,76,side<0)
		_awning(243+side*213,114,side>0)
		_barrel(243+side*189,95)
		_barrel(243+side*119,101)
		_crate(243+side*165,120)
		_green(243+side*142,108)
		for j in range(135):
			var x:int=243+side*(90+j)
			var y:=roundi(36+sin(PI*j/135)*16)
			_rect(x,y,1,1,0x281f28)
			if j%17==4:
				for k in range(10):
					var a:=(10-k)/2
					_rect(x-a,y+k+1,2*a+1,1,[0xce483d,0xf8bd4a,0x279e9b][(j/17)%3])

func _garden()->void:
	for side in [-1,1]:
		for j in range(4):
			var x:int=243+side*(85+j*42)
			var y:int=64+j*20
			for k in range(4):
				_green(x+_rand.randi_range(-20,20),y+_rand.randi_range(-6,2),9,_terrain==3)
			_palm(x,y,-side,4+j)
			if j%2==1:
				_rect(x+9,y-23,3,22,0x342331)
				_lamp(x+10,y-26)
			if _terrain==2:
				_crate(x+side*11,y+10)
			elif _terrain==5:
				for k in range(7):
					var u:int=x+side*k*4
					_rect(u,y+k*3,11,5,0x312d42)
					_rect(u,y+k*3,11,2,0xae8170)

func _shore()->void:
	# Small local decoration at the front edge. Keep silhouettes clear.
	for side in [-1,1]:
		for i in range(8):
			var x:int=243+side*(i*28+14)
			var y:=300-(i*14+7)
			if _terrain in WOODS:
				_rect(x-2,y-14,5,21,0x2e2430)
				_rect(x-1,y-12,2,18,0x87452a)
				_ell(x,y-14,3,1,0xe1994e)
				_rect(x-3,y-11,7,1,0xcf8344)
			elif i%2==1:
				for k in range(10):
					var cx:int=x+_rand.randi_range(-8,8)
					var cy:=y-_rand.randi_range(3,12)
					for z in range(_rand.randi_range(3,15)):
						_rect(cx+z/5,cy+z,3,2,0x164039)
						if z%4==0: _rect(cx+z/5-1,cy+z,3,2,0x5b8637)
						if z%3==1: _rect(cx+z/5+1,cy+z,3,2,0x83a239)
				_green(x,y-8,4,true)
		# Frame foreground with local flotsam and low foliage.
		if _terrain==4:
			for j in range(4):
				var x:int=243+side*(120+31*j)
				_crate(x,317-j*7)
				_barrel(x-17,322-j*7)
			_lamp(243+side*183,265)
		else:
			_palm(243+side*225,322,side,9)
			for j in range(13):
				var x:int=243+side*(110+j*11)
				_green(x,312-2*j,10,j%3==0)
			_barrel(243+side*171,310)
			_crate(243+side*197,307)
			_lamp(243+side*171,283)

func _balcony()->void:
	# A continuous rear apron anchors the stalls and mooring posts. The
	# bright brass inlay separates playable squares from scenery.
	var brick:=_terrain not in WOODS
	for i in range(488):
		var rise:=absi(i-243)/2
		var bottom:=62+rise
		var top:=bottom-61 if _terrain==1 else bottom-51
		top=maxi(30,top)
		var depth:=bottom-top
		var base_col:int=[0x4d373b,0x4c3535,0x343343,0x283f40,0x392630,0x433342][_terrain]
		var line_col:int=[0x6e4b3e,0x6a4638,0x454254,0x405548,0x523337,0x54414c][_terrain]
		_rect(i,top,1,depth+2,base_col)
		for n in range(0,depth,6 if brick else 4):
			_rect(i,top+n,1,1,line_col)
		for k in range(5):
			if (i+7*k+rise)%13==0: _rect(i,top+7*k,1,4,line_col)
		_rect(i,bottom-6,1,14,0x1c1a27)
		_rect(i,bottom-6,1,1,0xb27645)
		_rect(i,bottom-4,1,1,0x5a3b30)
		if i%14==0: _rect(i,bottom-4,2,2,0xb88444)
		if top>30:
			_rect(i,top-2,1,1,0x8e5c3f)
			_rect(i,top-1,1,1,0x2e252d)
	if _terrain in [2,3,5]:
		for side in [-1,1]:
			for i in range(21):
				var a:int=243+side*(56+i*9)
				var b:int=43+i*4
				_green(a,b,8,_terrain==3)

func _step_trim()->void:
	# Small cleats and dark inset front edges emphasize the ledge.
	for side in [-1,1]:
		for n in range(222):
			var x:int=243+side*n
			var y:=286-n/2
			_rect(x,y+12,1,1,0x302132)
			_rect(x,y+13,1,1,0x98533a if side<0 else 0x6c3740)
			_rect(x,y+15,1,1,0x241e2e)
			if n%28==0:
				_rect(x-3,y+3,7,10,0x342530)
				_rect(x-2,y+4,5,8,0x744636)
				_rect(x-1,y+5,3,2,0xf1ae58)
				_rect(x-1,y+9,3,2,0xc5853f)

func _bake(c,signature:String)->void:
	_seed=signature
	_events.clear()
	_lanterns.clear()
	_rand.seed=278+_terrain
	_canvas=Image.create(488,360,false,Image.FORMAT_RGBA8)
	_balcony()
	match _terrain:
		0: _bazaar()
		1: _dock_details()
		4: _warehouse_wall()
		_: _garden()
	_diamond(243,192,225,0x161e29)
	for layer in range(DIM*2-1):
		for x in range(DIM):
			var y:=layer-x
			if y<0 or y>=DIM: continue
			var q:=Vector2i(x,y)
			var p:=iso(c,q)*0.5
			_tile(int(p.x),int(p.y),q.x*5+q.y*7,c._height(q))
	_step_trim()
	_shore()
	_canvas.resize(976,720,Image.INTERPOLATE_NEAREST)
	_stage=ImageTexture.create_from_image(_canvas)
	if _sprites.is_empty():
		_canvas=Image.create(42,37,false,Image.FORMAT_RGBA8)
		_crate(21,31)
		_canvas.resize(84,74,Image.INTERPOLATE_NEAREST)
		_sprites.crate=ImageTexture.create_from_image(_canvas)
		_canvas=Image.create(68,68,false,Image.FORMAT_RGBA8)
		for y in range(68):
			for x in range(68):
				var distance:=clampf(Vector2(x-34,y-34).length()/34,0.0,1.0)
				_canvas.set_pixel(x,y,Color(1.0,0.7,0.3,0.4*pow(1.0-distance,2)))
		_sprites.glow=ImageTexture.create_from_image(_canvas)
	_canvas=null

func _border(c,p:Vector2,col:Color,scale:float=1.0,w:float=2.0,opacity:float=0.0)->void:
	var points:=PackedVector2Array()
	for t in RING: points.append(p+t*scale)
	if opacity>0.0:
		c.draw_colored_polygon(points,Color(col,opacity))
	points.append(points[0])
	c.draw_polyline(points,col,w)

func _corners(c,p:Vector2,col:Color)->void:
	for i in range(4):
		var center:Vector2=p+RING[i]
		var left:=center.lerp(p+RING[(i+1)%4],0.28)
		var right:=center.lerp(p+RING[(i+3)%4],0.28)
		var line:=PackedVector2Array([left,center,right])
		c.draw_polyline(line,DARK,7)
		c.draw_polyline(line,col,4)

func _route(c,start:Vector2i,end:Vector2i)->Array[Vector2i]:
	var out:Array[Vector2i]=[end]
	var prev:=end
	var n:int=c.reachable_cache.get(end,0)
	if n<1: return [start,end]
	while n>1:
		for d in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]:
			var check:Vector2i=prev+d
			if c.reachable_cache.get(check,-1)==n-1 and absi(c._height(prev)-c._height(check))<=1:
				out.push_front(check)
				prev=check
				break
		n-=1
	out.push_front(start)
	return out

func _shade_cells(c,t:float)->void:
	var a:Dictionary=c._actor()
	var selection:String=c.selection if not a.is_enemy else ""
	var cursor:Vector2i=c.hovered_cell
	var spec:Dictionary=c._skill(a,selection) if selection.begins_with("skill") else {}
	var support:bool=spec.get("kind","") in ["heal","shield","guard","summon","rally"]
	var pulse:=sin(t*4.0)*0.5+0.5
	var area:bool=spec.get("kind","")=="area" and c._can_target(cursor,selection)
	for y in range(DIM):
		for x in range(DIM):
			var q:=Vector2i(x,y)
			var p:=iso(c,q)
			var active:bool=not selection.is_empty() and c._can_target(q,selection)
			if active and selection=="move":
				_border(c,p,Color(SKY,0.8),0.93,2,0.38)
				c.draw_rect(Rect2(p-Vector2(3,2),Vector2(6,4)),Color("cefff0"))
			elif active:
				_border(c,p,LEAF if support else FOE,0.93,3,0.42+pulse*0.18)
				_border(c,p,Color("fff2cf"),0.8,1)
			elif selection!="" and selection!="move" and c._in_range(q,selection):
				_border(c,p,Color(LEAF if support else FOE,0.35),0.94,1,0.20)
			if area and c._distance(cursor,q)<=1:
				_border(c,p,SUN,0.9,3.0,0.28)
			if c.floor_effects.has(q):
				var hot:bool=c.floor_effects[q].kind=="fire"
				var tint:=Color("ff743b") if hot else Color("7cedff")
				_border(c,p,tint,0.79,2,0.22+pulse*0.16)
				for i in 3:
					var flame:=p+Vector2((i-1)*20,9)
					if hot:
						var rise:=int(2*sin(t*6+i*2))
						c.draw_rect(Rect2(flame+Vector2(-5,-7),Vector2(10,7)),Color("fa5329"))
						c.draw_rect(Rect2(flame+Vector2(-2,-11+rise),Vector2(5,9-rise)),Color("ffcf4b"))
					else:
						c.draw_line(flame-Vector2(5,4),flame+Vector2(5,4),tint,2)
						c.draw_line(flame-Vector2(-5,4),flame+Vector2(-5,4),Color("fffaf5"),2)
			if c.traps.has(q):
				_border(c,p,Color("ffc777"),0.7,2.0,0.2)
				for dx in [-13,0,13]:
					var s:=p+Vector2(dx,5)
					c.draw_colored_polygon(PackedVector2Array([s+Vector2(-7,2),s+Vector2(0,-14),s+Vector2(8,2)]),DARK)
					c.draw_colored_polygon(PackedVector2Array([s+Vector2(-4,0),s+Vector2(0,-10),s+Vector2(2,0)]),Color("ffd8b5"))
			if q in c.danger_cells:
				_border(c,p,Color("ff6850"),0.96,3.0,0.42+pulse*0.18)
				for dx in [-7,0,7]:
					c.draw_line(p+Vector2(dx-7,8),p+Vector2(dx+7,-8),Color("ffd191"),3)
			if q==a.position:
				_border(c,p,SUN,0.86,3,0.2)
			if q==cursor:
				_corners(c,p,Color("fff8d1"))
	if selection=="move" and c.reachable_cache.has(cursor):
		var path:=_route(c,a.position,cursor)
		for i in range(path.size()-1):
			var p:=iso(c,path[i])
			var q:=iso(c,path[i+1])
			for j in range(4):
				var m:=p.lerp(q,(j+fmod(t*3,1.0))*0.25)
				c.draw_rect(Rect2(m-Vector2(3,3),Vector2(6,6)),DARK)
				c.draw_rect(Rect2(m-Vector2(2,2),Vector2(4,4)),Color("e3fff1"))

func fx(c,from_cell:Vector2i,to_cell:Vector2i,kind:String,label:String)->void:
	var path:Array[Vector2i]=[from_cell,to_cell]
	var duration:=0.82
	if kind=="move":
		if c._actor().get("position")==to_cell:
			path=_route(c,from_cell,to_cell)
		duration=clampf(0.080*(path.size()-1),0.13,0.44)
	var delay:=0.0
	for e in _events:
		if kind!="move" and e.kind=="move" and e.dst==from_cell:
			delay=maxf(delay,e.start+e.duration-_time)
	_events.append({"src":from_cell,"dst":to_cell,"kind":kind,"label":label,"start":_time+delay,"duration":duration,"path":path})

func _event_color(kind:String)->Color:
	match kind:
		"heal","shield","guard":return LEAF
		"poison":return Color("d6f751")
		"frost","slow":return Color("91e6ff")
		"magic","stun","drain","sneak":return Color("dbacff")
		"hit","push","thrust","heavy","summon":return SUN
		"miss":return Color("d9cfb8")
		_:return Color("ff8450")

func _paint_events(c,t:float)->void:
	for effect in _events:
		var u:float=(t-effect.start)/effect.duration
		if u<0.0 or u>=1.0 or effect.kind=="move": continue
		var a:=iso(c,effect.src)-Vector2(0,28)
		var b:=iso(c,effect.dst)-Vector2(0,25)
		var col:=_event_color(effect.kind)
		var travel:=minf(1.0,u*3.75)
		var hp:=a.lerp(b,travel)-Vector2(0,sin(travel*PI)*19.0)
		if travel<1.0 and effect.src!=effect.dst and effect.kind not in ["miss","warning","trap"]:
			var v:Vector2=(b-a).normalized()
			for j in range(6,0,-1):
				var z:=float(8-j)
				c.draw_rect(Rect2(hp-v*float(j*4)-Vector2(z,z)*0.5,Vector2(z,z)),Color(col,z/8))
			c.draw_rect(Rect2(hp-Vector2(5,5),Vector2(10,10)),col)
			c.draw_rect(Rect2(hp-Vector2(3,3),Vector2(6,6)),Color("fff6ce"))
		elif u>0.22:
			var z:float=clampf((u-0.22)/0.78,0.0,1.0)
			if effect.kind not in ["miss","warning"]:
				var ray:=Vector2.RIGHT.rotated(z*1.2)
				for j in range(12):
					var offset:Vector2=ray*(10+z*(32+(j%3)*12))
					var size:float=float(6-j%3)*(1.0-z)+1
					if effect.kind in ["heal","shield"]:
						offset=offset*0.7-Vector2(0,z*18)
						if j%3==0:
							c.draw_rect(Rect2(b+offset-Vector2(size,0),Vector2(size*3,size)),Color(col,1-z))
							c.draw_rect(Rect2(b+offset-Vector2(0,size),Vector2(size,size*3)),Color(col,1-z))
					c.draw_rect(Rect2(b+offset,Vector2(size,size)),Color(col,1-z))
					ray=ray.rotated(TAU/12)
				if z<0.6:
					if effect.kind in ["thrust","heavy","hit","sneak","push"]:
						c.draw_line(b+Vector2(-21,24),b+Vector2(24,-21),Color(col,1-z*1.5),6)
						c.draw_line(b+Vector2(-16,19),b+Vector2(21,-16),Color(1,1,1,1-z*1.6),2.5)
					else:
						c.draw_arc(b,10+z*44,0,TAU,16,Color(col,1-z*1.6),4)
			if effect.label!="":
				var place:=Vector2(clampf(b.x,52,907),maxf(94,b.y-37-z*34))
				var opacity:=clampf(4.0-z*4.0,0.0,1.0)
				for off in [Vector2(0,2),Vector2(1,-1),Vector2(-1,-1)]:
					c._label(effect.label,place+off,22,Color(DARK,opacity),1,120)
				c._label(effect.label,place,22,Color(col,opacity),1,120)

func _actor_position(c,unit:Dictionary,t:float)->Dictionary:
	var p:=iso(c,unit.position)+Vector2(0,2)
	var pose:="idle"
	var flip:bool=unit.is_enemy
	for e in _events:
		if t<e.start: continue
		var u:float=(t-e.start)/e.duration
		if e.kind=="move" and e.dst==unit.position:
			var n:float=clampf(u,0.0,0.99999)*(e.path.size()-1)
			var prev:=iso(c,e.path[int(n)])
			var next:=iso(c,e.path[int(n)+1])
			p=prev.lerp(next,fmod(n,1.0))-Vector2(0,absf(sin(n*PI))*7)
			pose="move"
			flip=next.x<prev.x
		elif e.src==unit.position and u<0.30 and e.kind!="move":
			pose="attack" if e.kind in ["hit","thrust","heavy","sneak","push","miss"] else "cast"
			var target:=iso(c,e.dst)
			flip=target.x<p.x
			p+=(target-p).normalized()*sin(u*PI/0.3)*(10 if pose=="attack" else 3)
		elif e.dst==unit.position and u>0.24 and u<0.5 and e.kind not in ["miss","heal","warning","shield","summon"]:
			p.x+=sin(u*50.0)*4
			pose="hit"
	var h:=63.0
	if unit.get("is_coin",false): h=51
	if unit.get("is_boss",false): h=89
	if unit.get("race","") in ["Goblin","Halfling","Gnomo"]: h=52
	return {"p":p.round(),"pose":pose,"flip":flip,"h":h,"unit":unit}

func _shadow(c,p:Vector2,w:float)->void:
	var poly:=PackedVector2Array()
	for j in range(12):
		var q:=Vector2.RIGHT.rotated(TAU*j/12)*Vector2(w,w*0.43)
		poly.append((p+q).round())
	c.draw_colored_polygon(poly,Color(0.06,0.065,0.1,0.52))

func _pieces(c,t:float)->void:
	var pieces: Array=[]
	var active:Dictionary=c._actor()
	for unit in c.party+c.enemies:
		if unit.hp<=0: continue
		pieces.append(_actor_position(c,unit,t))
	for q in c.obstacles:
		pieces.append({"p":iso(c,q)+Vector2(0,8),"tile":q})
	pieces.sort_custom(func(a,b):return a.p.y<b.p.y)
	for item in pieces:
		var p:Vector2=item.p
		if item.has("tile"):
			_shadow(c,p,34)
			c.draw_texture(_sprites.crate,p-Vector2(42,62))
			if item.tile==c.hovered_cell:
				c._label("Caixa",p-Vector2(-1,55),15,DARK,1)
				c._label("Caixa",p-Vector2(0,56),15,SUN,1)
			continue
		var unit:Dictionary=item.unit
		var current:bool=unit.id==active.id
		var h:float=item.h
		var col:Color=FOE if unit.is_enemy else SKY
		_shadow(c,p,27 if current else 23)
		if current:
			_border(c,p,SUN,0.49,3,0.28)
		elif c.hovered_cell==unit.position:
			_border(c,p,col,0.5,3,0.16)
		c.art.pawn(c,unit,p,h,t,item.pose,item.flip)
		if unit.get("summon",0)>0:
			# The caster binds a little firefly to an ally for three pulses.
			var wisp:Vector2=(p+Vector2(28+sin(t*3)*5,-h*.68+cos(t*4)*5)).round()
			c.draw_circle(wisp,15,Color("ffe78044"))
			for sign_x in [-1,1]:
				var wing:=wisp+Vector2(7*sign_x,-3+roundf(3*sin(t*20)))
				c.draw_rect(Rect2(wing-Vector2(3,2),Vector2(6,4)),Color("ffeebb"))
			c.draw_rect(Rect2(wisp-Vector2(5,6),Vector2(10,12)),DARK)
			c.draw_rect(Rect2(wisp-Vector2(3,4),Vector2(6,8)),Color("fff67f"))
			c.draw_rect(Rect2(wisp-Vector2(4,4),Vector2(8,4)),Color("ff9a43"))
		if unit.get("enraged",false):
			_border(c,p,Color("ff7944"),.62,3,.2)
	for item in pieces:
		if not item.has("unit"): continue
		var unit:Dictionary=item.unit
		var current:bool=unit.id==active.id
		var col:Color=FOE if unit.is_enemy else SKY
		var width:=66 if unit.get("is_boss",false) else 42
		var p:=Vector2(item.p.x,maxf(73,item.p.y-item.h-6))
		# Two characters standing one diagonal apart share the same screen X.
		# Prefer the lowest free space over drawing a marker across a face.
		var above:=false
		var below:=false
		for other in pieces:
			if not other.has("unit") or absf(other.p.x-item.p.x)>24: continue
			var gap:float=item.p.y-other.p.y
			if gap>0 and gap<item.h+24: above=true
			if gap<0 and gap>-other.h-24: below=true
		if above and not below:
			p.y=item.p.y+9
		var meter:=Rect2(p.x-width/2,p.y,width,4)
		c.draw_rect(meter.grow(2),DARK)
		c.draw_rect(meter,Color("592d38"))
		meter.size.x=ceilf(width*float(unit.hp)/unit.max_hp)
		c.draw_rect(meter,col)
		if current:
			var y:=roundf(sin(t*6.0)*2)
			var tri:=p-Vector2(0,6+y)
			if above and not below:
				tri=p+Vector2(0,22+y)
			elif tri.y<80:
				tri=item.p+Vector2(0,19+y)
			c.draw_colored_polygon(PackedVector2Array([tri+Vector2(-10,-11),tri+Vector2(10,-11),tri+Vector2(0,1)]),DARK)
			c.draw_colored_polygon(PackedVector2Array([tri+Vector2(-7,-9),tri+Vector2(7,-9),tri+Vector2(0,-2)]),SUN)
		var condition:String=c._status(unit)
		if condition!="":
			var at:=p+Vector2(width/2+10,1)
			var tint:Color={"Veneno":Color("daf858"),"Imóvel":SUN,"Lento":Color("b796f5"),"Escudo":SKY}.get(condition,SUN)
			c.draw_rect(Rect2(at-Vector2(8,8),Vector2(16,16)),DARK)
			c._label(condition.left(1),at+Vector2(0,5),14,tint,1)

func _atmosphere(c,t:float)->void:
	for p in _lanterns:
		var size:float=100+sin(t*4+p.x)*8+sin(t*12+p.y)*6
		c.draw_texture_rect(_sprites.glow,Rect2(p-Vector2.ONE*size/2,Vector2.ONE*size),false)
		c.draw_rect(Rect2(p+Vector2(0,-2+roundf(sin(t*11+p.x))),Vector2(2,6)),Color("fff4bf"))
	for i in range(35):
		var p:=Vector2(float((i*169+43)%962)+sin(t+i)*8,600-fmod(i*67+t*(6+i%7),520))
		if absi(int(p.x)-486)+absf(p.y-341)*2<387: continue
		var alpha:=0.65+0.32*sin(t*1.8+i)
		c.draw_rect(Rect2(p.round(),Vector2(3,3)),Color(SUN,alpha))
		if i%4==0: c.draw_rect(Rect2(p.round()+Vector2(-2,1),Vector2(7,1)),Color(SUN,alpha*0.8))

func paint(c,t:float)->void:
	_time=t
	_events=_events.filter(func(e):return t<e.start+e.duration)
	var terrain:String="market" if c.encounter=="market" else "warehouse" if c.encounter=="boss" else c.story.get("terrain","dock")
	_terrain=maxi(0,TERRAINS.find(terrain))
	var signature:=terrain+str(hash(c.cells))
	if _seed!=signature or _stage==null:
		_bake(c,signature)
	var key:String=["market","port","port","tavern","warehouse","port"][_terrain]
	var back:Texture2D=c.background(key)
	c.draw_rect(Rect2(0,0,1280,720),Color("0b1a26"))
	if back:
		c.draw_texture_rect(back,Rect2(0,0,1280,720),false,Color(0.34,0.45,0.48,0.60))
	c.draw_texture(_stage,Vector2.ZERO)
	_atmosphere(c,t)
	_shade_cells(c,t)
	_pieces(c,t)
	_paint_events(c,t)
