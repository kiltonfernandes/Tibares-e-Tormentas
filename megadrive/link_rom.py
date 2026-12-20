"""Link this single big-endian ELF32/m68k object and write a cartridge image.
Only the explicitly supported relocations are accepted; unsupported input fails.
"""
from pathlib import Path
import struct as st,sys,json
O=Path(sys.argv[1]).read_bytes()
def u(fmt,offset):return st.unpack_from(">"+fmt,O,offset)
assert O[:6]==b"\x7fELF\x01\x02" and u("H",18)[0]==4
shoff=u("I",32)[0]; es,n,si=u("HHH",46)
secs=[u("10I",shoff+i*es) for i in range(n)]
def secdata(i):return O[secs[i][4]:secs[i][4]+secs[i][5]]
def cstr(data,i):return data[i:data.index(b'\0',i)].decode()
names=[cstr(secdata(si),s[0]) for s in secs]
rom=bytearray(0x200)
bases={}
for i,s in enumerate(secs):
    if not s[2]&2 or not s[5]:continue
    if s[2]&1:raise ValueError("Unexpected writable ELF section: "+names[i])
    while len(rom)%max(2,s[8]):rom.append(0)
    bases[i]=len(rom);rom+=secdata(i)
symi=next(i for i,s in enumerate(secs) if s[1]==2)
symsec=secs[symi];strtab=secdata(symsec[6])
syms=[]
for off in range(symsec[4],symsec[4]+symsec[5],16):
    name,value,size,info,other,idx=u("IIIBBH",off)
    sym=cstr(strtab,name) if name else ""
    syms.append((sym,value,idx))
def resolve(i):
    name,value,idx=syms[i]
    if idx==0xfff1:return value
    if idx not in bases:raise ValueError("Unresolved symbol "+name+" section "+str(idx))
    return bases[idx]+value
for i,s in enumerate(secs):
    if s[1]!=4:continue
    assert s[6]==symi
    for off in range(s[4],s[4]+s[5],12):
        rel,info,addend=u("IIi",off);kind=info&255;symbol=info>>8
        addr=bases[s[7]]+rel
        sizes={1:4,2:2,3:1,4:4,5:2,6:1}
        if kind not in sizes:raise ValueError("Unsupported relocation "+str(kind))
        size=sizes[kind];value=resolve(symbol)+addend-(addr if kind>=4 else 0)
        if kind>=4 and not -(1<<(size*8-1))<=value<(1<<(size*8-1)):raise ValueError("PC-relative relocation overflow")
        rom[addr:addr+size]=(value&((1<<(size*8))-1)).to_bytes(size,'big')
symaddresses={name:resolve(i) for i,(name,_,idx) in enumerate(syms) if name and idx in bases}
# Reset trampoline: mask interrupts, then jump to the C entry point.
while len(rom)%2:rom.append(0)
reset=len(rom);rom+=bytes.fromhex("46fc27004ef9")+st.pack(">I",symaddresses["start"])
halt=len(rom);rom+=bytes.fromhex("60fe")
rom[:4]=st.pack(">I",0x00FFFFFC)
rom[4:8]=st.pack(">I",reset)
for i in range(2,64):rom[i*4:i*4+4]=st.pack(">I",halt)
def field(offset,width,value):
    b=value.encode('ascii');rom[offset:offset+width]=b[:width].ljust(width,b' ')
field(0x100,16,"SEGA MEGA DRIVE")
field(0x110,16,"(C)KILTON 2026")
field(0x120,48,"TIBARES & TORMENTAS")
field(0x150,48,"TIBARES & TORMENTAS")
field(0x180,14,"GM TBT00001-00")
field(0x190,16,"J")
while len(rom)<65536:rom.append(0)
while len(rom)%2:rom.append(0)
st.pack_into(">IIII",rom,0x1A0,0,len(rom)-1,0xFF0000,0xFFFFFF)
field(0x1F0,16,"JUE")
st.pack_into(">H",rom,0x18e,sum(st.unpack_from(">H",rom,i)[0] for i in range(0x200,len(rom),2)) & 65535)
Path(sys.argv[2]).write_bytes(rom)
Path(sys.argv[2]+".symbols.json").write_text(json.dumps(symaddresses,indent=2))
print("ROM:",len(rom),"bytes, reset:",hex(reset),"checksum:",rom[0x18e:0x190].hex())
