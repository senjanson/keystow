"""去掉 App Store 图标自带的玻璃亮边（iOS 26 起商店图四周有一圈 24～40px 的白色高光）。

亮边沿圆角方形走，放进我们自己的圆角里就成了白边。只有四角测到亮边的图才处理：
把那一圈换成内侧同方向的底色，标志不动。平常由 add_brand_icons.py 调用。
"""
import numpy as np
from PIL import Image
N=1024
yy,xx=np.mgrid[0:N,0:N].astype(np.float32)
def sdf(inset,r):
    c=(N-1)/2; h=c-inset-r; dx=np.abs(xx-c)-h; dy=np.abs(yy-c)-h
    ox,oy=np.maximum(dx,0),np.maximum(dy,0); return np.hypot(ox,oy)+np.minimum(np.maximum(dx,dy),0)-r
def project(inset,r):
    """内缩圆角方形外的每个点 → 形状上最近的点（再往里 3px）"""
    c=(N-1)/2; h=c-inset-r; qx=np.clip(xx-c,-h,h); qy=np.clip(yy-c,-h,h); vx=xx-c-qx; vy=yy-c-qy; l=np.hypot(vx,vy)+1e-6; rr=np.minimum(l,r-3)
    return c+qx+vx/l*rr, c+qy+vy/l*rr
def bilinear(a,x,y):
    x0=np.clip(x.astype(int),0,N-2); y0=np.clip(y.astype(int),0,N-2); fx=(x-x0)[...,None]; fy=(y-y0)[...,None]
    return a[y0,x0]*(1-fx)*(1-fy)+a[y0,x0+1]*fx*(1-fy)+a[y0+1,x0]*(1-fx)*fy+a[y0+1,x0+1]*fx*fy
S=sdf(30,215); PX,PY=project(30,215)
def score(a):
    """亮带强度：四角对角线上最亮点比内侧亮多少；角外和内侧颜色要一致才算玻璃高光"""
    best=[]
    for cx,cy in((0,0),(1,0),(0,1),(1,1)):
        d=np.arange(2,130); x=d if cx==0 else N-1-d; y=d if cy==0 else N-1-d; l=a[y,x].astype(float); inner=l[100:120].mean(0); outer=l[0:12].mean(0)
        band=np.abs(l[25:90]-inner).sum(1).max(); best.append((band,np.abs(outer-inner).sum()))
    return best
def is_glass(a):
    s=score(a); return sum(b>7 and b>o*1.15 for b,o in s)>=2
def deglass(im):
    a=np.asarray(im.convert('RGB').resize((N,N),Image.LANCZOS)).astype(np.float32)
    if not is_glass(a): return im.convert('RGB'),False
    m=np.clip(S/4+.5,0,1)[...,None]; ext=bilinear(a,PX,PY); return Image.fromarray(np.clip(a*(1-m)+ext*m,0,255).astype(np.uint8)),True
