"""Independent exact-output recomputation and structural checks.

The original output bytes were recovered by Sandbox, not all original
authentication stores or tests. This verifies the finite retained data
and re-executes the candidate without granting any current authority.
"""
import json,shutil,sys
from collections import Counter
from functools import lru_cache
from itertools import combinations
from pathlib import Path
from hashlib import sha256
from . import recompute_geometry_v9_r2 as r2
from research.minimal_core.memoryos.inputs import CORE,h,blob,seal,need,expected
PRE=CORE/'evidence/integration/reassembly-v9-r2-recompute'
RECEIPT='6f3b9d7aa698f44a2b2b3404b3a869817b612fd3'
RESULT='3d25bb2420823ae6e1fdda0c10f3ed609e91f1edc82b29a4e43d38b17a66193c'
SOURCE='983afc6a8214cbc136d0e5ce2041408ee925e501'
CANDIDATE='6530edace8ee076cab48c8a09b27212a6d391881'
STATUS='SCOPED_R27_R29_R30_RECOMPUTATION_INDEPENDENT_PASS'
def load(p):return json.loads(Path(p).read_bytes())
def inventory(p):
    return {str(x.relative_to(p)):h(x.read_bytes()) for x in sorted(p.rglob('*')) if x.is_file() and x.name!='receipt.json'}
def verify_prior():
    r2.verify_prior()
    need(blob(Path(r2.__file__))==SOURCE and blob(PRE/'receipt.json')==RECEIPT,'recomputation_source_receipt')
    rec=load(PRE/'receipt.json')
    need(rec['tested_head']==CANDIDATE and rec['run_id']=='47794836038' and rec['normal_optimized_deterministic_equal'] is True,'sandbox_identity')
    need(rec['timing_equality_claimed'] is False and rec['full_integration'] is False and rec['production_authority'] is False,'sandbox_scope')
    actual=inventory(PRE)
    need(actual==rec['files'] and len(actual)==10 and actual['result.json']==RESULT,'sandbox_all_bytes')
    return rec
def canonical(p):
    b=Path(p).read_bytes();v=json.loads(b)
    need(seal(v)+b'\n'==b,'canonical_json:'+str(Path(p).name))
    return v
def lines(p):
    b=Path(p).read_bytes();v=[json.loads(x) for x in b.splitlines()]
    need(b==b''.join(seal(x)+b'\n' for x in v),'canonical_jsonl:'+str(Path(p).name))
    return v

def reconcile(folder):
    result=canonical(folder/'result.json')
    need(result['status']=='SCOPED_R27_R29_R30_EXACT_OUTPUT_RECOMPUTATION_PASS' and result['original_output_matches']==3 and result['total_bytes']==1512795,'output_scope')
    need(all(v is False for k,v in result.items() if k in ('full_integration','production_authority','execution_permission','lean_executed') or (k.startswith('original_') and k!='original_output_matches')),'unresolved_scope')
    for x in result['outputs']:
        n=x['stage'];name,size,pin,oid=r2.EXPECTED[n];p=folder/name
        need(x==dict(stage=n,path=name,bytes=size,sha256=pin,blob=oid,exact_original_bytes=True,full_original_run=False),'original_output_row')
        need(p.stat().st_size==size and h(p.read_bytes())==pin and blob(p)==oid,'original_output_bytes')
    ctx=canonical(folder/'context_image.json')
    need((folder/'context_image.json').read_bytes()==(folder/'r27-first-candidate.json').read_bytes(),'first_candidate_exact')
    attempts=canonical(folder/'r27-attempts.json')
    need(attempts==[dict(bytes=580555,exact=True,history_order='sorted',sha256=r2.EXPECTED[27][2],template_encoding='payload_object')],'observed_hypothesis')
    old27=r2.read(r2.pinned('r27_local/context_result.json'))
    alph=ctx['context']['alphabets'];need(ctx['context']==old27['context'] and len(ctx)==742,'context_metadata')
    graphpath=r2.MEM/'data/r23/provenance-image.json'
    need(h(graphpath.read_bytes())==expected()['provenance-image.json'],'graph_source')
    graph=canonical(graphpath);need(len(graph)==99,'graph_domain')
    keys=sorted((k.rsplit(':',1)[0],int(k.rsplit(':',1)[1])) for k in graph)
    roots={};nodes={};stats={}
    for c in alph:
        prefix='node/'+c+'/';ar={int(k[len(prefix):]):v for k,v in ctx.items() if k.startswith(prefix)}
        need(set(ar)==set(range(len(ar))) and len(ar)==old27['classes'][c]['dag_nodes'],'node_inventory')
        for i,n in ar.items():
            d=n['depth'];need(set(n)=={'depth','edges'} and type(d) is int and 1<=d<=6 and set(n['edges'])==set(alph[c]),'node_schema')
            for op,(u,j) in n['edges'].items():
                if u['status']=='BLOCKED':need(set(u)=={'status','reason'} and type(u['reason']) is str and j is None,'blocked_terminal')
                else:
                    need(u=={'status':'CANDIDATE_TRANSITION'},'candidate_projection')
                    need(j is None if d==1 else type(j) is int and j in ar and ar[j]['depth']==d-1,'open_frontier_or_child')
        rt={}
        for label,n in keys:
            x=ctx['root/'+c+'/'+label+'/'+str(n)]
            need(set(x)=={'binding','node'} and ar[x['node']]['depth']==6,'root_depth')
            b=x['binding'];need(b['history']==label and b['seq']==n and b['authority_granted'] is False,'root_binding')
            need(b==ctx['root/A/'+label+'/'+str(n)]['binding'],'cross_context_origin')
            rt[label,n]=x['node']
        need(len(rt)==99 and sum(k.startswith('root/'+c+'/') for k in ctx)==99,'root_inventory')
        reached=set()
        def visit(i):
            if i in reached:return
            reached.add(i)
            for _,j in ar[i]['edges'].values():
                if j is not None:visit(j)
        for i in rt.values():visit(i)
        need(reached==set(ar),'reachable_node_inventory')
        roots[c]=rt;nodes[c]=ar
    witnesses=lines(folder/'context_witnesses_recomputed.jsonl')
    actual={}
    for w in witnesses:
        k=(w['context'],tuple(w['a']),tuple(w['b']))
        need(k not in actual and len(w['word'])>0,'witness_inventory')
        actual[k]=tuple(w['word'])
    @lru_cache(None)
    def shortest(c,i,j):
        if i==j:return None
        a,b=nodes[c][i],nodes[c][j]
        need(a['depth']==b['depth'],'witness_depth')
        for op in alph[c]:
            u,_=a['edges'][op];v,_=b['edges'][op]
            if u!=v:return (op,)
        ws=[]
        for op in alph[c]:
            _,x=a['edges'][op];_,y=b['edges'][op]
            if x!=y:
                need(x is not None and y is not None,'witness_child')
                w=shortest(c,x,y);need(w is not None,'distinguishing_child')
                ws.append((op,)+w)
        need(ws,'nonminimal_arena')
        return min(ws,key=lambda w:(len(w),w))
    def trace(c,i,word):
        result=[]
        for op in word:
            need(i is not None and op in alph[c],'word_domain')
            u,i=nodes[c][i]['edges'][op];result.append(u)
            if u['status']=='BLOCKED':break
        return result
    consumed=set()
    for c in alph:
        pairs=Counter()
        for a,b in combinations(keys,2):
            x,y=roots[c][a],roots[c][b];k=(c,a,b);w=shortest(c,x,y)
            if w is None:need(k not in actual,'false_witness');pairs['same']+=1
            else:
                need(actual.get(k)==w and trace(c,x,w)!=trace(c,y,w),'shortest_witness')
                consumed.add(k);pairs['distinct']+=1
        stats[c]=dict(root_classes=len(set(roots[c].values())),dag_nodes=len(nodes[c]),pairs=dict(pairs))
    need(consumed==set(actual) and len(actual)==18348 and stats==old27['classes'],'all_distinguishing_witnesses')
    # Independently enumerate every five-step successful word from the
    # saved D DAG, and bind each archived window to exact prefix tips.
    segments=lines(folder/'r29_segments.jsonl')
    historical=[x for x in segments if x['kind']=='archived_signed_replay']
    candidate=[x for x in segments if x['kind']=='hypothetical']
    need(segments==historical+candidate and len(historical)==64 and len(candidate)==856,'segment_partition')
    def root_binding(label,n):return ctx['root/D/'+label+'/'+str(n)]['binding']
    windows=[(label,n,n+5) for label,n in keys if (label,n+5) in roots['D']]
    need([(x['history'],x['start'],x['end']) for x in historical]==windows,'all_historical_windows')
    for x in historical:
        label,n,e=x['history'],x['start'],x['end'];effect=x['effect']
        a,b=root_binding(label,n),root_binding(label,e)
        scope=h(seal(dict(kind='archived_read_only',history=label,archive=a['archive_sha256'],basis=a['basis_sha256'],policy=a['policy'],mode=a['mode'])))
        need(x['scope']==effect['src']['scope']==effect['dst']['scope']==scope,'historical_scope')
        need(effect['src']['index']==n and effect['dst']['index']==e and effect['src']['tip']==a['tip'] and effect['dst']['tip']==b['tip'],'historical_endpoints')
        need(effect['ordered_word']==[root_binding(label,j)['tip'] for j in range(n+1,e+1)] and h(seal(effect))==x['effect_sha256'],'historical_word')
    all_words=[]
    def traverse(i,w):
        for op in alph['D']:
            u,j=nodes['D'][i]['edges'][op]
            if u['status']=='BLOCKED':continue
            v=w+(op,)
            if len(v)==5:yield v
            else:yield from traverse(j,v)
    for label,n in keys:
        for w in traverse(roots['D'][label,n],()):all_words.append((label,n,w))
    need(all_words==[(x['history'],x['start'],tuple(x['word'])) for x in candidate],'all_hypothetical_words')
    need(all(x['source_tip']==root_binding(x['history'],x['start'])['tip'] for x in candidate),'hypothetical_origin')
    sys.path.insert(0,str(CORE/'r34'))
    import terminal_read
    _,_,k5,g=r2.modules(terminal_read.core)
    atlas=canonical(folder/'shared_atlas.json');aid='66e4c8ba5cc27fb30b231ee67cb5e472c341c7333c7f59e88229f9dd1b0262a7'
    need(set(atlas['objects'])=={aid} and atlas['version']=='r30_shared_atlas_v1','atlas_schema')
    item=atlas['objects'][aid]
    need(h(seal(item))==aid and len(item['sections'])==93 and len(item['roots'])==9,'inner_atlas')
    need(len(atlas['bindings'])==len(segments)==920,'binding_inventory')
    @lru_cache(None)
    def anc(node,stack=()):
        need(node in graph and node not in stack,'graph_cycle')
        return frozenset([node]).union(*(anc(x,stack+(node,)) for x in graph[node]))
    closures={k:anc(k) for k in graph}
    from research.minimal_core.r23 import memory_image as mi
    affected={k:mi.affected(graph,{k}) for k in graph}
    expanded=sha256();size=0;rev=0
    for i,(b,x) in enumerate(zip(atlas['bindings'],segments,strict=True)):
        node=x['history']+':'+str(x['end'] if x['kind']=='archived_signed_replay' else x['start'])
        need(x['authority_granted'] is False and g.witness(x['effect_sha256'])==x['route_witness_sha256'],'route_witness')
        want=dict(index=i,record_sha256=h(seal(x)),effect_sha256=x['effect_sha256'],route_witness_sha256=x['route_witness_sha256'],origin=node,atlas_sha256=aid,kind=x['kind'],authority_granted=False)
        need(b==want and node in graph,'record_binding')
        for r in graph:need((node in affected[r])==(r in closures[node]),'revocation_relation');rev+=1
        raw=seal(dict(binding=b,atlas=item))+b'\n';size+=len(raw);expanded.update(raw)
    need(len({b['record_sha256'] for b in atlas['bindings']})==920 and rev==91080,'unique_binding_revocations')
    need(size==9410191 and expanded.hexdigest()=='4a1f08d9ed25e575da5b32c28e3b5998e4f7a2b7331ac3b82096f8c0fd30a485','expanded_original_hash')
    return dict(original_outputs=3,context_values=742,root_bindings=396,shortest_witnesses=18348,historical_windows=64,hypothetical_words=856,record_bindings=920,route_witnesses=920,revocation_pairs=rev,expanded_bytes=size,expanded_sha256=expanded.hexdigest(),original_authentication_and_full_replay=False,authority=False)

def compare(normal,optimized,out):
    rec=verify_prior()
    need(inventory(normal)==inventory(optimized)==rec['files'],'all_independent_bytes')
    relation=reconcile(normal)
    need(reconcile(optimized)==reconcile(PRE)==relation,'independent_relational_checks')
    need(not out.exists(),'independent_evidence_exists')
    shutil.copytree(normal,out)
    r2.write(out/'structural-reconciliation.json',relation)
    summary=dict(status=STATUS,sandbox_head=CANDIDATE,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=10,deterministic_files=10,normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=RESULT,**relation,original_r24_r25_authentication=False,original_r26_full_replay=False,original_R27_merkle=False,original_R29_full_replay=False,original_R30_full_replay=False,original_R31_full_replay=False,original_R33_R1_recovered=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False)
    (out/'independent-comparison.json').write_text(json.dumps(summary,sort_keys=True,indent=2)+'\n')
    print(json.dumps(summary,sort_keys=True))
if __name__=='__main__':
    if sys.argv[1]=='verify':print('PASS all 10 recomputation evidence hashes and retained predecessor pins',verify_prior()['tested_head'])
    elif sys.argv[1]=='compare':compare(*map(Path,sys.argv[2:]))
    else:raise ValueError('unknown_command')
