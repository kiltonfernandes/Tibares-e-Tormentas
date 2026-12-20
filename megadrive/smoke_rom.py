"""68000 execution smoke test with a minimal VDP/controller test harness.
This is not a cycle-accurate Mega Drive emulator.
Requires unicorn (Python).
"""
from pathlib import Path
import struct,sys
from unicorn import Uc,UC_ARCH_M68K,UC_MODE_BIG_ENDIAN,UC_HOOK_MEM_READ,UC_HOOK_MEM_WRITE,UC_HOOK_CODE
from unicorn.m68k_const import UC_CPU_M68K_M68000,UC_M68K_REG_PC,UC_M68K_REG_A7,UC_M68K_REG_SR
rom=Path(sys.argv[1]).read_bytes()
assert rom[0x100:0x110]==b"SEGA MEGA DRIVE "
assert struct.unpack_from(">H",rom,0x18e)[0]==sum(struct.unpack_from(">H",rom,i)[0] for i in range(0x200,len(rom),2))&65535
u=Uc(UC_ARCH_M68K,UC_MODE_BIG_ENDIAN)
u.ctl_set_cpu_model(UC_CPU_M68K_M68000)
for address,size in [(0,0x10000),(0xFF0000,0x10000),(0xC00000,0x1000),(0xA10000,0x5000)]:u.mem_map(address,size)
u.mem_write(0,rom)
u.reg_write(UC_M68K_REG_SR,0x2700)
u.reg_write(UC_M68K_REG_A7,struct.unpack_from(">I",rom)[0])
u.reg_write(UC_M68K_REG_PC,struct.unpack_from(">I",rom,4)[0])
vram=bytearray(65536);address=0;kind=0;th=0x40;pad=0;vstat=0;frames=0;regs={};half=None
def cmd(value):
 global address,kind
 address=((value>>16)&0x3fff)|((value&3)<<14)
 kind=(value>>30)&3
def write(uc,access,addr,size,val,data):
 global address,kind,th,half
 if addr==0xA10003:th=val
 if addr==0xC00004:
  if size==4:cmd(val);half=None
  elif val&0xc000==0x8000:regs[(val>>8)&31]=val&255;half=None
  elif half is None:half=val
  else:cmd((half<<16)|val);half=None
 if addr==0xC00000:
  if kind==1:
   vram[address:address+size]=val.to_bytes(size,'big')
  address=(address+size)&0xffff
def read(uc,access,addr,size,val,data):
 global vstat,frames
 if addr==0xC00004:
  vstat^=8
  uc.mem_write(addr,vstat.to_bytes(2,'big'))
 if addr==0xA10003:
  frames+=1
  bits=(pad&63) if th&0x40 else ((pad>>2)&48)
  uc.mem_write(addr,bytes([(~bits)&255]))
u.hook_add(UC_HOOK_MEM_WRITE,write)
u.hook_add(UC_HOOK_MEM_READ,read)
def run(btn,cycles=500000):
 global pad
 pad=btn
 try:u.emu_start(u.reg_read(UC_M68K_REG_PC),0,count=cycles)
 except Exception:
  print("Fault PC:",hex(u.reg_read(UC_M68K_REG_PC)));raise
def screen():
 return "\n".join(''.join(chr(vram[0xc000+y*128+x*2+1]&127) if 32<=(vram[0xc000+y*128+x*2+1]&127)<96 else " " for x in range(40)) for y in range(28))
def click(btn):
 run(0,9000);run(btn,150000);run(0,9000)
run(0,650000)
print(screen())
assert "TIBARES & TORMENTAS" in screen()
click(128)
print(screen())
assert "MESTRE:" in screen()
quest_before=struct.unpack(">H",u.mem_read(0xff0000+304,2))[0]
click(64)
print(screen())
assert "ROD" in screen() and "A MOVER" in screen()
def word(off):return struct.unpack(">H",u.mem_read(0xff0000+off,2))[0]
def unit(i):return struct.unpack(">11H",u.mem_read(0xff0000+22*i,22))
def active():return word(270+word(292)*2)
def cursor(x,y):
    while word(288)<x:click(8)
    while word(288)>x:click(4)
    while word(290)<y:click(2)
    while word(290)>y:click(1)
def distance(a,b):return abs(a[0]-b[0])+abs(a[1]-b[1])
moves=0;attacks=0;casts=0
for i in range(150):
    if word(296)!=2:break
    idx=active();hero=unit(idx)
    foes=[unit(j) for j in range(4,word(302)) if unit(j)[2]>0]
    if not foes:break
    target=min(foes,key=lambda t:distance(hero,t))
    if not word(298) and distance(hero,target)>hero[7]:
        reachable=[(x,y) for x in range(6) for y in range(6) if 0<word(324+2*(y*6+x))<=hero[8]]
        if reachable:
            dest=min(reachable,key=lambda p:distance(p,target))
            cursor(*dest)
            click(64)
            if unit(idx)[:2]==dest:moves+=1
    if word(296)!=2:break
    if active()!=idx:continue
    hero=unit(idx)
    if not word(300):
        reach=4 if hero[9] in [2,3] and hero[4]>=2 else hero[7]
        available=[t for t in foes if distance(hero,t)<=reach]
        if available:
            target=min(available,key=lambda t:distance(hero,t))
            cursor(target[0],target[1])
            before=hero[4]
            use_skill=hero[4]>=2
            click(32 if use_skill else 16)
            if use_skill and unit(idx)[4]<before:casts+=1
            attacks+=1
    if word(296)==2 and active()==idx:click(128)
assert moves>0 and attacks>0 and casts>0,(moves,attacks,casts)
assert word(304)==quest_before,"Quest identity changed"
if word(296)==3:assert all(unit(i)[2]==0 for i in range(4,word(302))),"Victory with enemies alive"
if word(296)==4:assert not any(unit(i)[2]>0 for i in range(4)) or word(294)>25,"Retreat without defeat"
print("Player controls tested:",moves,"moves,",attacks,"attacks,",casts,"PM-consuming skills")
print(screen())
assert "RECUADA" in screen() or "VITORIA!" in screen()
click(128)
assert "MESTRE:" in screen()
print("PASS: reset, title screen, controller, narrative choice, tactical screen, turn resolution, new session.")
