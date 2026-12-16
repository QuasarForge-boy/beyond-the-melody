"""Index the original, untouched Godot review frames. Run from the project tree."""
from html import escape
from pathlib import Path
from json import loads
from zipfile import ZipFile, ZIP_STORED

root=Path(__file__).resolve().parents[1]
folder=root/'proof'
frames=loads((folder/'portraits/frames.json').read_text(encoding='utf-8-sig'))
assets={'portraits/frames.json'}
def picture(key,title):
    name=key+'.png'
    assert (folder/name).is_file(),name
    assets.add(name)
    return f'<figure><a href="{name}"><img loading="lazy" width="1920" height="1080" alt="{escape(title)}" src="{name}"></a><figcaption>{escape(title)}</figcaption></figure>'
def row(content):
    return '<div class="row">'+''.join(content)+'</div>'
def part(title,items):
    return f'<h2>{title}</h2>'+row(picture(k,n) for k,n in items)
body = """<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>A little light · The painted cast</title>
<style>
*{box-sizing:border-box}body{background:#11111c;color:#f8eedf;font:18px/1.65 Georgia,serif;margin:auto;padding:4vw;max-width:1900px}
h1,h2{font-weight:normal;font-style:italic;letter-spacing:-.03em;margin:0}
h1{font-size:clamp(46px,6vw,103px);line-height:1.22}h2{font-size:clamp(32px,3.8vw,63px);color:#eac189;margin-top:1.2em}
p{max-width:770px;color:#d2c7bd}small,nav,summary{letter-spacing:.12em;font:14px/2 system-ui;color:#d2b58b}
nav{position:sticky;z-index:2;top:0;padding:15px 0;background:#11111cf7;border-bottom:1px solid #483642}
nav a{margin-right:24px}a{color:#ffe0a3;text-decoration:none}a:hover{text-decoration:underline}
.row{display:grid;grid-template-columns:repeat(3,1fr);gap:1.4vw;margin-top:18px}figure{margin:0}img{width:100%;height:auto;display:block;aspect-ratio:16/9;object-fit:contain;background:#0a0a12}
figcaption{color:#e3d5c3;font-size:16px;padding:.35em 0 1em}section{scroll-margin-top:70px}
summary{cursor:pointer}strong{color:#eaca9c;font-weight:normal}details{padding:8px 0 28px;border-bottom:1px solid #483642}
@media(max-width:740px){.row{grid-template-columns:1fr}nav a{margin-right:12px}body{font-size:16px}}
</style>
<small>BACKGROUND PONY &nbsp; / &nbsp; BEYOND THE MELODY &nbsp; / &nbsp; STUDIO PROOFS</small><h1>A little light</h1>
<p>Frames from the running game. Choose a picture to inspect it at its original resolution. Each portrait takes a closer camera position in the same lighting as the street. Expand the strips below to compare a hoof plant or the return from a pluck.</p>
<nav><a href="#lyra">Lyra</a><a href="#people">Residents</a><a href="#motion">Motion</a><a href="#book">Journal</a><a href="#rain">The bridge</a><a href="#end">Return</a></nav>
<section id="lyra"><h2>Six expressions</h2>
<p>At dusk the light picks out the pale mane and the brass zipper. At the boundary it leaves a narrow amber crescent in the iris. Look for the change in the ear, the angle of the muzzle and the weight of the hood.</p>"""
poses=['calm_smile','wistful_ear_droop','rain_tears_hooded','lyre_eyes_closed','boundary_cold_shiver','serene_acceptance']
people=['honeycomb','stitch','folio','alder','umber','iris']
def plate(key,view):
    return row([picture('portraits/wide_'+view,'Street'),picture('portraits/full_'+key,'Full figure'),picture('portraits/face_'+key,'Portrait')])
for key in poses:
    body+='<strong>'+key.replace('_',' ').capitalize()+'</strong>'+plate(key,key)
body+='</section><section id="people"><h2>The residents</h2><p>Honeycomb has flour-coloured lace, Stitch carries the mail, and Folio wears the gold frames of a reader. The last three pictures follow the passersby at their own depth in the rain and sun.</p>'
for k,wide in zip(people,[poses[0],poses[1],poses[5]]+people[3:]):
    body+='<strong>'+k.capitalize()+'</strong>'+plate(k,wide)
body+='</section><section id="motion"><h2>Motion and scale</h2>'
for title,keys in [('Native street crops',['crop_'+k for k in poses+people]),('Walking through water',[f'step_{i:02d}' for i in range(10)]),('The fourth string',[f'pluck_{i:02d}' for i in range(8)])]:
    body+='<details><summary>'+title+'</summary>'+row(picture('portraits/'+k,k.replace('_',' ').capitalize()) for k in keys)+'</details>'
body+='</section><section id="book">'+part('From paper to river',[('desk','The cottage'),('tulip','The pressed flower'),('page','A little light'),('turn','The turning sheet'),('fold','The first fold'),('popup','Four separate hinges'),('opening','The wash opens'),('vista','The valley'),('baker','A familiar door')])
body+='</section><section id="rain">'+part('Across the bridge',[('written','A name on a tag'),('blank','The paper he sees'),('repair','The wick takes'),('mist','Past the last house'),('shelter','Stitch asks a question'),('plucked','A wire in the wind'),('dream','The roofless room'),('veil','A space at the end'),('answer','The reply')])
body+='</section><section id="end">'+part('The light stayed on',[('invitation','A place at the table'),('coda','Home by the long way'),('home','Tomorrow morning'),('signed','A name in ink'),('end','The strokes lift'),('dissolved','The paper remains')])+'</section></html>'
(folder/'Review.html').write_text(body,encoding='utf8')
assets.add('Review.html')
if isinstance(frames,dict): frames=frames['frames']
assert all('portraits/'+f['file'] in assets for f in frames)
with ZipFile(root/'Beyond-the-Melody-2-Frames.zip','w',ZIP_STORED) as z:
    for k in sorted(assets):z.write(folder/k,'A little light/'+k)
with ZipFile(root/'Beyond-the-Melody-2-Frames.zip') as z:assert z.testzip() is None
print('Indexed',len(assets)-2,'PNG frames')

