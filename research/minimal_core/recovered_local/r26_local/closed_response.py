"""R26 R3: exhaust the actual history-relative symbolic response trees.
A finite safety cap is a HOLD guard, not a truncation rule. Only blocked
edges terminate the tree; every candidate edge requires a certified child.
No live authority or arbitrary concrete intervention is supported.
"""
import response_quotient as rq
from itertools import combinations,product
from collections import Counter
from pathlib import Path
from time import perf_counter
import copy,json
seal=rq.seal;h=rq.h;need=rq.require;OPS=rq.OPS;HERE=rq.HERE
CAP=8
R2_SOURCE='2ec3d71ab9fca0ce63efd0ae600bf94f96f9436d61ec5acb57b6f86e14597ffb'
R2_ANCHOR={'count':164,'depth':8,'root':'29dd0fd05d1c91f2875942db97d49d2ed2184cf38ed0f4835ae70772180aa671'}

class ClosedDAG:
    def __init__(self):self.nodes={};self.ids={}
    def intern(self,edges):
        k=tuple(edges)
        for o,c in k:
            need((json.loads(o)['status']=='BLOCKED')==(c is None),'incomplete_branch');need(c is None or c in self.nodes,'missing_child')
        if k not in self.ids:
            i=len(self.nodes);self.ids[k]=i;self.nodes[i]=k
        return self.ids[k]
    def trace(self,i,word):
        out=[]
        for op in word:
            raw,i=self.nodes[i][OPS.index(op)];out.append(raw)
            if json.loads(raw)['status']=='BLOCKED':break
        return out
    def witness(self,a,b):
        if a==b:return None
        ea,eb=self.nodes[a],self.nodes[b]
        for op,(u,_),(v,_) in zip(OPS,ea,eb):
            if u!=v:return (op,)
        ws=[]
        for op,(_,x),(_,y) in zip(OPS,ea,eb):
            if x!=y:
                need(x is not None and y is not None,'invalid_child_difference');w=self.witness(x,y);need(w is not None,'no_child_witness');ws.append((op,)+w)
        need(bool(ws),'nonminimal_node');return min(ws,key=lambda w:(len(w),w))
    def longest(self,i):
        return max(((op,)+(() if c is None else self.longest(c)) for op,(_,c) in zip(OPS,self.nodes[i])),key=len)


def close(x,y,b,pr,payload,exact,decision,count,remaining,depth=1):
    need(x==y,'context_diff');a,tip,last=x;c,tip2,last2=y;E=[];D=[]
    for op in OPS:
        p=rq.make_probe(payload[op],tip,last);q=rq.make_probe(payload[op],tip2,last2)
        u=rq.response(a,p,b,pr,last+1);v=rq.response(c,q,b,pr,last2+1);need(u==v,'native_response_diff');count['edges']+=1;count['depth_'+str(depth)]+=1
        ec=dc=None
        if u['status']=='CANDIDATE_TRANSITION':
            count['candidate_edges']+=1
            if remaining<=1:raise rq.Held('open_frontier_cap')
            ec,dc=close((u['state'],h(seal(p)),last+1),(v['state'],h(seal(q)),last2+1),b,pr,payload,exact,decision,count,remaining-1,depth+1)
        else:count['blocked_edges']+=1
        E.append((seal(u),ec));D.append((seal(rq.project(u)),dc))
    return exact.intern(E),decision.intern(D)


def context(base,cp):
    return dict(version='r26_closed_symbolic_decision_v1',base=rq.context(base,cp),prior_candidate_anchor=R2_ANCHOR,closure_source_sha256=h(Path(__file__).read_bytes()),safety_cap=CAP,rule='all candidate edges have a verified continuation; all terminal edges are BLOCKED; fixed history-relative symbolic alphabet only',authority_granted=False)

class ClosedSession:
    def __init__(self,label,n,base,cp,anchor,revoked=()):
        self.reader=rq.SharedReader(HERE/'closed_shared',anchor);self.source=rq.SharedReader(HERE/'shared',base)
        need(self.reader.get('context')==context(base,cp),'closed_context');m=self.source.get('history/'+label);need(type(n) is int and 0<=n<=m['count'],'prefix_scope');self.source.ancestors(label+':'+str(n),revoked)
        self.root=self.reader.get('root/'+label+'/'+str(n));x=self.root['binding'];want=dict(history=label,seq=n,tip=m['tips'][n],basis_sha256=m['basis_sha256'],archive_sha256=m['journal_sha256'],policy=m['policy'],mode=m['mode'],authority_granted=False)
        need(set(self.root)=={'binding','class','exact_class'} and set(x)==set(want)|{'template_sha256'} and all(x[k]==v for k,v in want.items()) and rq.ns['hex64'](x['template_sha256']),'root_binding')
    def edges(self,i):
        need(type(i) is int and i>=0,'node_id');p=self.reader.get('decision/'+str(i));need(set(p)=={'edges'} and set(p['edges'])==set(OPS),'node_schema')
        for u,c in p['edges'].values():
            if u.get('status')=='BLOCKED':need(u==rq.project(u) and c is None,'blocked_edge')
            else:need(u=={'status':'CANDIDATE_TRANSITION'} and type(c) is int and 0<=c<i,'candidate_child')
        return p['edges']
    def query(self,word):
        need(type(word) in (list,tuple) and len(word)>0 and all(type(op) is str and op in OPS for op in word),'outside_symbolic_domain');i=self.root['class'];trace=[]
        for op in word:
            u,i=self.edges(i)[op];trace.append(u)
            if u['status']=='BLOCKED':break
        return dict(status='READ_ONLY_PROBE_RESULT',trace=trace,remaining_not_evaluated=len(word)-len(trace),binding=copy.deepcopy(self.root['binding']),execution_authority=False,state_available=False,revocation_scope='caller_supplied_snapshot')


def compare_closed(session,e,i,exact,count,depth=1):
    edges=session.edges(i)
    for op,(raw,c) in zip(OPS,exact.nodes[e]):
        got,j=edges[op];want=rq.project(json.loads(raw));need(got==want and (c is None)==(j is None),'cache_edge_difference');count['cache_edge_pairs']+=1
        if c is not None:compare_closed(session,c,j,exact,count,depth+1)


def main():
    need(h((HERE/'response_quotient.py').read_bytes())==R2_SOURCE,'r2_source');need(h(rq.ZPATH.read_bytes())==rq.R23,'zip');z=rq.zipfile.ZipFile(rq.ZPATH);need(z.testzip() is None and set(z.namelist())==set(rq.MEMBERS) and all(h(z.read(k))==v for k,v in rq.MEMBERS.items()),'members')
    base=rq.R24_PIN;cp,records,direct,ev,graph,_=rq.build_checkpoints(z,base);need(cp==rq.CP_PIN,'checkpoint_root')
    r2=json.loads((HERE/'r26_result.json').read_bytes());need(r2['decision_anchor']==R2_ANCHOR,'prior_anchor');need(h((HERE/'r26_decision_image.json').read_bytes())=='226170ea8a23561ae35bfec0bd872764a0784f3e84e4543632d1acadca5ff3a8','prior_image')
    E=ClosedDAG();D=ClosedDAG();roots={};pairs={};count=Counter();t0=perf_counter();templates={}
    for label,(b,rr,m,pr) in records.items():
        payload={op:next(x['body'] for x in rr if x['body']['op']==op) for op in OPS};templates[label]=payload
        for n in range(len(rr)+1):
            old=direct[label,n];q,_,b2,pr2=rq.activate(label,n,base,cp);need(q[:3]==old[:3] and q[3]==set(old[3]) and b==b2 and pr==pr2,'r25_context');e,d=close(old[:3],q[:3],b,pr,payload,E,D,count,CAP);pairs[label,n]=(e,d);roots['root/'+label+'/'+str(n)]=dict(binding=rq.root_binding(label,n,m,payload),**{'class':d,'exact_class':e})
        print('PASS complete response closure',label,flush=True)
    need(len(pairs)==99 and count['edges']==9*(len(pairs)+count['candidate_edges']),'tree_coverage');longest=max(((k,D.longest(d)) for k,(e,d) in pairs.items()),key=lambda x:len(x[1]));maxdepth=len(longest[1]);need(maxdepth<CAP,'frontier_bound');need(count['edges']==4626,'horizon_reconciliation')
    witnesses=[];classes={}
    for ix,(name,dag) in enumerate([('exact',E),('decision',D)]):
        n=Counter();ids={k:v[ix] for k,v in pairs.items()}
        for a,b in combinations(sorted(pairs),2):
            x,y=ids[a],ids[b];w=dag.witness(x,y)
            if x==y:need(w is None,'same_class_witness');n['same']+=1
            else:need(w and dag.trace(x,w)!=dag.trace(y,w),'invalid_witness');n['distinct']+=1;witnesses.append(dict(projection=name,a=list(a),b=list(b),word=list(w)))
        need(n['same']+n['distinct']==4851,'pair_coverage');classes[name]=dict(count=len(set(ids.values())),pairs=dict(n))
    need(classes['exact']['count']==55 and classes['decision']['count']==20,'horizon_class_reconciliation')
    values=dict(roots,context=context(base,cp));values.update({'decision/'+str(i):dict(edges={op:[json.loads(o),c] for op,(o,c) in zip(OPS,edges)}) for i,edges in D.nodes.items()});anchor=rq.build_packets(values,HERE/'closed_packets');rq.build_shared(HERE/'closed_packets',HERE/'closed_shared',anchor)
    words=[w for d in range(1,4) for w in product(OPS,repeat=d)]
    for label,n in sorted(pairs):
        a=ClosedSession(label,n,base,cp,anchor);b=rq.Session(label,n,base,cp,R2_ANCHOR);e,d=pairs[label,n];compare_closed(a,e,d,E,count)
        for word in words:
            got=a.query(word);need(got==b.query(word),'r2_regression');count['r2_regression_words']+=1
        need(not any(k.startswith(('row/','object/','root/')) for k in a.source.read_keys),'historical_payload_read')
    need(count['cache_edge_pairs']==count['edges'] and count['r2_regression_words']==81081,'cache_coverage')
    tests=[]
    def test(name,f):f();tests.append(name);print('PASS',name,flush=True)
    def expect(t,f):
        try:f()
        except t:return
        raise ValueError('missing_'+t.__name__)
    def edit(path,fn,check):
        raw=path.read_bytes()
        try:
            v=fn(raw)
            if v is None:path.unlink()
            else:path.write_bytes(v)
            check()
        finally:path.write_bytes(raw)
    label,n=longest[0];word=longest[1];ss=lambda l=label,i=n,rev=():ClosedSession(l,i,base,cp,anchor,rev)
    got=ss().query(word);need(len(got['trace'])==maxdepth and got['trace'][-1]['status']=='BLOCKED' and all(x['status']=='CANDIDATE_TRANSITION' for x in got['trace'][:-1]),'longest_witness')
    test('arbitrary_length_symbolic_word_stops',lambda:need(ss().query(word+('HARVEST',)*100)['trace']==got['trace'] and ss().query(word+('HARVEST',)*100)['remaining_not_evaluated']==100,'long_word'))
    b,rr,m,pr=records[label];o=direct[label,n][:3]
    test('open_frontier_is_hold_not_success',lambda:expect(rq.Held,lambda:close(o,o,b,pr,templates[label],ClosedDAG(),ClosedDAG(),Counter(),3)))
    test('unknown_symbol_after_stop_rejected',lambda:expect(rq.mi.Conflict,lambda:ss().query(word+('UNKNOWN',))))
    test('concrete_payload_rejected',lambda:expect(rq.mi.Conflict,lambda:ss().query([{'op':'FADE'}])))
    l='r22-first-g4';other='r22-independent-g4';v=ss(l,12).query(['FADE']);w=ss(other,12).query(['FADE']);need(v['trace']==w['trace'] and v['binding']!=w['binding'],'separate_identity')
    test('same_class_different_revocation',lambda:(expect(rq.Held,lambda:ss(l,12,['r22-first-g3:12'])),need(ss(other,12,['r22-first-g3:12']).query(['FADE'])==w,'unrelated_revocation')))
    test('unknown_revocation',lambda:expect(rq.Missing,lambda:ss(l,12,['unknown:0'])))
    p=rq.packet_path(HERE/'closed_shared','decision/'+str(pairs[l,12][1]));test('missing_decision_node',lambda:edit(p,lambda _:None,lambda:expect(rq.Missing,lambda:ss(l,12).query(['FADE']))));test('tampered_decision_node',lambda:edit(p,lambda raw:seal(dict(json.loads(raw),value={})),lambda:expect(rq.Conflict,lambda:ss(l,12).query(['FADE']))))
    test('missing_provenance',lambda:edit(rq.packet_path(HERE/'shared','parent/'+l+':1'),lambda _:None,lambda:expect(rq.Missing,lambda:ss(l,12).query(['FADE']))))
    test('no_historical_payload_needed',lambda:edit(rq.packet_path(HERE/'shared','row/'+l+'/1'),lambda _:None,lambda:need(ss(l,12).query(['FADE'])==v,'old_payload')))
    test('no_state_or_authority',lambda:need(not got['state_available'] and not got['execution_authority'] and all('state' not in x for x in got['trace']),'authority'))
    test('source_retained',lambda:need(h(rq.ZPATH.read_bytes())==rq.R23,'archive_mutation'))
    report=dict(status='LOCAL_CLOSED_SYMBOLIC_DOMAIN_CHECK_PASSED',scope='nine fixed history-relative symbolic payload templates and stop-on-first-rejection only; all reachable tree edges evaluated; not arbitrary payloads, real-linear process tensor or production admission',source_zip=rq.R23,research_head=rq.HEAD,source_sha256=h(Path(__file__).read_bytes()),anchor=anchor,prior_anchor=R2_ANCHOR,counts=dict(count),classes=classes,exact_dag_nodes=len(E.nodes),decision_dag_nodes=len(D.nodes),max_evaluated_depth=maxdepth,longest_example=dict(history=label,seq=n,word=list(word),trace=got['trace']),open_frontiers=0,decision_image_bytes=len(seal(values))+1,authenticated_store_bytes=sum(p.stat().st_size for p in (HERE/'closed_shared').iterdir()),witness_count=len(witnesses),fault_tests=tests,production_authority=False,canonical_writeback=False,independent_ci=False,formal_linear_realization='NO_DATA',elapsed_s=perf_counter()-t0)
    (HERE/'closed_result.json').write_bytes(seal(report)+b'\n');(HERE/'closed_decision_image.json').write_bytes(seal(values)+b'\n');(HERE/'closed_witnesses.jsonl').write_bytes(b''.join(seal(w)+b'\n' for w in witnesses));print(json.dumps(report,indent=2),flush=True)
if __name__=='__main__':main()
