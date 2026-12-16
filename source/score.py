"""The Space of a Breath. Original synthesis and performance score for the journal.

Run with Python 3, NumPy, SciPy and FFmpeg (libvorbis). No imported samples.
python score.py --audit checks levels in the encoded files with soundfile.
The pitch set of Lyra's five strings is D4, F4, A4, C5, E5.
"""
from pathlib import Path
import argparse
import shutil
import subprocess
import numpy as np
from scipy.signal import butter, fftconvolve, sosfilt

OUT = Path(__file__).resolve().parents[1] / 'game' / 'sound'
SR = 32000
TAU = np.pi*2
NOTES = [62,65,69,72,76]
rng = np.random.default_rng(175493)
ffmpeg = shutil.which("ffmpeg") or "D:/tools/bin/ffmpeg.exe"

def clock(length):
    return np.arange(round(SR*length))/SR

def stereo(seconds):
    return np.zeros((round(seconds*SR),2))

def band(x, lo, hi):
    return sosfilt(butter(2,[lo,hi],fs=SR,btype='band',output='sos'),x)

def hiss(t, lo, hi):
    v = band(rng.standard_normal(t.size),lo,hi)
    return v/(v.std()+1.e-8)

def bell(t, center, width):
    return np.exp(-((t-center)/width)**2)

def hit(t, rate, attack=1300):
    return np.exp(-rate*t)*(-np.expm1(-attack*t))

def place(buf, start, x, amplitude=1., pan=.5):
    """Spread an event across stereo, carrying tails over a loop's downbeat."""
    a = round(start*SR)%len(buf)
    n = min(len(x),len(buf)-a)
    amounts = np.array([np.cos(pan*np.pi/2),np.sin(pan*np.pi/2)])*amplitude
    if x.ndim==1:
        x = x[:,None]
    buf[a:a+n] += x[:n]*amounts
    if n<len(x):
        buf[:len(x)-n] += x[n:]*amounts

def room(x, decay, wet, loop):
    # Small wooden early reflections followed by a damped diffuse tail.
    if wet==0:
        return
    u = clock(min(len(x)/SR,decay*1.8))
    for side in [0,1]:
        ir = (hiss(u,185,3300)+.42*hiss(u,110,810))*np.exp(-6.45*u/decay)
        ir[:370] = 0.
        ir *= wet*.64/(np.linalg.norm(ir)+1.e-9)
        for i,tap in enumerate([.014,.024,.041,.059,.108]):
            ir[round(SR*(tap+.0026*side))] += wet*.55/(1+i*.44)
        extra = fftconvolve(x[:,side],ir)
        x[:,side] += extra[:len(x)]
        if loop:
            x[:len(ir)-1,side] += extra[len(x):]

def write(name, x, peak=.62, space=.75, wet=.14, loop=False):
    if x.ndim==1:
        x = np.column_stack((x,x))
    room(x,space,wet,loop)
    if not loop:
        x[:30] *= np.linspace(0.,1.,30)[:,None]
        x[-960:] *= np.linspace(1.,0.,960)[:,None]
    x -= x.mean(axis=0)
    x *= peak/(np.max(np.abs(x))+1.e-10)
    raw = np.asarray(x,dtype='<f4').tobytes()
    subprocess.run([ffmpeg,'-y','-nostdin','-loglevel','error','-f','f32le','-ar',
        str(SR),'-ac','2','-i','-','-c:a','libvorbis','-q:a','6',
        str(OUT/(name+'.ogg'))],input=raw,check=True)
    print('wrote',name,round(len(x)/SR,2),'s',flush=True)

def frequency(note):
    return 440.*2**((note-69.)/12.)

def pluck(note, variant=0, length=5.8):
    """Two transverse modes per gut string, plus soundboard and sympathetic strings."""
    x = stereo(length)
    t = clock(length)
    f = frequency(note)
    position = [.221,.156,.272][variant]
    power = [1.,1.05,.9][variant]
    near = np.zeros(len(t))
    far = np.zeros(len(t))
    for h in range(1,17):
        if h*f>12600: break
        omega = TAU*f*h*np.sqrt(1.+.000025*h*h)
        amplitude = np.sin(np.pi*position*h)/(h**1.52*np.sin(np.pi*position))
        # The downward bend on release is strongest in the first 30 ms.
        phase = omega*t + omega*.000126*(-np.expm1(-31.*t))
        phase0 = .06*rng.normal()
        envelope = np.exp(-(.83+.246*h+.045*(h**1.32))*t)
        near += np.sin(phase+phase0)*envelope*amplitude
        far += np.sin(phase+phase0+.018*h+.005*h*omega*t/h**2)*envelope*amplitude
    # Warm wood and fingertip contact are local to the attack.
    contact = hiss(t,580,6200)*hit(t,139,1600)*.052*power
    box = sum(a*np.sin(TAU*hz*t)*hit(t,d) for a,hz,d in [(.153,168,19),(.106,327,24),(.051,945,53)])
    place(x,0.,(near+contact+box)*(-np.expm1(-840.*t)),.87,.47)
    place(x,0.,far*hit(t,.15,490),.158,.7)
    # Only neighbouring overtones excited by the pluck sing back.
    sympathetic = [(note-12,.064), (note+12,.069), (note+19,.044)]
    sympathetic += [(m,.018) for m in NOTES if abs(m-note) in [3,4,5,7,9]]
    for m,gain in sympathetic:
        a = TAU*frequency(m)*rng.uniform(.9995,1.0005)*t
        body = (.86*np.sin(a+.47)+.34*np.sin(2*a+.25))*hit(t,.81,19)
        place(x,.014,body,gain,rng.uniform(.15,.87))
    return x

def keys():
    for i,m in enumerate(NOTES):
        for variant,suffix in enumerate(['','b','c']):
            write('key'+str(i)+suffix,pluck(m,variant),[.57,.6,.535][variant],2.55,.26)

def knock(t, frequencies, decay, stick):
    wood = sum(np.sin(TAU*hz*(t+.000185*np.expm1(-108.*t)))*gain*
               hit(t,decay*(1.+n*.51),3100.)
               for n,(hz,gain) in enumerate(frequencies))
    return wood + stick*hiss(t,630,5700)*hit(t,decay*2.27,4900.)

def droplet(t, hz):
    wave = np.sin(TAU*hz*t*(1.+1.55*t))
    return wave*hit(t,93.,1630.) + .28*hiss(t,1650,8900)*hit(t,185.)

def steps():
    for i in range(4):
        for wet in [False,True]:
            x = stereo(.84)
            t = clock(.27)
            f = rng.uniform(.87,1.08)
            v = knock(t,[(156*f,.95),(304*f,.46),(442*f,.26),(828*f,.32),(1175*f,.18)],31,.31)
            place(x,.004,v,.76,.46)
            heel = knock(t,[(230*f,.68),(465*f,.52),(916*f,.46),(1374*f,.24)],53,.39)
            place(x,rng.uniform(.024,.044),heel,.89,.52)
            place(x,.017,hiss(t,230,873)*hit(t,23.),.186,.55)
            place(x,.065,hiss(t,820,4400)*bell(t,.049,.043),.057 if wet else .086,.48)
            if wet:
                u = clock(.48)
                for p in [.26,.72]:
                    skirt = hiss(u,720,7800)*hit(u,12,270)
                    skirt += .64*hiss(u,210,890)*hit(u,19,157)
                    place(x,.023,skirt,.25,p)
                for _ in range(36):
                    u = clock(.06)
                    wait = rng.exponential(.087)
                    place(x,.04+min(.35,wait),droplet(u,rng.uniform(720,3260)),
                          rng.uniform(.064,.18),rng.uniform(.19,.85))
            suffix = '' if i==0 else str(i+1)
            write(('splash' if wet else 'step')+suffix,x,.63,.81,.165)

def parchment():
    for i in range(3):
        x = stereo(1.72)
        t = clock(1.22)
        # Lift one corner, bow the spine, fan the paper, release and settle.
        moments = [.084,.225,.53,.832]
        widths = [.036,.072,.175,.067]
        levels = [.27,.46,.77,.52]
        for j,(moment,width,gain) in enumerate(zip(moments,widths,levels)):
            mid = moment*rng.uniform(.95,1.085)
            shape = bell(t,mid,width)
            paper = hiss(t,395,3530) + .57*hiss(t,3450,9200)+.46*hiss(t,136,420)
            flutter = .82+.14*np.sin(t*92+np.sin(t*13)*6)+.08*np.sin(175*t)
            place(x,0.,paper*shape*flutter,gain,.71-j*.13)
            for _ in range(14):
                u = clock(.056)
                crackle = hiss(u,1450,8400)*hit(u,rng.uniform(107.,326.))
                place(x,max(.02,mid+rng.normal()*width*.52),crackle,
                      rng.uniform(.16,.61),rng.uniform(.18,.82))
        u = clock(.36)
        lay = knock(u,[(99,.83),(174,.44),(380,.25)],24,.54)
        place(x,.834+rng.uniform(-.03,.05),lay,.97,.32)
        suffix = '' if i==0 else str(i+1)
        write('paper'+suffix,x,.70,.58,.112)

def pen_and_lamp():
    for i in range(2):
        suffix = '' if i==0 else '2'
        x = stereo(2.58)
        for j,at in enumerate([.045,.17,.276,.417,.54,.862,1.04,1.175,1.305,1.429,1.571,1.783,1.891]):
            length = rng.uniform(.072,.188)
            u = clock(length)
            nib = hiss(u,1200,6900)*.34+hiss(u,440,1890)*.33
            nib += np.sin(TAU*rng.uniform(1650,2180)*u*(1.-.67*u))*.115
            nib *= np.sin(np.pi*u/length)**.71 * (.8+.16*np.sin(u*181)+.09*np.cos(u*442))
            place(x,at,nib,rng.uniform(.42,.94),.37+j*.022)
            u = clock(.07)
            tip = knock(u,[(536,.51),(930,.31),(1520,.11)],97,.31)
            place(x,at,tip,.22,.42)
        write('quill'+suffix,x,.69,.43,.08)
        x = stereo(2.46)
        u = clock(.18)
        place(x,.044,droplet(u,rng.uniform(720,940)),.51,.47)
        u = clock(2.)
        whisper = hiss(u,910,4680)*bell(u,.42,.27)*.04
        for m in [69,76,81]:
            whisper += .025*np.sin(TAU*frequency(m)*u)*hit(u,1.86,21)
        place(x,.009,whisper,.91,.56)
        write('ink'+suffix,x,.42,1.3,.21)
        x = stereo(2.64)
        u = clock(.54)
        for j,at in enumerate([.003,.097,.139]):
            q = knock(u,[(302,.48),(724,.72),(1536,.54),(2948,.29)],21.+j*8.,.36)
            place(x,at,q,[.48,.76,.26][j],.48)
        u = clock(2.18)
        for m in [74,81,86]:
            place(x,.105,np.sin(TAU*frequency(m)*u)*hit(u,3.2),.112,.54)
        flame = (hiss(u,97,508)+.24*hiss(u,600,3890))*hit(u,5.4,17.)
        place(x,.168,flame,.28,.5)
        write('latch'+suffix,x,.59,1.7,.22)

def smooth_loop(x):
    # Equal-power splice at a non-musical point.
    n = round(.39*SR)
    fade = np.linspace(0,np.pi/2,n)[:,None]
    x[n:n+n] = x[n:n+n]*np.sin(fade)+x[-n:]*np.cos(fade)
    return x[n:-n].copy()

def ambience():
    for glass in [True,False]:
        duration = 26.57 if glass else 23.87
        x = stereo(duration)
        t = clock(duration)
        for channel in range(2):
            swell = .85+.13*np.sin(.69*t+.3*channel)+.09*np.sin(1.37*t)
            if glass:
                x[:,channel] = (.26*hiss(t,110,445)+.17*hiss(t,714,3270)+.05*hiss(t,3800,7900))*swell
            else:
                x[:,channel] = (.39*hiss(t,125,675)+.51*hiss(t,480,3900)+.39*hiss(t,4100,10100))*swell
        # Short speckles stay quiet enough to allow individual larger drops.
        u = clock(.105)
        taps = []
        for k in range(32):
            if glass:
                tap = hiss(u,1350,6750)*hit(u,rng.uniform(206.,414.))
                detune = rng.uniform(.97,1.03)
                for freq,rate,gain in [(417.,56.,.68),(961.,86.,.51),(1581.,117.,.63),(2785.,191.,.24)]:
                    tap += np.sin(TAU*detune*freq*u)*hit(u,rate)*gain
            else:
                tap = hiss(u,900,8800)*hit(u,132.) + droplet(u,rng.uniform(820,2830))*.84
            taps.append(tap)
        for j in range(960 if glass else 5850):
            level = rng.uniform(.21,.91)*(1. if glass else 1.46)
            place(x,rng.uniform(0,duration),taps[j%32],level,rng.uniform(.03,.97))
        for j in range(61 if glass else 350):
            at = rng.uniform(0,duration)
            p = rng.uniform(.07,.91)
            amp = rng.uniform(.64,1.68)
            place(x,at,taps[j%32],amp,p)
            if glass:
                # The second, softer tap is the bead reaching a lower pane.
                place(x,at+rng.uniform(.071,.31),taps[(j+11)%32],amp*.56,min(.99,p+.028))
            else:
                place(x,at+.014,droplet(u,rng.uniform(410,980)),amp*1.15,p)
        x = smooth_loop(x)
        write('glass' if glass else 'water',x,.72,.81 if glass else 1.15,.16 if glass else .12,True)
    t = clock(19.8)
    gust = stereo(19.8)
    for side in range(2):
        y = (.38*hiss(t,89,345)+.12*hiss(t,420,1190)+.036*hiss(t,2900,5800))
        gust[:,side] = y*(.46+.20*np.cos(1.28*t+.47*side)+.26*np.cos(.51*t))
    write('wind',smooth_loop(gust),.57,1.3,.17,True)
    # Incomprehensible pairs of voices beyond the bridge, vowel-resonant noise
    # and glottal pulses attenuated above 1.6 kHz as if heard through a wall.
    x = stereo(30.73)
    for _ in range(48):
        p = rng.uniform(.13,.88)
        pitch = rng.uniform(118.,238.)
        onset = rng.uniform(0,30.)
        for syllable in range(rng.integers(4,10)):
            dur = rng.uniform(.126,.334)
            u = clock(dur)
            f = pitch*rng.uniform(.91,1.07)
            phase = TAU*f*(u+rng.uniform(-.135,.157)*u*u)
            f1,f2 = [(410,1580),(605,1180),(350,931),(671,1440)][rng.integers(4)]
            y = sum(np.sin(h*phase)*(.27+np.exp(-((f*h-f1)/165)**2)+
                     .68*np.exp(-((f*h-f2)/213)**2))/h**.74 for h in range(1,11))
            y += .08*hiss(u,460,1550)
            y *= np.sin(np.pi*u/dur)**1.17
            place(x,onset,y,rng.uniform(.31,.86),p)
            onset += dur*rng.uniform(.74,1.07)
    write('voices',x,.49,2.3,.59,True)

def sustained(note, duration, phase0):
    t = clock(duration)
    f = frequency(note)
    # The bow enters on a slow breath. Detuning is shared across harmonics.
    pitch = TAU*f*t + .052*np.sin(24.1*t + phase0)+.26*np.sin(t*1.37+phase0)
    tone = sum(np.sin(h*pitch+phase0)*a for h,a in
               [(1.,.72),(1.0017,.27),(.9988,.36),(2.,.28),(3.,.092),(4.,.059),(5.,.027)])
    return (tone+.014*hiss(t,430,1940))*np.sin(np.pi*t/duration)**1.84

def music():
    # Two related 8-bar cycles at 60 bpm, with the second ending left open.
    keys_by_bar = [[38,45,53,57,64],[34,41,53,57,60],[41,48,52,57,60],[36,43,52,55,62],
       [38,45,53,57,60],[34,41,50,57,60],[31,43,50,53,57],[33,45,52,55,62],
       [38,45,53,57,64],[34,41,50,53,60],[41,48,52,57,60],[36,43,52,55,62],
       [31,43,50,53,57],[34,41,50,53,60],[33,45,52,55,62],[38,45,53,57,64]]
    bow,lace,air = [stereo(64) for _ in range(3)]
    samples = {}
    def string(n):
        if n not in samples:
            samples[n] = pluck(n,2,4.2)
        return samples[n]
    for bar,chord in enumerate(keys_by_bar):
        for j,n in enumerate(chord):
            if bar in [3,10,14,15] and j>=3: continue
            hold = rng.uniform(5.58,6.42)
            place(bow,bar*4-.97+j*.123,sustained(n,hold,rng.random()*TAU),
                  [.56,.47,.37,.33,.26][j], [.39,.59,.27,.72,.54][j])
        if bar in [3,7,14,15]: continue
        sequence = [0,1,3,2,4] if bar<8 else [1,3,4,2]
        for j,k in enumerate(sequence):
            when = bar*4+[.014,.688,1.345,2.014,2.695][j]+rng.uniform(-.012,.021)
            place(lace,when,string(chord[k]+12),[.93,.47,.58,.43,.52][j],rng.uniform(.24,.79))
    for position,index in [(0,0),(1,2),(1.66,1),(3,3),(5.33,2),(8,4),(10,3),(11,2),
                           (12,1),(16,0),(17,2),(17.66,1),(19,3),(21.33,2),(24,1),
                           (26,0),(28,2),(34,0),(36,2),(36.67,1),(38,3),(43,2),
                           (48,1),(49,0),(52,3),(54,2),(57,1),(59,0)]:
        place(air,position,string(NOTES[index]+12),.78,.51)
        place(air,position-.28,sustained(NOTES[index],3.81,rng.random()*TAU),.24,.37)
    for name,track in [('bow',bow),('lace',lace),('air',air)]:
        write(name,track,.61,2.14,.32,True)

def audit():
    import soundfile as sf
    print('name','seconds','peak_dBFS','rms_dBFS')
    for file in sorted(OUT.glob('*.ogg')):
        x,rate = sf.read(file)
        assert np.all(np.isfinite(x)) and x.shape[1]==2 and np.abs(x).max()<.97, file
        print(f'{file.stem:11} {len(x)/rate:6.2f} {20*np.log10(np.max(abs(x))):6.1f} {10*np.log10(np.mean(x*x)):6.1f}')

if __name__=='__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--audit',action='store_true')
    parser.add_argument('--only',choices=['effects','ambience','music'])
    args = parser.parse_args()
    if args.audit:
        audit()
    else:
        if args.only in (None,'effects'):
            keys()
            steps()
            parchment()
            pen_and_lamp()
        if args.only in (None,'ambience'):
            rng = np.random.default_rng(35468)
            ambience()
        if args.only in (None,'music'):
            rng = np.random.default_rng(91632)
            music()
