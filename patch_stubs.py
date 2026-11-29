# Restores the ABI step the real import stub performs: save the caller's r2 to 0x28(r1).
# Needed because ps3_hle_call's fast path returns before _TocGuard. Applies to generated code only.
import glob,re
pat=re.compile(r'^(\s*)(ps3_hle_call\(0x[0-9A-F]{8}u, ctx\); return;  /\* import stub \*/)$',re.M)
tot=0
for f in sorted(glob.glob('recompiled/ppu_recomp_*.cpp')):
    s=open(f,newline='').read()
    if 'import stub */' not in s: continue
    n,c=pat.subn(lambda m:f'{m[1]}vm_write64(ctx->gpr[1] + 0x28, ctx->gpr[2]); {m[2]}',s)
    if c: open(f,'w',newline='').write(n); tot+=c; print(f,c)
print('patched',tot)

# LBP2_DEP_ADD (project/lbp2_local.cpp #17): calls to the dependency-count writer 0x5E7D68 go to
# lbp2_dep_set. Its callers are in the same translation unit, so -Wl,--wrap cannot reach them.
hooks={'func_005E7D68':'lbp2_dep_set'}
tot=0
for f in sorted(glob.glob('recompiled/ppu_recomp_*.cpp')):
    s=open(f,newline='').read(); n=s; c=0
    for fn,hk in hooks.items():
        n,k=re.subn(r'(ctx->lr = 0x[0-9A-F]{8}; )'+fn+r'\(ctx\);',r'\g<1>'+hk+'(ctx);',n); c+=k
        if k and f'void {hk}(ppu_context* ctx);' not in n:
            n=n.replace('#include "ppu_recomp.h"\n',f'#include "ppu_recomp.h"\nvoid {hk}(ppu_context* ctx);  /* patch_stubs.py */\n',1)
    if c: open(f,'w',newline='').write(n); tot+=c; print(f,c)
print('hooked',tot)
