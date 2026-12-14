"""Original 20-second rain, passing traffic, synth chords and pager."""
from pathlib import Path
import numpy as np
import wave
rate=22050
t=np.arange(rate*20)/rate
rng=np.random.default_rng(2091)
noise=rng.normal(size=len(t))
rain=np.convolve(noise,np.ones(10)/10,mode='same')
mix=.058*rain+.009*noise
for i,chord in enumerate([(55,82.407,130.81),(49,73.42,123.47),(43.65,65.41,110),(41.2,61.74,98)]):
    x=t-4.6*i
    env=np.clip(x*1.1,0,1)*np.exp(-.4*np.maximum(x-3,0))
    for f in chord:
        mix+=env*(.075*np.sin(2*np.pi*f*t)+.042*np.sin(4*np.pi*f*t+.4*np.sin(t)))
for start in (2,6):
    x=t-start
    mix+=np.exp(-x*x*1.3)*(.16*rain+.04*np.sin(2*np.pi*(170*x-9*x*x)))
for start,f in [(8,740),(8.2,988),(8.45,494),(16,740),(16.2,988)]:
    x=np.maximum(t-start,0)
    mix+=.15*np.sin(2*np.pi*f*x)*np.exp(-x*4)*np.minimum(1,x*80)
mix*=np.minimum(1,t*3)*np.minimum(1,20-t)
with wave.open(str(Path('assets/audio/shift.wav')),'wb') as out:
    out.setparams((1,2,rate,0,'NONE',''))
    out.writeframes((np.clip(mix,-1,1)*30000).astype('<i2').tobytes())
