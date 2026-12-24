import re
from PIL import Image, ImageDraw, ImageFont
import os, font_roboto
FD=os.path.join(os.path.dirname(font_roboto.__file__),'files')+os.sep
DRAW=6; OUT=3            # draw at 6 px/dp, deliver 3 px/dp
def font(weight,sp): return ImageFont.truetype(FD+{'r':'Roboto-Regular.ttf','m':'Roboto-Medium.ttf','b':'Roboto-Bold.ttf'}[weight], int(round(sp*DRAW)))
def hexrgb(h): h=h.lstrip('#'); return tuple(int(h[i:i+2],16) for i in (0,2,4))
def mix(fg,bg,a): return tuple(int(round(fg[i]*a+bg[i]*(1-a))) for i in range(3))
PAL={
 'light':dict(bg='#FFFFFF',text='#1A202C',sec='#556274',primary='#00796B',onp='#FFFFFF',track='#E3E8EE',income='#2E7D32',expense='#C62828',transfer='#1565C0',warning='#9A5B00',stroke=((0,0,0),0.12)),
 'dark':dict(bg='#1E222B',text='#ECEFF1',sec='#90A4AE',primary='#26A69A',onp='#00201C',track='#2E3440',income='#81C784',expense='#EF9A9A',transfer='#90CAF9',warning='#FFB74D',stroke=((255,255,255),0.12)),
}
ICON={
 'add':"M19,13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z",'remove':"M19,13H5v-2h14v2z",
 'swap':"M6.99,11L3,15l3.99,4v-3H14v-2H6.99v-3zM21,9l-3.99,-4v3H10v2h7.01v3L21,9z",
 'bolt':"M7,2v11h3v9l7,-12h-4l4,-8z",
 'down':"M20,12l-1.41,-1.41L13,16.17V4h-2v12.17l-5.58,-5.59L4,12l8,8 8,-8z",
 'up':"M4,12l1.41,1.41L11,7.83V20h2V7.83l5.58,5.59L20,12l-8,-8 -8,8z"}
def parse(d):
    toks=re.findall(r'[MmLlHhVvZz]|-?\d*\.?\d+',d); i=0; cmd=None; x=y=0.0; polys=[]; cur=[]
    def num():
        nonlocal i; v=float(toks[i]); i+=1; return v
    while i<len(toks):
        if re.match(r'[A-Za-z]',toks[i]): cmd=toks[i]; i+=1
        if cmd in 'Zz': 
            if cur: polys.append(cur); cur=[]
            continue
        if cmd=='M': x,y=num(),num(); cur=[(x,y)]; cmd='L'
        elif cmd=='m': x,y=x+num(),y+num(); cur=[(x,y)]; cmd='l'
        elif cmd=='L': x,y=num(),num(); cur.append((x,y))
        elif cmd=='l': x,y=x+num(),y+num(); cur.append((x,y))
        elif cmd=='H': x=num(); cur.append((x,y))
        elif cmd=='h': x+=num(); cur.append((x,y))
        elif cmd=='V': y=num(); cur.append((x,y))
        elif cmd=='v': y+=num(); cur.append((x,y))
    if cur: polys.append(cur)
    return polys
class Canvas:
    def __init__(s,w,h,theme):
        s.w,s.h=w,h; s.p=PAL[theme]; s.bg=hexrgb(s.p['bg'])
        s.im=Image.new('RGBA',(int(w*DRAW),int(h*DRAW)),(0,0,0,0)); s.d=ImageDraw.Draw(s.im)
    def c(s,k): return hexrgb(s.p[k])
    def tint(s,k,a=0.14): return mix(s.c(k),s.bg,a)
    def rr(s,x0,y0,x1,y1,r,fill=None,outline=None,ow=1):
        s.d.rounded_rectangle((x0*DRAW,y0*DRAW,x1*DRAW-1,y1*DRAW-1),radius=r*DRAW,fill=fill,outline=outline,width=int(ow*DRAW) if outline else 0)
    def oval(s,cx,cy,r,fill): s.d.ellipse(((cx-r)*DRAW,(cy-r)*DRAW,(cx+r)*DRAW,(cy+r)*DRAW),fill=fill)
    def text(s,x,base,t,weight,sp,color,anchor='ls'):
        s.d.text((x*DRAW,base*DRAW),t,font=font(weight,sp),fill=color,anchor=anchor)
    def tw(s,t,weight,sp): return font(weight,sp).getlength(t)/DRAW
    def icon(s,name,cx,cy,size,color):
        k=size*DRAW/24
        for poly in parse(ICON[name]):
            s.d.polygon([(cx*DRAW+(px-12)*k, cy*DRAW+(py-12)*k) for px,py in poly],fill=color)
    def card(s,r=24):
        sc,sa=s.p['stroke']; edge=mix(sc,s.bg,sa)
        s.rr(0,0,s.w,s.h,r,fill=s.bg,outline=edge,ow=1)
    def save(s,path):
        w,h=int(s.w*OUT),int(s.h*OUT); out=s.im.resize((w,h),Image.LANCZOS)
        m=Image.new('L',(int(s.w*DRAW),int(s.h*DRAW)),0); ImageDraw.Draw(m).rounded_rectangle((0,0,s.w*DRAW-1,s.h*DRAW-1),radius=24*DRAW,fill=255)
        out.putalpha(m.resize((w,h),Image.LANCZOS)); out.save(path,optimize=True)
LINE=1.17; ASC=0.927
def base_centered(cy,sp): return cy-LINE*sp/2+ASC*sp

def quick_add(theme,labels):
    C=Canvas(360,107,theme); C.card()
    items=[('remove','expense',labels[0]),('add','income',labels[1]),('swap','transfer',labels[2]),('bolt','warning',labels[3])]
    top=(107-(56+6+LINE*13))/2
    for i,(ic,col,lab) in enumerate(items):
        cx=6+87*(i+.5); cy=top+28
        C.oval(cx,cy,28,C.tint(col)); C.icon(ic,cx,cy,28,C.c(col))
        C.text(cx,top+56+6+ASC*13,lab,'b',13,C.c('text'),'ms')
    return C

def overview(theme,bal,income,spent,net,net_neg=False,H=200):
    C=Canvas(360,H,theme); C.card()
    # header
    label_top=10+(34-LINE*12)/2; C.text(16,label_top+ASC*12,'Total balance','r',12,C.c('sec'))
    tw=C.tw('Expense','b',12); bw=10+16+4+tw+12; bx1=348; bx0=bx1-bw
    C.rr(bx0,10,bx1,44,17,fill=C.c('primary')); C.icon('add',bx0+10+8,27,16,C.c('onp'))
    C.text(bx0+10+16+4,base_centered(27,12),'Expense','b',12,C.c('onp'))
    # balance
    C.text(16,base_centered(46+23,38),bal,'b',38,C.c('expense' if False else 'text'))
    # pills
    ph=12+LINE*11+4+LINE*17+13; ptop=H-10-ph
    def pill(x0,x1,col,ic,cap,val):
        C.rr(x0,ptop,x1,ptop+ph,12,fill=C.tint(col),outline=mix(C.c(col),C.bg,0.20))
        C.icon(ic,x0+12+6,ptop+12+LINE*11/2,12,C.c(col))
        C.text(x0+12+12+4,ptop+12+ASC*11,cap,'r',11,C.c('sec'))
        C.text(x0+12,ptop+12+LINE*11+4+ASC*17,val,'b',17,C.c(col))
    pill(16+4-4,16+163-4,'income','down','Income · Nov',income)
    pill(16+163+4,342,'expense','up','Spent · Nov',spent)
    # net row, centred in the free space
    free0=46+46; free1=ptop; cy=(free0+free1)/2
    C.text(16,base_centered(cy,12),'Net · Nov','r',12,C.c('sec'))
    nx=16+C.tw('Net · Nov','r',12)+8
    C.text(nx,base_centered(cy,15),net,'b',15,C.c('expense' if net_neg else 'income'))
    return C

def budgets(theme,rows,count,H=232):
    C=Canvas(360,H,theme); C.card()
    C.text(16,14+ASC*12,'Budgets','m',12,C.c('sec'))
    C.text(344,14+ASC*12,count,'r',12,C.c('sec'),'rs')
    area0=14+LINE*12+8; area1=H-12; cell=(area1-area0)/len(rows)
    for i,(name,left,pct,state) in enumerate(rows):
        cy=area0+cell*(i+.5); content=LINE*15+6+max(LINE*13,10); y=cy-content/2
        # line 1
        C.text(16,y+ASC*15,name,'b',15,C.c('text'))
        x=16+C.tw(name,'b',15)
        if state!='ok':
            col='warning' if state=='near' else 'expense'; lab='Near limit' if state=='near' else 'Over'
            cw=C.tw(lab,'b',11)+12; ch=LINE*11+2; l1=y+LINE*15/2
            C.rr(x+6,l1-ch/2,x+6+cw,l1+ch/2,6,fill=C.tint(col)); C.text(x+6+6,base_centered(l1,11),lab,'b',11,C.c(col))
        C.text(344,y+ASC*12+ (LINE*15-LINE*12)/2,left,'r',12,C.c('sec'),'rs')
        # line 2
        l2=y+LINE*15+6; mid=l2+max(LINE*13,10)/2; bar0,bar1=16,344-50
        C.rr(bar0,mid-5,bar1,mid+5,5,fill=C.c('track'))
        col={'ok':'primary','near':'warning','over':'expense'}[state]
        fw=(bar1-bar0)*min(pct,100)/100
        if fw>0: C.rr(bar0,mid-5,bar0+max(fw,10),mid+5,5,fill=C.c(col))
        C.text(344,base_centered(mid,13),f'{min(pct,100)}%','b',13,C.c('text'),'rs')
    return C
