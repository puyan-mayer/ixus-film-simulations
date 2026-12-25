# SPDX-License-Identifier: GPL-3.0-or-later. Uses filmlab, see make-profiles.sh
"""Slide, cinema and black-and-white looks for the IXUS 85 (additions to filmlab)."""
import sys
from pathlib import Path
import numpy as np
R=Path('/w/film-src/filmlab'); sys.path[:0]=[str(R/'src'),str(R/'tools')]
from scipy.optimize import least_squares
import colour
from filmlab.cameras import load_camera
from filmlab.model import FilmModel,FilmParams,MIDGRAY
from filmlab.render import Renderer,add_grain,linear_to_srgb,srgb_to_linear
from filmlab.rawprofile import CanonPipeline,RawFilm,RawProfile,process_quads
OUT=R/'out/film_profiles/ixus85_sd770'

class Slide(FilmModel):
    """Reversal film: seen directly in transmission, no print. Measured curves, dyes and sensitivities."""
    def __init__(self,film,sep):
        super().__init__(film,'kodak_portra_endura'); f=self.film; self.sep=sep
        w=10.0**-f.base_density; self.norm=1/((w*self.d50)@self.cmfs)[1]
        wp=(w*self.d50)@self.cmfs*self.norm; d50=np.array(colour.xy_to_XYZ(colour.CCS_ILLUMINANTS["CIE 1931 2 Degree Standard Observer"]["D50"]))
        self.wfix=d50/wp                                         # clear film = white, like a scanner
        dp=least_squares(lambda d:self.xyz(d[None])[0]-MIDGRAY*d50,np.full(3,.7),bounds=(0,3)).x
        self.off=np.array([np.interp(-dp[j],-f.density_curves[:,j],f.log_exposure) for j in range(3)])
    def xyz(self,d):
        f=self.film; return ((10.0**-(d@f.channel_density.T+f.base_density))*self.d50)@self.cmfs*self.norm*self.wfix
    def render(self,s,p,rng):
        le=np.log10(np.maximum(self.expose(srgb_to_linear(s.astype(np.float32)),p),1e-6))
        le=le+self.sep*(le-le.mean(-1,keepdims=True))            # inter-layer effect
        le=np.stack([le[...,j]+self.off[j] for j in range(3)],-1)
        d=np.stack([self.film.curve(le[...,j],j) for j in range(3)],-1)
        d=add_grain(d,np.zeros(3),p,rng); sh=d.shape; o=np.empty(sh)
        for i in range(sh[0]): o[i]=self.xyz(d[i])@self.xyz_to_srgb.T
        return linear_to_srgb(np.clip(o,0,1)*.996+.004)

class BW:
    """Panchromatic negative on normal paper. A generic curve, not measured from one product."""
    W=np.array([.30,.45,.25]); DM=2.1; G=1.7
    def render(self,s,p,rng):
        lin=srgb_to_linear(s.astype(np.float32)); rel=np.maximum(lin@self.W,1e-6)/MIDGRAY
        x=np.log10(np.where(rel<1,rel**p.input_decontrast,rel)); d0=-np.log10(MIDGRAY)
        D=self.DM/(1+np.exp(4*self.G/self.DM*x-np.log(d0/(self.DM-d0))))
        D=add_grain(np.repeat(D[...,None],3,-1),np.zeros(3),p,rng)
        return linear_to_srgb(10.0**-D)

class Wrap:
    def __init__(self,m): self.m=m
    def render(self,s,p):
        return self.m.render(s,p,np.random.default_rng(p.seed))
class Balance:
    """Pulls the grey axis towards neutral (keep = share of the film's own cast), like a scanner; optional white level."""
    def __init__(self,r,keep,white=None):
        self.r=r; t=np.linspace(0,1,257); g=np.repeat(t[None,:,None],3,-1).astype(np.float32)
        o=srgb_to_linear(self.raw(g,FilmParams(grain=0,seed=0))[0].astype(float)); y=o@[.2126,.7152,.0722]
        o=np.maximum.accumulate(o,0)+np.arange(257)[:,None]*1e-7; y2=y.copy()
        if white:
            u=np.clip((t-.5)/.5,0,1); y2=y*(1+(white/y[-1]-1)*u*u*(3-2*u))
        self.x=o; self.y=np.maximum(o,1e-5)**keep*np.maximum(y2,1e-5)[:,None]**(1-keep)*((y2/y)[:,None]**keep)
    def raw(self,s,p): return self.r.render(s,p)
    def render(self,s,p):
        o=srgb_to_linear(self.raw(s,p).astype(float)); return linear_to_srgb(np.stack([np.interp(o[...,c],self.x[:,c],self.y[:,c]) for c in range(3)],-1))
def rawfilm(kind,pipe):
    f=object.__new__(RawFilm); f.stock='x'; f.pipe=pipe; f.renderer=kind; return f
NEW={'KKODA64':('Kodachrome 64',lambda:Balance(Wrap(Slide('kodak_kodachrome_64',.10)),.15)),
     'FVELV100':('Fuji Velvia 100',lambda:Wrap(Slide('fujifilm_velvia_100',.15))),
     'KVIS250D':('Kodak Vision3 250D Kino',lambda:Balance(Renderer('kodak_vision3_250d','kodak_2383'),.4,.86)),
     'BWFILM':('S/W-Film 400',lambda:Wrap(BW()))}
if __name__=='__main__':
    cam=load_camera(Path('/w/chdk'),'ixus85_sd770'); pipe=CanonPipeline(cam)
    for k,(label,mk) in NEW.items():
        p=RawProfile.build(rawfilm(mk(),pipe),label,17)
        if k=='BWFILM': p.grain=np.clip(p.grain.astype(int)*2,0,45000).astype(np.uint16)
        p.save(OUT/f'{k}.FLM')
        g=pipe.jpeg_to_raw(np.array([[.1]*3,[.25]*3,[.46]*3,[.7]*3,[.9]*3,[.7,.2,.2],[.2,.6,.2],[.2,.3,.7],[.8,.6,.5]]))
        q=np.clip(g*cam.vmax+cam.black,0,4095).astype(np.uint16)
        o=process_quads(p,np.stack([q[:,0],q[:,1],q[:,1],q[:,2]],-1)[None],grain=0)[0].astype(float)-cam.black
        print(k,(OUT/f'{k}.FLM').stat().st_size); print((pipe.raw_to_jpeg(np.maximum(np.stack([o[:,0],o[:,1],o[:,3]],-1),0)/cam.vmax)*255).round().astype(int).tolist())
