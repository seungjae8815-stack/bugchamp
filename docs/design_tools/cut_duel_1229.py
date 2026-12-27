import sys; from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as nd
import hcut
sys.path.insert(0,'D:/S/coding/BugChamp/packages/app/tool')
from strip_watermark import find_mark,inpaint
D=Path('C:/Users/김승재/Downloads')
def cut(a,minpart=0.02,pk=120):
    h,w,_=a.shape; bg=hcut.bgmap(a,None); k=(a*bg).sum(2)/(bg*bg).sum(2); res=np.abs(a-k[...,None]*bg).max(2)
    base=(np.abs(k-1)<0.10)&(res<11); lab,n=nd.label(base); e=set(np.unique(np.r_[lab[0],lab[-1],lab[:,0],lab[:,-1]]))-{0}; out=np.isin(lab,list(e)); sz=nd.sum(base,lab,range(1,n+1))
    for i in range(1,n+1):
        if i in e or sz[i-1]<pk: continue
        m=lab==i
        if np.median(np.abs(k[m]-1))<0.03 and np.percentile(res[m],80)<5.9: out|=m
    keep=~out; l,m=nd.label(keep,np.ones((3,3))); s=nd.sum(keep,l,range(1,m+1)); keep=np.isin(l,[i+1 for i,v in enumerate(s) if v>s.max()*minpart])
    core=nd.binary_erosion(keep,iterations=2); d,idx=nd.distance_transform_edt(~core,return_indices=True); L=a.mean(2); c=a.copy()
    rim=keep&~core; f=rim&(d<4)&((L>L[idx[0],idx[1]]+12)|(k>0.7)); c[f]=a[idx[0][f],idx[1][f]]
    j=nd.distance_transform_edt(~keep,return_distances=False,return_indices=True); c=c[j[0],j[1]]
    al=np.clip((nd.gaussian_filter(keep.astype(float),1.2)-0.25)/0.5,0,1)*255
    return Image.fromarray(np.dstack([c,al]).clip(0,255).astype('uint8'))
def sq(im,side,pad=0):
    im=im.crop(im.getchannel('A').point(lambda v:255 if v>24 else 0).getbbox()); s=int(max(im.size)*(1+pad)); o=Image.new('RGBA',(s,s)); o.paste(im,((s-im.width)//2,(s-im.height)//2)); return o.resize((side,side),Image.LANCZOS)
if __name__=='__main__':
    o=Image.new('RGB',(2000,800),(60,40,60))
    for k,f in enumerate(sorted((D/'새곤충2').glob('duel_*.webp'))):
        r=cut(np.array(Image.open(f).convert('RGB')).astype(float)); a=np.array(r); a[930:,860:]=0  if False else a[930:,860:]
        im=sq(r,512); im.save(f'duel/{f.name}','WEBP',quality=88,method=6); t=im.resize((398,398)); o.paste(t,(k%5*400,k//5*400),t)
    o.save('D:/dev/tmp/cap/d1.png')
    s=np.array(Image.open(D/'월드보스/sheet_world_boss.webp').convert('RGB')).astype(float); print(s.shape); H,W,_=s.shape
    b=Image.open(D/'월드보스/wb_bg.webp').convert('RGBA'); m,n=find_mark(b); print('배경',b.size,'표시',n); b=(inpaint(b,m) if m is not None else b).convert('RGB'); b=b.resize((720,round(b.height*720/b.width)),Image.LANCZOS); b.save('duel/wb_bg.webp','WEBP',quality=80,method=6)
    r=cut(s,0.002); o=Image.new('RGB',(1600,1000),(30,20,16))
    for q,nm in enumerate(('world_boss','wb_attack','wb_box','wb_box_open')):
        c=r.crop((q%2*W//2,q//2*H//2,(q%2+1)*W//2,(q//2+1)*H//2)); a=np.array(c); l,n=nd.label(a[...,3]>40,np.ones((3,3))); z=nd.sum(a[...,3]>40,l,range(1,n+1)); keep=np.isin(l,[i+1 for i,v in enumerate(z) if v>z.max()*0.01]); a[~nd.binary_dilation(keep,iterations=2)]=0
        im=sq(Image.fromarray(a),256,0.04); im.save(f'duel/{nm}.webp','WEBP',quality=90,method=6); o.paste(im.resize((380,380)),(q%2*400,q//2*400),im.resize((380,380))); t=im.resize((44,44),Image.LANCZOS); o.paste(t,(q*60,900),t)
    b.thumbnail((700,1000)); o.paste(b,(900,0)); o.save('D:/dev/tmp/cap/d2.png')
