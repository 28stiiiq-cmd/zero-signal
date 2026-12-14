"""Looping stereo weather and distant motors, no external samples."""
import numpy as np
from pathlib import Path
import wave
rate=22050
t=np.arange(rate*12)/rate
rng=np.random.default_rng(744)
def channel(side):
    n=rng.normal(size=len(t))
    x=.027*n+.087*np.convolve(n,np.ones(10)*.1,'same')
    for k in range(400):
        a=rng.integers(0,len(x)-700)
        x[a:a+700]+=rng.uniform(.02,.106)*np.sin(t[:700]*rng.uniform(6000,17600))*np.exp(-t[:700]*165)
    for start,hz in [(1,130),(4.5,91),(8.2,112),(10.1,220)]:
        u=(t-start+6)%12-6
        x+=np.exp(-(u+side*.28)**2*.81)*(.06*np.sin(6.283*(hz*u-9*u*u))+.04*np.sin(6.283*(.5*hz*u-4*u*u)))
    return x+.03*np.sin(2*np.pi*52*t)
with wave.open('assets/audio/lower.wav','wb') as file:
    file.setparams((2,2,rate,0,'NONE',''))
    file.writeframes((np.stack([channel(-1),channel(1)],axis=1)*28500).astype('<i2').tobytes())
