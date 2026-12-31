"""Zeichnet icon.svg: eine flauschige, lachende Spinne im Netz. Danach macht werkzeug/icon.gd daraus das PNG."""
import math, random
from pathlib import Path
random.seed(4); P=lambda x,y:f"{x:.0f} {y:.0f}"
o=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024"><defs>'
'<radialGradient id="b" cx=".5" cy=".4" r=".8"><stop offset="0" stop-color="#fff3a0"/><stop offset=".45" stop-color="#a8e05a"/><stop offset="1" stop-color="#2fa36b"/></radialGradient>'
'<radialGradient id="k" cx=".42" cy=".28" r=".85"><stop offset="0" stop-color="#ffb978"/><stop offset=".55" stop-color="#e8824a"/><stop offset="1" stop-color="#b9532f"/></radialGradient>'
'<radialGradient id="i" cx=".5" cy=".6" r=".6"><stop offset="0" stop-color="#7a4a2a"/><stop offset="1" stop-color="#2a1512"/></radialGradient>'
'</defs><rect width="1024" height="1024" fill="url(#b)"/>']
# Netz
cx,cy=512,500; n=14; w=[2*math.pi*i/n+.1 for i in range(n)]
for a in w: o.append(f'<path d="M{P(cx,cy)}L{P(cx+900*math.cos(a),cy+900*math.sin(a))}" stroke="#ffffff" stroke-opacity=".6" stroke-width="7"/>')
for r in range(400,900,110):
    d=f"M{P(cx+r*math.cos(w[0]),cy+r*math.sin(w[0]))}"
    for i in range(n):
        a,b=w[i],w[i]+2*math.pi/n; m=(a+b)/2
        d+=f"Q{P(cx+r*.84*math.cos(m),cy+r*.84*math.sin(m))} {P(cx+r*math.cos(b),cy+r*math.sin(b))}"
    o.append(f'<path d="{d}" fill="none" stroke="#ffffff" stroke-opacity=".6" stroke-width="7"/>')
# Beine: links/rechts, das rechte obere winkt
B=[((300,430),(120,330),(92,178)),((262,540),(90,500),(60,610)),((290,650),(120,690),(128,836)),((380,740),(270,830),(318,930))]
def bein(p,q,r):
    d=f"M{P(*p)}Q{P(*q)} {P(*r)}"
    o.append(f'<path d="{d}" fill="none" stroke="#8f3f28" stroke-width="82" stroke-linecap="round"/><path d="{d}" fill="none" stroke="#e8824a" stroke-width="62" stroke-linecap="round"/>')
    o.append(f'<circle cx="{r[0]}" cy="{r[1]}" r="40" fill="#fff0d0" stroke="#8f3f28" stroke-width="10"/>')
for b in B: bein(*b); bein(*[(1024-x,y) for x,y in b])
# Flauschiger Koerper
def flausch(rx,ry,n,h,x=512,y=505):
    d=""
    for i in range(n):
        a=2*math.pi*i/n; b=2*math.pi*(i+1)/n; m=(a+b)/2; k=h*random.uniform(.85,1.15)
        if not i: d=f"M{P(x+rx*math.cos(a),y+ry*math.sin(a))}"
        d+=f"Q{P(x+(rx+k)*math.cos(m),y+(ry+k)*math.sin(m))} {P(x+rx*math.cos(b),y+ry*math.sin(b))}"
    return d+"Z"
o.append(f'<path d="{flausch(316,288,26,58)}" fill="url(#k)" stroke="#8f3f28" stroke-width="12" stroke-linejoin="round"/>')
# kleine Haarstraehne
o.append('<path d="M500 216Q470 150 420 158M512 214Q512 130 560 108M526 216Q566 164 606 178" fill="none" stroke="#8f3f28" stroke-width="16" stroke-linecap="round"/>')
# kleine Zusatzaugen
for x,y,r in((330,352,27),(420,296,31)):
    for X in(x,1024-x): o.append(f'<circle cx="{X}" cy="{y}" r="{r}" fill="#2a1512"/><circle cx="{X-r*.3:.0f}" cy="{y-r*.35:.0f}" r="{r*.36:.0f}" fill="#fff"/>')
# grosse Augen
for x,s in((400,1),(624,-1)):
    o.append(f'<circle cx="{x}" cy="462" r="108" fill="#ffffff" stroke="#8f3f28" stroke-width="10"/><circle cx="{x+s*14}" cy="470" r="76" fill="url(#i)"/>'
             f'<circle cx="{x+s*14-26}" cy="440" r="27" fill="#fff"/><circle cx="{x+s*14+28}" cy="500" r="13" fill="#fff"/>')
# Baeckchen
for x in(290,734): o.append(f'<ellipse cx="{x}" cy="600" rx="50" ry="33" fill="#ff7f8a" fill-opacity=".75"/>')
# lachender Mund mit zwei runden Zaehnchen
M="M404 612Q512 650 620 612Q606 738 512 738Q418 738 404 612Z"
o.append(f'<path d="{M}" fill="#7a1f2b"/><path d="M448 712Q512 660 576 712Q548 738 512 738Q476 738 448 712Z" fill="#ff8a95"/>'
 '<path d="M446 624L494 631Q492 672 470 672Q448 670 446 624Z" fill="#fff"/><path d="M578 624L530 631Q532 672 554 672Q576 670 578 624Z" fill="#fff"/>'
 f'<path d="{M}" fill="none" stroke="#5a1a1a" stroke-width="12" stroke-linejoin="round"/>')
o.append('</svg>'); (Path(__file__).resolve().parent.parent / "icon.svg").write_text("".join(o))
