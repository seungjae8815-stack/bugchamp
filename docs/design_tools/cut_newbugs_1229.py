"""새 곤충 10종 1차 시트 누끼(2026-12-27) — 바닥 그림자까지 색 비율로 지운다. 임시 폴더 D:/dev/tmp/nb 에서 돌렸다(in/ 에 png, out/ 에 결과)."""
import sys,importlib.util
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from PIL import Image
from scipy import ndimage as nd
T='D:/S/coding/BugChamp/packages/app/tool/place_bug_frames.py'
S=Path('C:/Users/김승재/Downloads')
def bgmap(a,mark):
    # 위쪽·양옆 배경에서 2차식으로 배경 밝기를 맞춘다(그라데이션)
    h,w,_=a.shape; y,x=np.mgrid[:h,:w]; y=y/h;x=x/w
    m0=np.median(a[:8].reshape(-1,3),0); ok=(np.abs(a-m0).max(2)<22)&(y<0.98)
    F=np.stack([np.ones_like(x),x,y,x*x,y*y,x*y],-1)
    out=np.zeros(a.shape)
    s=ok.copy(); s[:, :]&=((np.arange(h)[:,None]+np.arange(w))%5==0)
    for c in range(3):
        k,*_=np.linalg.lstsq(F[s],a[...,c][s],rcond=None); out[...,c]=F@k
    return out
def alpha_star():
    c=np.array(Image.open(S/'새곤충/rhino_caucasus.webp').convert('RGB')).astype(float); b=bgmap(c,None)
    al=((c-b)/(255-b)).mean(2); r=np.zeros_like(al); r[480:530,1580:1640]=0
    return al
def cut(p,kmin=0.60):
    a=np.array(Image.open(p).convert('RGB')).astype(float); h,w,_=a.shape
    bg=bgmap(a,None)
    k=(a*bg).sum(2)/(bg*bg).sum(2); res=np.abs(a-k[...,None]*bg).max(2)
    g=nd.gaussian_filter(a.mean(2),1.0); gr=np.hypot(nd.sobel(g,0),nd.sobel(g,1))/8
    low=(np.mgrid[:h,:w][0]>h*0.60)
    base=(k>0.90)&(res<11)                       # 배경 그 자체
    star=np.zeros((h,w),bool); star[int(h*.70):int(h*.88),int(w*.90):int(w*.965)]=True
    base|=star&(k>0.90)&(res<30)
    shadow=low&(k>kmin)&((res<13)&(gr<5.0)|(k>0.68)&(res<20))        # 바닥 그림자 = 배경이 고르게 어두워진 것
    if 'stages' in str(p): shadow|=low&(k>0.42)&(res<17)
    cand=base|shadow
    lab,n=nd.label(cand)
    e=set(np.unique(np.r_[lab[0],lab[-1],lab[:,0],lab[:,-1]]))-{0}
    out=np.isin(lab,list(e))
    sz=nd.sum(cand,lab,range(1,n+1)); bz=nd.sum(base,lab,range(1,n+1))
    for i in range(1,n+1):
        if i in e: continue
        if 'goliath' in str(p) and nd.center_of_mass(lab==i)[0]<h*0.62: continue  # 흰 가슴
        if 'stages' in str(p) and nd.center_of_mass(lab==i)[1]<w*.33 or 'stages' in str(p) and nd.center_of_mass(lab==i)[1]>w*.70: continue  # 알·번데기 광택
        if bz[i-1]<0.5*sz[i-1] and nd.center_of_mass(lab==i)[0]<h*0.72: continue  # 등판 광택
        mm=lab==i; cy,cx=nd.center_of_mass(mm); u=(float(np.median(np.abs(k[mm]-1))),float(np.percentile(res[mm],80)),float(np.percentile(gr[mm],50)))
        if cy<h*0.52 and (u[0]>0.03 or u[1]>5.9): continue  # 등판 광택(진짜 틈은 배경과 거의 같은 색)
        if bz[i-1]>90 or (sz[i-1]>250): out|=lab==i   # 다리·뿔 사이에 갇힌 배경
    keep=~out
    # 발밑에 남은 얇은 그림자 띠: 아래쪽에서 배경빛이 도는 가로로 납작한 조각
    pale=keep&low&(k>0.60)&(res<24); l4,q=nd.label(pale,np.ones((3,3)))
    for i,sl in enumerate(nd.find_objects(l4)):
        hh,ww=sl[0].stop-sl[0].start,sl[1].stop-sl[1].start
        if ww>=5 and ww>1.6*hh and sl[0].start>h*0.72: keep&=~(l4==i+1)
    keep=nd.binary_opening(keep,iterations=1)|(keep&(k<0.62))|(keep&(res>25))
    l2,m=nd.label(keep,np.ones((3,3))); s2=nd.sum(keep,l2,range(1,m+1)); keep=np.isin(l2,[i+1 for i,s in enumerate(s2) if s>3000])
    # 외곽선 계단 없애기: 넉넉히 흐린 뒤 경계만 가파르게
    al=np.clip((nd.gaussian_filter(keep.astype(float),1.3)-0.25)/0.5,0,1)*255
    # 가장자리의 배경색 섞임 줄이기: 경계 2px 색을 안쪽 색으로
    core=nd.binary_erosion(keep,iterations=2); idx=nd.distance_transform_edt(~core,return_distances=False,return_indices=True)
    c=a.copy(); d=nd.distance_transform_edt(~core); L=a.mean(2); Lc=L[idx[0],idx[1]]
    rim=keep&~nd.binary_erosion(keep,iterations=2)
    f=(rim&(d<4)&((L>Lc+12)|(k>0.70))); c[f]=a[idx[0][f],idx[1][f]]
    c[~keep]=c[tuple(i[~keep] for i in nd.distance_transform_edt(~keep,return_distances=False,return_indices=True))]
    return Image.fromarray(np.dstack([c,al]).clip(0,255).astype('uint8'))
def spread(im):
    # 더듬이가 옆 칸까지 뻗은 시트 — 세로로 자르지 않고 덩어리(곤충 한 마리)별로 떼어 넓게 다시 놓는다
    a=np.array(im); lab,n=nd.label(a[...,3]>40,np.ones((3,3))); sz=nd.sum(a[...,3]>40,lab,range(1,n+1))
    top=[i+1 for i in np.argsort(sz)[-3:]]; assert min(sz[i-1] for i in top)>0.3*max(sz),(sz.max(),sorted(sz)[-4:])
    top.sort(key=lambda i:nd.center_of_mass(lab==i)[1]); W=1100; o=np.zeros((a.shape[0],W*3,4),'uint8')
    # 떨어진 더듬이 조각은 가장 가까운 곤충에 붙인다
    d=np.stack([nd.distance_transform_edt(lab!=i) for i in top]); own=d.argmin(0)
    for k,i in enumerate(top):
        m=(own==k)&(a[...,3]>0)&((lab==i)|(d[k]<14)); xs=np.where(m.any(0))[0]; x0,x1=xs[0],xs[-1]+1; b=a[:,x0:x1].copy(); b[~m[:,x0:x1]]=0
        s=k*W+(W-(x1-x0))//2; o[:,s:s+x1-x0]=b
    return Image.fromarray(o)
def job(n):
    s=importlib.util.spec_from_file_location('pb',T); m=importlib.util.module_from_spec(s); s.loader.exec_module(m); m.DEST='D:/dev/tmp/nb/out'
    r=spread(cut(S/f'새곤충/{n}.webp'))
    m.split_columns=lambda *a,**k:[0,1100,2200,3300]
    # 크기 맞춤·저장은 원래 도구 그대로 쓰고 누끼만 바꿔 끼운다.
    m.erase_ground_line=lambda x,t:x; m.erase_corner_mark=lambda x:x
    m.flood_cut=lambda *_:r; m.fill_speckles=lambda c,*_:c; m.punch_holes=lambda c,*a,**k:c; m.scrub_bg_pockets=lambda c,*_:c; m.harden_alpha=lambda c,*_:c
    return m.process(f'D:/dev/tmp/nb/in/{n}.png',n.replace('_female',''),False,cutter='flood',name=n)
if __name__=='__main__':
    ns=sys.argv[1:] or [f.stem for f in sorted(Path('in').glob('*.png'))]
    with ProcessPoolExecutor(5) as ex:
        for r in ex.map(job,ns): print(r)
