# A logó geometriája: 12 osztás, a 12-es (felső) hosszú és ciánkék, középen jelből rajzolt H.
import math,sys
BG='#0d0a12'; BONE='#ece6df'; CY='#7ff0ff'; AM='#ff9a62'
def mark(small=False, glow=False):
    o=[]
    if not small:
        for i in range(1,12):
            a=math.radians(i*30-90); r1,r2=200,222
            o.append(f'<line x1="{256+r1*math.cos(a):.2f}" y1="{256+r1*math.sin(a):.2f}" x2="{256+r2*math.cos(a):.2f}" y2="{256+r2*math.sin(a):.2f}" stroke="{BONE}" stroke-width="12"/>')
        o.append(f'<line x1="256" y1="34" x2="256" y2="104" stroke="{CY}" stroke-width="14"/>')
        L,R,T,B,w,p=156,356,146,366,30,17
    else:
        L,R,T,B,w,p=112,400,76,436,54,34
    o.append(f'<line x1="{L}" y1="{T}" x2="{L}" y2="{B}" stroke="{BONE}" stroke-width="{w}"/><line x1="{R}" y1="{T}" x2="{R}" y2="{B}" stroke="{BONE}" stroke-width="{w}"/>')
    if small: pts=[(L+w/2,256),(196,256),(232,164),(284,348),(318,256),(R-w/2,256)]
    else: pts=[(L+w/2,256),(206,256),(232,196),(258,322),(284,220),(300,256),(R-w/2,256)]
    d=' '.join(f'{x},{y}' for x,y in pts)
    if glow: o.append(f'<polyline points="{d}" fill="none" stroke="{CY}" stroke-width="{p*2.6}" stroke-linejoin="round" opacity=".16"/>')
    o.append(f'<polyline points="{d}" fill="none" stroke="{CY}" stroke-width="{p}" stroke-linejoin="miter" stroke-miterlimit="6"/>')
    return ''.join(o)
def icon(small=False):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512"><defs><radialGradient id="g" cx=".5" cy="1.05" r="1"><stop offset="0" stop-color="#7a2f26"/><stop offset=".45" stop-color="#2b1520"/><stop offset="1" stop-color="{BG}"/></radialGradient></defs><rect width="512" height="512" rx="96" fill="url(#g)"/>'+(mark(True) if small else f'<g transform="translate(20.5 20.5) scale(.92)">{mark()}</g>')+'</svg>'
open('icon.svg','w').write(icon()); open('icon_small.svg','w').write(icon(True))
open('logo_mark.svg','w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">{mark()}</svg>')
