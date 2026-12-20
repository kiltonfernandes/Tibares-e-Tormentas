import ctypes as C,sys
L=C.CDLL("libLLVM-19.so")
P=C.c_void_p; S=C.c_char_p; I=C.c_int
def f(name,args,ret=P):
 fn=getattr(L,name);fn.argtypes=args;fn.restype=ret;return fn
for n in ['TargetInfo','Target','TargetMC','AsmParser','AsmPrinter']: f('LLVMInitializeM68k'+n,[],None)()
buf=P();err=S();mod=P();tar=P()
def ok(ret):
 if ret:raise RuntimeError(err.value)
ok(f("LLVMCreateMemoryBufferWithContentsOfFile",[S,C.POINTER(P),C.POINTER(S)],I)(sys.argv[1].encode(),C.byref(buf),C.byref(err)))
ctx=f("LLVMContextCreate",[])()
ok(f("LLVMParseIRInContext",[P,P,C.POINTER(P),C.POINTER(S)],I)(ctx,buf,C.byref(mod),C.byref(err)))
tr=b"m68k-unknown-unknown-elf"
ok(f("LLVMGetTargetFromTriple",[S,C.POINTER(P),C.POINTER(S)],I)(tr,C.byref(tar),C.byref(err)))
tm=f("LLVMCreateTargetMachine",[P,S,S,S,I,I,I])(tar,tr,b"M68000",b"",0,1,1)
if not tm:raise RuntimeError("No target machine")
ok(f("LLVMTargetMachineEmitToFile",[P,P,S,I,C.POINTER(S)],I)(tm,mod,sys.argv[2].encode(),1,C.byref(err)))
