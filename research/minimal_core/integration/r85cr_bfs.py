from pathlib import Path
source=Path(__file__).with_name("r85cr_r1_candidate.py").read_text()
exec(source[:source.index("def deep()")])
def reach(h):
    s=(1,1,1,0)
    for b in h:s=move(s,b,exact(s))
    return s
p=sys.argv[1]
layer=[(reach(p+"1011110000000"),reach(p+"1011101110000000"),"")]
for d in range(30):
    print(d,len(layer),flush=True)
    nxt=[]
    for x,y,w in layer:
        a=exact(x)
        if a!=exact(y):
            print(p,w,a,not a)
            sys.exit(0)
        for b in range(1+int(a)):
            nxt.append((move(x,b,a),move(y,b,a),w+str(b)))
    layer=nxt
raise ValueError('depth limit')
