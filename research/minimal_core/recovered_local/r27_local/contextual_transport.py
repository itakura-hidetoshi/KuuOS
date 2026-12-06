"""R27 bounded contextual history transport. Ordinary functions on structured
state, no linearity. Every new intervention is a hypothetical probe, never an
admission, signature, observation or writeback. Open horizons remain open."""
from collections import Counter
from itertools import combinations
from pathlib import Path
from functools import lru_cache
from time import perf_counter
import copy,json
import response_quotient as rq
import closed_response as old
HERE=Path(__file__).resolve().parent
seal=rq.seal;h=rq.h;need=rq.require
BASE=tuple(rq.OPS)
TIME=('REVIEW_DELAY','APPROVE_DELAY','CLOSE_DELAY','GRAVE_DELAY')
REL=('APPROVE_CURRENT','CLOSE_CURRENT','GRAVE_CURRENT')
ALPH={'A':BASE,'B':BASE+TIME,'C':BASE+REL,'D':BASE+TIME+REL}
HORIZON=6
R26_ANCHOR={'count':132,'depth':8,'root':'d6c3c6c211f1cf6a84ab6bfa03425bb1d996c33539ed84ba3786637b2e57d43b'}
R26_SOURCE='ea04ad7a697e7e8bd1a3bd6ed10ff0845e4abdf846f4856fd32adeb46f8801fd'
R26_IMAGE='4f38fd94e889fb45a12b15e86a1bd065800253d1a6a6bea9d5a4303829b20b5e'
def forward(letter,frame,b,pr,payload):
    s,tip,last=frame;op=letter.split('_')[0];p=copy.deepcopy(payload[op]);at=last+(100 if letter in TIME else 1)
    p.update(parent=tip,at=at,expires=at+50)
    if letter=='APPROVE_CURRENT' and s['review'] is not None:p['data']['review']=s['review']['receipt']
    if letter=='CLOSE_CURRENT' and s['approval'] is not None:p['data']['approval']=s['approval']['receipt']
    if letter=='GRAVE_CURRENT' and s['observations']:p['data']['observation']=s['observations'][-1]['receipt']
    u=rq.response(s,p,b,pr,at)
    return u,(u['state'],h(seal(p)),at) if u['status']=='CANDIDATE_TRANSITION' else None
class Arena:
    def __init__(self,alphabet):self.alphabet=alphabet;self.nodes={};self.ids={}
    def intern(self,d,edges):
        need(len(edges)==len(self.alphabet),'alphabet_coverage');k=(d,tuple(edges))
        if k not in self.ids:
            i=len(self.nodes);self.ids[k]=i;self.nodes[i]=k
        return self.ids[k]
    def trace(self,i,word):
        out=[]
        for a in word:
            need(i is not None,'word_exceeds_horizon');d,edges=self.nodes[i];o,i=edges[self.alphabet.index(a)];out.append(json.loads(o))
            if out[-1]['status']=='BLOCKED':break
        return out
    @lru_cache(None)
    def witness(self,x,y):
        if x==y:return None
        d,a=self.nodes[x];e,b=self.nodes[y];need(d==e,'witness_horizon')
        for sym,(u,_),(v,_) in zip(self.alphabet,a,b):
            if u!=v:return (sym,)
        ws=[]
        for sym,(_,c),(_,f) in zip(self.alphabet,a,b):
            if c!=f:
                need(c is not None and f is not None,'child_incompatible');w=self.witness(c,f);need(w is not None,'child_witness');ws.append((sym,)+w)
        need(ws,'interning_conflict');return min(ws,key=lambda w:(len(w),w))
def expand(x,y,b,pr,payload,arena,d,counts):
    need(x==y,'context_frame_difference');edges=[]
    for a in arena.alphabet:
        u,c=forward(a,x,b,pr,payload);v,f=forward(a,y,b,pr,payload)
        need(u==v and c==f,'native_full_response_difference');counts['native_edges']+=1;child=None
        if c is not None:
            counts['candidate_edges']+=1
            if d>1:child=expand(c,f,b,pr,payload,arena,d-1,counts)
            else:counts['open_frontier']+=1
        else:counts['blocked_edges']+=1
        edges.append((seal(rq.project(u)),child))
    return arena.intern(d,edges)
def restrict(src,dst,root,memo,count):
    if root in memo:return memo[root]
    d,edges=src.nodes[root];e=[]
    for a in dst.alphabet:
        o,c=edges[src.alphabet.index(a)];e.append((o,None if c is None else restrict(src,dst,c,memo,count)));count['restriction_edges']+=1
    k=dst.intern(d,e);memo[root]=k;return k
def closed_compare(ar,i,session,j,count):
    d,es=ar.nodes[i];xs=session.edges(j)
    for a,(o,c) in zip(ar.alphabet,es):
        v,k=xs[a];need(json.loads(o)==v and (c is None)==(k is None),'r26_baseline_response');count['r26_edges']+=1
        if c is not None:closed_compare(ar,c,session,k,count)
def main():
    t=perf_counter();need(h((HERE/'closed_response.py').read_bytes())==R26_SOURCE and h((HERE/'closed_decision_image.json').read_bytes())==R26_IMAGE,'r26_pins')
    need(h(rq.ZPATH.read_bytes())==rq.R23,'r23_zip');z=rq.zipfile.ZipFile(rq.ZPATH);need(z.testzip() is None and set(z.namelist())==set(rq.MEMBERS) and all(h(z.read(k))==v for k,v in rq.MEMBERS.items()),'r23_members')
    base=rq.R24_PIN;cp,records,direct,ev,graph,_=rq.build_checkpoints(z,base);need(cp==rq.CP_PIN,'r25_root')
    roots={c:{} for c in ALPH};arenas={c:Arena(a) for c,a in ALPH.items()};counts={c:Counter() for c in ALPH};frames={};bindings={};baseline=Counter();common=Counter()
    for label,(b,rr,m,pr) in records.items():
        payload={op:next(x['body'] for x in rr if x['body']['op']==op) for op in BASE};dig=[]
        for n in range(len(rr)+1):
            k=(label,n);f=direct[k];q,_,b2,p2=rq.activate(label,n,base,cp);need(q[:3]==f[:3] and set(f[3])==q[3] and b==b2 and pr==p2,'checkpoint_frame');frames[k]=(f[:3],b,pr,payload);bindings[k]=rq.root_binding(label,n,m,payload);common['prefixes']+=1
            if n<len(rr):
                a=rr[n];u=rq.response(f[0],a['body'],b,pr,a['accepted_at']);need(u==rq.response(q[0],a['body'],b2,p2,a['accepted_at']) and u['state']==direct[label,n+1][0],'actual_next');common['actual_next']+=1
            for op in BASE:
                u,_=forward(op,f[:3],b,pr,payload);dig.append([n,op,h(seal(u))]);common['first_candidates']+=1
            for ctx,ar in arenas.items():roots[ctx][k]=expand(f[:3],q[:3],b,pr,payload,ar,HORIZON,counts[ctx])
            session=old.ClosedSession(label,n,base,cp,R26_ANCHOR);closed_compare(arenas['A'],roots['A'][k],session,session.root['class'],baseline)
        need(h(seal(dig))==ev[label]['response_digest'],'r23_digest');common['r23_digest']+=1
        print('PASS history',label,{c:counts[c]['native_edges'] for c in ALPH},flush=True)
    need(common=={'prefixes':99,'actual_next':92,'first_candidates':891,'r23_digest':7} and baseline['r26_edges']==4626,'baseline_coverage')
    nc=Counter();maps={};checks={};sizes={c:len(ar.nodes) for c,ar in arenas.items()}
    for source,target in [('D','B'),('D','C'),('D','A'),('B','A'),('C','A')]:
        m={};a=arenas[source];b=arenas[target]
        for k,i in roots[source].items():need(restrict(a,b,i,m,nc)==roots[target][k],'root_restriction')
        maps[source,target]=m;checks[source+'->'+target]={'reachable_nodes':len(m),'roots':99}
    for i,j in maps['D','A'].items():
        need(maps['B','A'][maps['D','B'][i]]==j and maps['C','A'][maps['D','C'][i]]==j,'restriction_square');nc['commutative_nodes']+=1
    for (source,target),m in maps.items():
        a,b=arenas[source],arenas[target]
        for i,j in m.items():
            d,es=a.nodes[i];e,fs=b.nodes[j];need(d==e,'depth')
            for sym in b.alphabet:
                u,c=es[a.alphabet.index(sym)];v,f=fs[b.alphabet.index(sym)];need(u==v and (c is None and f is None or c is not None and m[c]==f),'edge_naturality');nc['transition_squares']+=1
    need(all(len(arenas[c].nodes)==sizes[c] for c in ALPH),'unexpected_residual')
    stats={};witnesses=[];glue=Counter();obstructions=[];keys=sorted(frames)
    for ctx,ar in arenas.items():
        ids=roots[ctx];s=Counter()
        for x,y in combinations(keys,2):
            a,b=ids[x],ids[y];w=ar.witness(a,b)
            if a==b:need(w is None,'false_witness');s['same']+=1
            else:need(w and ar.trace(a,w)!=ar.trace(b,w),'witness_invalid');s['distinct']+=1;witnesses.append(dict(context=ctx,a=list(x),b=list(y),word=list(w)))
        stats[ctx]={'root_classes':len(set(ids.values())),'dag_nodes':sizes[ctx],'pairs':dict(s)}
    need(stats['A']['root_classes']==20,'r26_class_count')
    for x,y in combinations(keys,2):
        a,b,c,d=[roots[k][x]==roots[k][y] for k in ALPH]
        need((not b or a) and (not c or a) and (not d or b and c),'refinement')
        if b and c:
            glue['locally_equal']+=1
            if d:glue['globally_equal']+=1
            else:
                w=arenas['D'].witness(roots['D'][x],roots['D'][y]);need(set(w)&set(TIME) and set(w)&set(REL),'mixed_witness_required');glue['mixed_obstructions']+=1;obstructions.append(dict(a=list(x),b=list(y),word=list(w),left=arenas['D'].trace(roots['D'][x],w),right=arenas['D'].trace(roots['D'][y],w)))
        if a and not d:glue['original_equivalence_split']+=1
    open_example=None
    for k,(f,b,pr,payload) in frames.items():
        if f[0]['phase']=='FADE':
            cur=f;trail=[]
            for _ in range(10):
                u,cur=forward('REVIEW_DELAY',cur,b,pr,payload);trail.append(rq.project(u))
                if cur is None:break
            if len(trail)==10 and all(u['status']=='CANDIDATE_TRANSITION' for u in trail):open_example=dict(history=list(k),word=['REVIEW_DELAY']*10,trace=trail);break
    need(open_example is not None and counts['D']['open_frontier']>0,'open_frontier_expected')
    rev=0;closures={k:rq.SharedReader(HERE/'shared',base).ancestors(k) for k in graph}
    for node in graph:
        aff=rq.mi.affected(graph,{node})
        for target in graph:need((target in aff)==(node in closures[target]),'revocation');rev+=1
    sep=None
    for x,y in combinations(keys,2):
        if roots['D'][x]!=roots['D'][y]:continue
        cx=closures[x[0]+':'+str(x[1])];cy=closures[y[0]+':'+str(y[1])]
        if cx-cy:sep=dict(a=list(x),b=list(y),revoked=sorted(cx-cy)[0]);break
    need(sep is not None,'separate_provenance_witness')
    ctx=dict(version='r27_contextual_bounded_response_v1',source_zip=rq.R23,source_sha256=h(Path(__file__).read_bytes()),research_head=rq.HEAD,canonical_head='37ec1b132a134bc220148e51ad8c8b49e5e6d8b0',r26_anchor=R26_ANCHOR,r24_anchor=base,r25_anchor=cp,alphabets={k:list(v) for k,v in ALPH.items()},horizon=HORIZON,rule='hypothetical history-relative templates; DELAY +100; CURRENT selects current receipt if present; no authority; first rejection stops; candidate at horizon is open',authority_granted=False)
    values={'context':ctx}
    for c,ar in arenas.items():
        for i,(d,e) in ar.nodes.items():values['node/'+c+'/'+str(i)]=dict(depth=d,edges={a:[json.loads(o),f] for a,(o,f) in zip(ar.alphabet,e)})
        for (label,n),i in roots[c].items():values['root/'+c+'/'+label+'/'+str(n)]=dict(binding=bindings[label,n],node=i)
    anchor=rq.build_packets(values,HERE/'context_packets');rq.build_shared(HERE/'context_packets',HERE/'context_shared',anchor)
    reader=rq.SharedReader(HERE/'context_shared',anchor)
    for k,v in values.items():need(reader.get(k)==v,'authenticated_value_recovery')
    def query(c,k,word,revoked=(),a=anchor):
        need(c in ALPH and type(word) in (list,tuple) and 1<=len(word)<=HORIZON and all(type(x) is str and x in ALPH[c] for x in word),'outside_context_domain')
        label,n=k;r=rq.SharedReader(HERE/'context_shared',a);s=rq.SharedReader(HERE/'shared',base);need(r.get('context')==ctx,'context_mismatch');m=s.get('history/'+label);need(type(n) is int and 0<=n<=m['count'],'prefix_scope');s.ancestors(label+':'+str(n),revoked)
        root=r.get('root/'+c+'/'+label+'/'+str(n));binding=root['binding'];want=dict(history=label,seq=n,tip=m['tips'][n],basis_sha256=m['basis_sha256'],archive_sha256=m['journal_sha256'],policy=m['policy'],mode=m['mode'],authority_granted=False);need(set(binding)==set(want)|{'template_sha256'} and all(binding[k]==v for k,v in want.items()) and rq.ns['hex64'](binding['template_sha256']),'root_binding');i=root['node'];trace=[]
        for index,sym in enumerate(word):
            node=r.get('node/'+c+'/'+str(i));need(node['depth']==HORIZON-index and set(node['edges'])==set(ALPH[c]),'node_context');u,i=node['edges'][sym];trace.append(u)
            if u['status']=='BLOCKED':need(i is None and u==rq.project(u),'blocked');break
            need(u=={'status':'CANDIDATE_TRANSITION'} and ((i is None)==(index==HORIZON-1)),'candidate_boundary')
        return dict(trace=trace,binding=binding,context=c,execution_authority=False,state_available=False,open_frontier=trace[-1]['status']=='CANDIDATE_TRANSITION' and len(trace)==HORIZON)
    faults=[]
    def expect(typ,fn):
        try:fn()
        except typ:return
        raise ValueError('expected '+typ.__name__)
    def test(name,fn):fn();faults.append(name);print('PASS',name,flush=True)
    k=tuple(open_example['history']);test('horizon_open_not_closed',lambda:need(query('D',k,['REVIEW_DELAY']*6)['open_frontier'],'frontier'));test('long_word_denied',lambda:expect(rq.mi.Conflict,lambda:query('D',k,['REVIEW_DELAY']*7)));test('symbol_outside_context',lambda:expect(rq.mi.Conflict,lambda:query('A',k,['REVIEW_DELAY'])));test('concrete_payload_denied',lambda:expect(rq.mi.Conflict,lambda:query('D',k,[{'op':'REVIEW'}])));test('wrong_anchor_denied',lambda:expect(rq.Conflict,lambda:query('D',k,['FADE'],a=dict(anchor,root='0'*64))));test('revoked_same_class_held',lambda:expect(rq.Held,lambda:query('D',tuple(sep['a']),['FADE'],[sep['revoked']])));test('unrelated_revocation_preserves',lambda:need(query('D',tuple(sep['b']),['FADE'],[sep['revoked']])==query('D',tuple(sep['b']),['FADE']),'unrelated'))
    def edit(key,change,fn):
        p=rq.packet_path(HERE/'context_shared',key);raw=p.read_bytes()
        try:
            v=change(raw)
            if v is None:p.unlink()
            else:p.write_bytes(v)
            fn()
        finally:p.write_bytes(raw)
    test('missing_node_no_data',lambda:edit('node/D/'+str(roots['D'][k]),lambda _:None,lambda:expect(rq.Missing,lambda:query('D',k,['FADE']))));test('tampered_node_rejected',lambda:edit('node/D/'+str(roots['D'][k]),lambda raw:seal(dict(json.loads(raw),value={})),lambda:expect(rq.Conflict,lambda:query('D',k,['FADE']))));test('no_authority',lambda:need(not query('D',k,['FADE'])['execution_authority'] and not query('D',k,['FADE'])['state_available'],'authority'));test('source_unchanged',lambda:need(h(rq.ZPATH.read_bytes())==rq.R23,'source_mutation'))
    qn=0
    for c,ar in arenas.items():
        for k,i in roots[c].items():
            word=list(ar.alphabet[:1]);need(query(c,k,word)['trace']==ar.trace(i,word),'query_trace');qn+=1
    result=dict(status='LOCAL_CONTEXTUAL_BOUNDED_TRANSPORT_CHECK_PASSED',context=ctx,anchor=anchor,common=dict(common),baseline=dict(baseline),counts={c:dict(v) for c,v in counts.items()},classes=stats,restriction=checks,naturality=dict(nc),local_to_global=dict(glue),mixed_obstructions=obstructions,open_example=open_example,revocation_pairs=rev,separate_provenance=sep,query_comparisons=qn,authenticated_values=len(values),fault_tests=faults,production_authority=False,canonical_writeback=False,independent_ci=False,lean_executed=False,elapsed_s=perf_counter()-t)
    (HERE/'context_result.json').write_bytes(seal(result)+b'\n');(HERE/'context_image.json').write_bytes(seal(values)+b'\n');(HERE/'context_witnesses.jsonl').write_bytes(b''.join(seal(w)+b'\n' for w in witnesses));print(json.dumps(result,indent=2),flush=True)
if __name__=='__main__':main()
