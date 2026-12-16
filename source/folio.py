"""Eight original pieces for the journal, with a second, quieter voice under the lyre.
Figures are scale degrees. Zero holds a rest. Times in the exported score drive the ink.
"""
import json
from functools import lru_cache
from score import (np, TAU, SR, OUT, place, clock, hiss, frequency, pluck, write, stereo)
PITCH=[62,64,65,67,69,70,72,74]
# opening, answer, contrasting phrase, cadence. The left hand follows changing bass roots.
PIECES=[
 (88, [1,.5,.5,1,1], '13535 67853 42352 13578 87853 64321 23543 21100', '16345151', 0),
 (67, [1.5,.5,1,1], '5135 0532 3123 5500 6753 2132 5432 1000', '11644551', 1),
 (80, [.5,.5,1,.5,.5,1], '302310 201760 501320 100210 303450 602430 523210 201000', '17364451', 2),
 (76, [.5,.5,.5,.5,1], '31235 65876 53234 51230 31235 68563 45321 32100', '36156451', 0),
 (58, [1,.5,.5,1], '8656 4530 6432 3100 5465 3212 4323 2100', '64156421', 3),
 (86, [.5,.5,.5,1,.5,1], '135871 241652 357863 278650 876531 654323 542312 351000', '12456651', 2),
 (56, [1,1,.5,.5,1], '05032 10020 03045 30000 06054 30210 20032 10000', '17634151', 3),
 (70, [1,.5,.5,1,1], '15328 07532 13568 50000 15328 87563 42532 10000', '15641151', 1)
]
@lru_cache(None)
def string(n,v=0):return pluck(n,v,4.5)
def air(n,seconds,vowel=False):
    t=clock(seconds)
    hz=frequency(n)
    phase=TAU*hz*(t+.000083*np.sin(TAU*4.9*t)-.0016*(1-np.exp(-21*t)))
    wave=sum(a*np.sin((k+1)*phase+.31*k) for k,a in enumerate(
        [1,.51,.26,.13,.095,.04,.024] if vowel else [1,.18,.034,.016]))
    breath=hiss(t,372,1840 if vowel else 4880)*(.011 if vowel else .028)
    env=np.sin(np.pi*t/seconds)**.68*(1-.18*t/seconds)
    return (wave+breath)*env
def render():
    for i,n in enumerate(PITCH):
        write('string'+str(i),string(n,i%3).copy(),.51,2.24,.23)
    for name,mel in [('brook',[81,86,88,89]),('humming',[62,69,65,64,62])]:
        hum=name=='humming'
        x=stereo(6.)
        for i,n in enumerate(mel):
            place(x,.25+i*(.75 if hum else .55),air(n,1.55 if i==len(mel)-1 else (.83 if hum else .64),hum),.63 if i%2 else .74,.48+.09*i/len(mel))
        write(name,x,.39,2.8,.48)
    scores=[]
    for j,(bpm,rhythm,part,bass,col) in enumerate(PIECES):
        sec=60./bpm
        bar=sum(rhythm)*sec
        # Reprise with a high harmony and a suspended penultimate bar.
        bars=part.split()+part.split()[4:]
        roots=bass+bass[4:]
        x=stereo(bar*len(bars)+6.9)
        cues=[]
        for b,(line,root) in enumerate(zip(bars,roots)):
            at=.5+bar*b
            base=PITCH[int(root)-1]-12
            level=1.-.18*(b==len(bars)-1)
            place(x,at,string(base,1),.29*level,.32)
            if col in (0,2):
                place(x,at+.48*bar,string(base+7,2),.17,.31)
                place(x,at+.73*bar,string(base+12,1),.107,.43)
            if col in (1,3) or b>=8:
                place(x,at+.07,air(base-12,bar*1.04,True),.086,.65)
            for i,(degree,length) in enumerate(zip(line,rhythm)):
                n=int(degree)-1
                if n>=0:
                    when=at+.02*np.sin(b*2+i*1.9)
                    note=PITCH[n]
                    vel=.62 if i==0 else .42+.096*np.sin(i+b*.43)
                    place(x,when,string(note,(i+b)%3),vel*level,.445+.024*n)
                    cues.append([round(when,3),n,round(length*sec,3)])
                    if b>=8 and i==0:
                        place(x,when+.031,string(note+12,1),.12,.65)
                    if col==1 and i==2:
                        place(x,when+.32*sec,string(note,1),.10,.69)
                at+=length*sec
        write('folio'+str(j),x,.56,2.52,.29)
        scores.append(dict(bpm=bpm,cues=cues,seconds=round(len(x)/SR,3)))
    (OUT.parent/'story/repertoire.json').write_text(json.dumps(scores,separators=(',',':')),encoding='utf8')
if __name__=='__main__':render()

