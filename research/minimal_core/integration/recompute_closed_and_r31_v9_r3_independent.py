"""Independent v9 R3 partial R26 and R31 reconstructed original result replay.
Check actual retained bytes, explicit missing context, all witnesses,
view decoding, and native/adapter receipt relationships. No authority.
"""
import json,shutil,sys
from collections import Counter
from functools import lru_cache
from itertools import combinations,product
from pathlib import Path
from . import recompute_closed_and_r31_v9_r3 as r3
from research.minimal_core.memoryos.inputs import CORE,h,blob,seal,need,expected
PRE=CORE/'evidence/integration/reassembly-v9-r3-closed-and-r31'
SOURCE='66e66ff5df284f4f97a3a09fd04901ea4f26e384'
RECEIPT='0a101ca7beaf85e5d48bf66b931897f4ef063749'
RESULT='023e72e6baaaa599181c6f06ad05defcce065f261ab1a1d612e3565129f34436'
CANDIDATE='0eaca0861f87b6732c225227b4c986709c4f4036'
STATUS='SCOPED_REASSEMBLY_V9_R3_INDEPENDENT_PASS'
def read(p):return json.loads(Path(p).read_bytes())
def canonical(p):
    b=Path(p).read_bytes();v=json.loads(b);need(seal(v)+b'\n'==b,'canonical:'+str(p.name));return v
def lines(p):
    b=Path(p).read_bytes();v=[json.loads(x) for x in b.splitlines()];need(b==b''.join(seal(x)+b'\n' for x in v),'jsonl:'+str(p.name));return v
def inventory(p):
    return {str(x.relative_to(p)):h(x.read_bytes()) for x in sorted(p.rglob('*')) if x.is_file() and x.name!='receipt.json'}
def verify_prior():
    r3.verify_prior()
    need(blob(Path(r3.__file__))==SOURCE and blob(PRE/'receipt.json')==RECEIPT,'candidate_receipt')
    rec=read(PRE/'receipt.json')
    need(rec['tested_head']==CANDIDATE and rec['run_id']=='47797514249' and rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False,'sandbox_identity')
    actual=inventory(PRE);need(actual==rec['files'] and len(actual)==65 and actual['result.json']==RESULT,'sandbox_bytes')
    return rec
def check26(folder):
    d=folder/'r26';res=canonical(d/'result.json');missing=canonical(d/'missing-context.json')
    p=d/'r26_131_values_candidate.json';partial=canonical(p);exact=canonical(d/'exact-response-dag.json')
    need(len(partial)==131 and len(p.read_bytes())==76265 and h(p.read_bytes())==r3.R26_PARTIAL and blob(p)=='4bf47173378af5e52be719317b11afbf8cf352d0','partial_identity')
    need('context' not in partial and missing['status']=='NO_DATA' and missing['expected_full_sha256']==r3.R26_ORIGINAL and missing['expected_full_bytes']==77839 and missing['original_context_count']==1,'missing_original_retained')
    need(res['values']==131 and res['expected_original_values']==132 and all(res[k] is False for k in ('original_bytes_match','original_context_recovered','original_merkle_recovered','original_R2_regression_executed','original_fault_suite_executed','authority')),'partial_scope')
    ctx=read(r3.PRE/'context_image.json');ops=ctx['context']['alphabets']['A']
    roots={k[len('root/'):]:v for k,v in partial.items() if k.startswith('root/')}
    nodes={'decision':{int(k[len('decision/'):]):v for k,v in partial.items() if k.startswith('decision/')},'exact':{int(k):v for k,v in exact['nodes'].items()}}
    need(len(roots)==99 and len(nodes['decision'])==32 and len(nodes['exact'])==183 and exact['authority'] is False,'dag_inventory')
    ids={'decision':{k:v['class'] for k,v in roots.items()},'exact':{k:v['exact_class'] for k,v in roots.items()}}
    need(ids['exact']==exact['root_classes'],'exact_root_identity')
    for mode,ar in nodes.items():
        need(set(ar)==set(range(len(ar))),'node_ids')
        for i,n in ar.items():
            need(set(n)=={'edges'} and set(n['edges'])==set(ops),'node_schema')
            for u,j in n['edges'].values():
                if u['status']=='BLOCKED':need(set(u)=={'status','reason'} and j is None,'closed_terminal')
                else:need(u['status']=='CANDIDATE_TRANSITION' and set(u)==({'status','state'} if mode=='exact' else {'status'}) and type(j) is int and 0<=j<i,'closed_child')
    keys=sorted(roots,key=lambda k:(k.rsplit('/',1)[0],int(k.rsplit('/',1)[1])))
    def pairkey(k):
        a,b=k.rsplit('/',1);return (a,int(b))
    witnesses=lines(d/'closed_witnesses_recomputed.jsonl')
    seen={}
    for w in witnesses:
        k=w['projection'],tuple(w['a']),tuple(w['b']);need(k not in seen,'duplicate_witness');seen[k]=tuple(w['word'])
    @lru_cache(None)
    def shortest(mode,i,j):
        if i==j:return None
        a,b=nodes[mode][i]['edges'],nodes[mode][j]['edges']
        for op in ops:
            if a[op][0]!=b[op][0]:return (op,)
        ws=[]
        for op in ops:
            x,y=a[op][1],b[op][1]
            if x!=y:
                need(x is not None and y is not None,'witness_child')
                w=shortest(mode,x,y);need(w is not None,'child_witness');ws.append((op,)+w)
        need(ws,'nonminimal_dag');return min(ws,key=lambda w:(len(w),w))
    def trace(ar,i,word):
        out=[]
        for op in word:
            u,i=ar[i]['edges'][op];out.append(u)
            if u['status']=='BLOCKED':break
        return out
    used=set();stats={}
    for mode,ar in nodes.items():
        counts=Counter()
        for a,b in combinations(keys,2):
            x,y=ids[mode][a],ids[mode][b];k=mode,pairkey(a),pairkey(b);w=shortest(mode,x,y)
            if w is None:need(k not in seen,'false_witness');counts['same']+=1
            else:
                need(seen.get(k)==w and trace(ar,x,w)!=trace(ar,y,w),'distinct_witness');used.add(k);counts['distinct']+=1
        stats[mode]=dict(count=len(set(ids[mode].values())),pairs=dict(counts))
    need(used==set(seen) and len(used)==9249 and stats==res['classes'],'all_witnesses')
    bounded={int(k[len('node/A/'):]):v for k,v in ctx.items() if k.startswith('node/A/')}
    c=Counter();reachable={k:set() for k in nodes}
    def compare(i,j,k,depth=1):
        reachable['exact'].add(i);reachable['decision'].add(j)
        for op in ops:
            x,a=nodes['exact'][i]['edges'][op];y,b=nodes['decision'][j]['edges'][op];z,e=bounded[k]['edges'][op]
            need(y==z==({'status':'CANDIDATE_TRANSITION'} if x['status']=='CANDIDATE_TRANSITION' else x) and (a is None)==(b is None)==(e is None),'response_relation')
            c['edges']+=1;c['depth_'+str(depth)]+=1
            if a is not None:c['candidate_edges']+=1;compare(a,b,e,depth+1)
            else:c['blocked_edges']+=1
    words=0
    for k in keys:
        r=ctx['root/A/'+k];need(roots[k]['binding']==r['binding'],'context_binding')
        compare(ids['exact'][k],ids['decision'][k],r['node'])
        for depth in range(1,4):
            for w in product(ops,repeat=depth):
                need(trace(nodes['decision'],ids['decision'][k],w)==trace(bounded,r['node'],w),'bounded_short_word');words+=1
    need(dict(c)==res['counts'] and c['edges']==4626 and words==81081 and all(reachable[m]==set(ar) for m,ar in nodes.items()),'response_coverage')
    return dict(partial_values=131,missing_original_values=1,exact_nodes=183,decision_nodes=32,distinct_witnesses=9249,response_edges=4626,new_R27_short_word_comparisons=81081,original_context_recovered=False,original_merkle_recovered=False)
def tupleize(x):return tuple(map(tupleize,x)) if type(x) is list else x
def check31(folder):
    d=folder/'r31';res=canonical(d/'result.json');a=canonical(d/'r1/r31_result.json');b=canonical(d/'r2/r31_r2_result.json')
    need(h((d/'r1/r31_result.json').read_bytes())==r3.R31_ORIGINAL_R1 and (d/'r2/r31_r2_result.json').read_bytes()==(r3.REC/'r31_local/normal_r2/r31_r2_result.json').read_bytes(),'original_R31_results')
    need(res['r1_exact_original_result'] is True and res['r2_exact_original_result'] is True and res['all_920_bindings'] is True and res['r1_counts']==a['counts'] and res['r2_counts']==b['counts'],'result_binding')
    need(all(res[k] is False for k in ('original_upstream_authentication_restored','original_R30_gauge_fragment_replayed','original_full_run_certified','authority')),'R31_scope')
    native=canonical(d/'r1/native_receipts.json');need(len(native)==2,'native_count')
    for x in native:
        need(h(seal({k:v for k,v in x.items() if k!='receipt_digest'}))==x['receipt_digest'],'native_digest')
        need(x['authority_widening_performed'] is False and x['host_state_write_performed'] is False,'native_authority')
    sup=a['native_calibration']['receipt'];need(h(seal({k:v for k,v in sup.items() if k!='receipt_digest'}))==sup['receipt_digest'],'native_supervisor_digest')
    need(native[0]['final_state_digest']==native[1]['source_state_digest'] and native[-1]['status']=='SELF_ORGANIZATION_NO_CHANGE','native_calibration_chain')
    for path,n,rollback in ((d/'r1/cycle_receipts.jsonl',12,True),(d/'r2/r31_r2_cycles.jsonl',11,False)):
        cycles=lines(path);need(len(cycles)==n,'cycle_count')
        for x in cycles:
            need(h(seal({k:v for k,v in x.items() if k!='receipt_sha256'}))==x['receipt_sha256'],'adapter_digest')
            need(all(x[k] is False for k in ('authority_granted','host_state_write','writeback')),'adapter_authority')
            if x['status']=='ADOPTED':need(x['final_revision']==x['source_revision']+1 and x['reobservation']['gate']['ok'] is True,'adoption_gate')
            else:need(x['final_digest']==x['source_digest'] and x['final_revision']==x['source_revision'],'nonadoption')
        main=cycles[:-1] if rollback else cycles
        need(all(x['final_digest']==y['source_digest'] for x,y in zip(main,main[1:])) and Counter(x['status'] for x in main)==Counter(ADOPTED=7,NO_CHANGE=4),'stage_chain')
        if rollback:
            q=cycles[-1];need(q['status']=='ROLLED_BACK' and q['source_restored'] is True and q['reobservation']['gate']['ok'] is False and q['reobservation']['mode']=='exact','rollback_gate')
    atlas=read(r3.PRE/'shared_atlas.json');aid=next(iter(atlas['objects']));item=atlas['objects'][aid]
    need(h(seal(item))==aid and len(item['sections'])==93,'restored_atlas')
    # Re-evaluate the finite sensor values from the exact word carrier.
    I=(0,1,2);A=(1,0,2);B=(0,2,1);assignment=[I]*21;i,j=item['sensor_edge_tags'];assignment[i]=A;assignment[j]=B
    rows={}
    for label,section in item['sections'].items():
        word=tuple(section['exact_edge_word']);abel=[0]*21;p=I
        for x in word:
            abel[abs(x)-1]+=1 if x>0 else -1
            q=assignment[abs(x)-1];q=q if x>0 else tuple(q.index(k) for k in range(3))
            p=tuple(p[q[k]] for k in range(3))
        rows[label]=dict(abelian=tuple(abel),duplicate_permutation=p,permutation=p,trace=sum(k==x for k,x in enumerate(p)),word=word)
    coarse=('abelian','duplicate_permutation','permutation','trace');modes={'coarse':coarse,'exact':('word',)}
    need(len({tuple(v[k] for k in coarse) for v in rows.values()})==74 and len({v['word'] for v in rows.values()})==76,'sensor_classes')
    need(all(rows['pair/0/0'][s]==rows['commutator_cube'][s] for s in coarse) and rows['pair/0/0']['word']!=rows['commutator_cube']['word'],'invisible_obstruction')
    views=d/'r2/views';readouts=0;valid=[]
    for mode,domain in modes.items():
        for report in b['audit'][mode]:
            active=report['active'];tab={};feasible=True
            for row in rows.values():
                key=tuple(row[s] for s in active);val=tuple(row[s] for s in domain)
                if key in tab and tab[key]!=val:feasible=False;break
                tab[key]=val
            need(feasible==(report['status']=='PASS'),'view_feasibility')
            if not feasible:continue
            folder=views/report['name'];m=canonical(folder/'manifest.json')
            need(h((folder/'manifest.json').read_bytes())==report['manifest_sha256'] and m['source_atlas_sha256']==aid and m['source_r1_sha256']==r3.R31_ORIGINAL_R1 and m['mode']==mode and m['active']==active and tuple(m['target'])==domain and m['labels']==sorted(rows) and m['authority_granted'] is False and m['writeback'] is False,'view_manifest')
            need(set(m['files'])=={s+'.json' for s in active}|{'decoder.json'} and {p.name for p in folder.iterdir()}==set(m['files'])|{'manifest.json'},'view_inventory')
            data={}
            for k,pin in m['files'].items():
                need(h((folder/k).read_bytes())==pin,'view_file_pin');data[k]=canonical(folder/k)
            dec=data['decoder.json'];classes={};n=0
            for index,label in enumerate(m['labels']):
                vals={s:tupleize(data[s+'.json'][index]) for s in active}
                key=tuple(vals[s] for s in active);c=classes.setdefault(key,len(classes))
                vals.update({s:tupleize(xs[c]) for s,xs in dec['stored'].items()})
                for s,t in dec['aliases'].items():vals[s]=vals[t]
                need(set(vals)==set(domain) and tuple(vals[s] for s in domain)==tuple(rows[label][s] for s in domain),'decoded_exact_output');n+=1
            need(n==93 and len(classes)==dec['class_count']==report['classes'] and sum(p.stat().st_size for p in folder.iterdir())==report['total_bytes'],'view_accounting')
            valid.append(report['name']);readouts+=n
    need(set(valid)=={p.name for p in views.iterdir()} and len(valid)==8 and readouts==744,'all_eight_views')
    need(b['best']['coarse']['total_bytes']==6955 and b['best']['exact']['total_bytes']==4068,'best_view_bytes')
    need(res['rollback']==a['rollback'] and res['sequence']==b['sequence'],'result_stage_binding')
    return dict(original_results=2,native_calibration_receipts=2,adapter_cycle_receipts=23,valid_views=8,decoded_rows=744,coarse_classes=74,exact_classes=76,coarse_view_bytes=6955,exact_view_bytes=4068,binding_count=920,r1_revocation_relation_checks=182160,r2_revocation_guards=182160,original_upstream_authentication_restored=False)
def reconcile(folder):
    res=canonical(folder/'result.json');need(res['status']=='SCOPED_REASSEMBLY_V9_R3_CLOSED_RESPONSE_AND_R31_PASS' and res['r26']==read(folder/'r26/result.json') and res['r31']==read(folder/'r31/result.json'),'result_identity')
    need(all(v is False for k,v in res.items() if k.startswith('original_') or k in ('full_integration','production_authority','execution_permission','lean_executed')),'global_boundary')
    return dict(r26=check26(folder),r31=check31(folder),full_integration=False,authority=False)
def compare(normal,optimized,out):
    rec=verify_prior();need(inventory(normal)==inventory(optimized)==rec['files'],'independent_all_bytes')
    relation=reconcile(normal);need(reconcile(optimized)==reconcile(PRE)==relation,'independent_structural_recheck')
    need(not out.exists(),'evidence_exists');shutil.copytree(normal,out)
    r3.write(out/'structural-reconciliation.json',relation)
    summary=dict(status=STATUS,sandbox_head=CANDIDATE,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=65,deterministic_files=65,normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=RESULT,r26=relation['r26'],r31=relation['r31'],full_integration=False,original_r24_r25_authentication=False,original_r26_full_replay=False,original_r31_full_replay=False,production_authority=False,execution_permission=False,lean_executed=False)
    (out/'independent-comparison.json').write_text(json.dumps(summary,sort_keys=True,indent=2)+'\n')
    print(json.dumps(summary,sort_keys=True))
if __name__=='__main__':
    if sys.argv[1]=='verify':print('PASS all 65 v9 R3 evidence hashes and retained R2 inputs',verify_prior()['tested_head'])
    elif sys.argv[1]=='compare':compare(*map(Path,sys.argv[2:]))
    else:raise ValueError('unknown_command')
