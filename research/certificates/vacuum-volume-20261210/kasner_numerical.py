import numpy as np
from numpy.polynomial.legendre import leggauss
from fractions import Fraction as F
import time

def nodes(n):
    x,w=leggauss(n);return (x+1)/2,w/2

def run(ell,n):
    z,w=nodes(n)
    # radial support in direction (mu,sqrt(1-mu^2)). Coordinates x longitudinal.
    def radius(a,b,mu):
        a,b,mu=np.broadcast_arrays(a,b,mu); length=b-a
        t=(a[...,None]+length[...,None]*z)
        A=t**(2/3); B=t**(-4/3)
        # ratio of normal components k = n_perp/n_parallel.
        # instead solve normal angle, bounded [0,pi/2]
        s=np.sqrt(1-mu*mu)
        lo=np.zeros_like(mu);hi=lo+np.pi/2
        for _ in range(50):
            th=(lo+hi)/2;cn=np.cos(th)[...,None];sn=np.sin(th)[...,None]
            den=np.sqrt(A*cn*cn+B*sn*sn)
            X=np.sum(w*A*cn/den,axis=-1);Y=np.sum(w*B*sn/den,axis=-1)
            low=Y*mu<X*s
            lo=np.where(low,th,lo);hi=np.where(low,hi,th)
        return length*(mu*X+s*Y)
    mu=z
    p,q=1-ell,1+ell
    lo=np.zeros_like(mu)+p;hi=np.zeros_like(mu)+q
    for _ in range(48):
        mid=(lo+hi)/2
        low=radius(p,mid,mu)<radius(mid,q,mu)
        lo=np.where(low,mid,lo);hi=np.where(low,hi,mid)
    mid=(lo+hi)/2
    ts=p+(mid-p)[:,None]*z;tr=mid[:,None]+(q-mid)[:,None]*z
    left=np.sum(w*ts*radius(p,ts,mu[:,None])**3,axis=-1)*(mid-p)
    right=np.sum(w*tr*radius(tr,q,mu[:,None])**3,axis=-1)*(q-mid)
    ratio=2*np.dot(w,left+right)/ell**4
    return ratio,(ratio-1)/ell**4

if __name__=='__main__':
    print('E2',F(8,27),'candidate',F(17,630)*F(8,27),float(F(17,630)*F(8,27)),'published',F(127,4725)*F(8,27),float(F(127,4725)*F(8,27)))
    for n in (16,32):
        for l in (.2,.15,.1,.075,.05,.035,.025):
            r,c=run(l,n);print(n,l,format(r,'.16g'),format(c,'.12g'),flush=True)
    print('Richardson extrapolation (assumes expansion in even powers of ell)')
    for n in (16,32,48):
        c=[run(l,n)[1] for l in (.1,.05,.025)]
        r=[(4*c[i+1]-c[i])/3 for i in (0,1)]
        estimate=(16*r[1]-r[0])/15
        print(n,format(estimate,'.15g'), 'candidate error',abs(estimate-68/8505), 'published error',abs(estimate-1016/127575))
