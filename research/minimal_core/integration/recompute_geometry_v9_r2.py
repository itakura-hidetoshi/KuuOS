"""Recompute R27/R29/R30 original outputs from retained ordinary bytes.

The old local recovery probes and response_quotient/checkpoint_relative
implementations were not recovered. Reuse named pure original AST slices,
actual R34/R22 authenticated fixture replay, and explicitly identified
replacement projection/binding hypotheses. Exact output hash is a
comparison oracle, never an authentication or authority grant.
"""
import ast,copy,json,sys,tempfile,types
from collections import Counter
from dataclasses import dataclass,replace
from functools import lru_cache
from hashlib import sha256
from itertools import combinations,product,permutations
from pathlib import Path
from . import verify_reassembly_v9_independent as v9i
from research.minimal_core.memoryos import verify_selective as v1
from research.minimal_core.memoryos.inputs import CORE,HERE as MEM,blob,h,seal,need
REC=CORE/'recovered_local'
CAP=CORE/'recovery_capsules/20261207_restart_v1'
PRE=CORE/'evidence/integration/reassembly-v9-r1-independent'
PINS={
 'r27_local/contextual_transport.py':'b83e7c709f432da1a4e7f77b0efb4b90dcd89bfd',
 'r27_local/context_result.json':'cae539372cc22cd528dae28eebc51ab32e2c6332',
 'r29_local/k5_memory_composition_r3.py':'8cc47d52ec3402255c6fa86d9f7546c98c934798',
 'r29_local/normal_r3/r29_result.json':'364bf0c5635ded2a681fc971d01d05e1b064d336',
 'r30_local/k5_memory_holonomy_r3.py':'4a7d76c5c56bbc0969cafe244b9b49c213dd6703',
 'r30_local/normal_r3/r30_result.json':'0e9bdc9a1c1ba0d6ef141b1e9a0c7b271c73d517',
 'r30_local/normal_r3/obstruction_evidence.json':'303c3f72b11dee066a5b35d3556a54a14d8a7d68',
 'r26_local/closed_response.py':'c525373917cc7ded7c455787cb8edbb74a02c80d',
 'r26_local/closed_result.json':None,
}
EXPECTED={
 27:('context_image.json',580555,'0c96c904ad2a7a0331445f23bc3527c10fa4109ce410fdd3e734eb25a452e7dd','b68934a83ecb2624f6f2a6b400d3c872c6be58cf'),
 29:('r29_segments.jsonl',528143,'15677f5cc35e6c870a2678d93c48b9aa5d2292731b4c47975f6f0b809fda6d13','851242657ac241657e3b3796bbb2d33089a56435'),
 30:('shared_atlas.json',404097,'5eae70f36d48b587fb386536a4ea0b3542a7ca4f683fa643550d1839a826f7ae','1fc1e1e8d1514f028d6da3a190f4c786d5468ac6'),
}
def read(p):return json.loads(Path(p).read_bytes())
def write(p,x):
    p=Path(p)
    with p.open('xb') as f:f.write(seal(x)+b'\n')
def pinned(path):
    p=REC/path;need(PINS[path] is not None and blob(p)==PINS[path],'source_pin:'+path);return p
def verify_prior():
    v9i.verify_prior()
    need(blob(PRE/'receipt.json')=='e7b0ae8889d62d03b7c86ea561409775b23d6060','v9_independent_receipt')
    rec=read(PRE/'receipt.json')
    actual={str(p.relative_to(PRE)):h(p.read_bytes()) for p in PRE.rglob('*') if p.is_file() and p.name!='receipt.json'}
    need(rec['status']=='SCOPED_REASSEMBLY_V9_R1_INDEPENDENT_PASS' and rec['tested_head']=='98ab916d17d9dd07a163b4b3a7e7532c35dc606f' and actual==rec['files'] and len(actual)==35,'v9_independent_bytes')
    history=v9i.recovery_history()
    need(all(not x['current_parent_bytes_available'] for x in history['entries']),'original_missing_at_fixed_parent')
    need({x['stage']:(x['name'],x['bytes'],x['sha256'],x['blob']) for x in history['entries'] if x['historical_exact_output']}==EXPECTED,'expected_output_identity')
    for path,pin in PINS.items():
        if pin is not None:pinned(path)
    return history
def extract(path,name,select,env):
    p=pinned(path);tree=ast.parse(p.read_bytes());nodes=select(tree.body)
    need(bool(nodes) and not any(isinstance(n,(ast.Import,ast.ImportFrom)) for n in nodes),'ast_slice')
    m=types.ModuleType(name);m.__dict__.update(env);m.__file__=str(p);sys.modules[name]=m
    exec(compile(ast.Module(body=nodes,type_ignores=[]),str(p),'exec'),m.__dict__)
    return m
def named(nodes,names):
    def key(n):
        if isinstance(n,(ast.FunctionDef,ast.ClassDef)):return n.name
        if isinstance(n,ast.Assign) and len(n.targets)==1 and isinstance(n.targets[0],ast.Name):return n.targets[0].id
    chosen=[n for n in nodes if key(n) in names]
    need({key(n) for n in chosen}==set(names),'ast_named_inventory')
    return chosen
def interval(nodes,start,end):
    def first(n):
        return n.name if isinstance(n,(ast.FunctionDef,ast.ClassDef)) else n.targets[0].id if isinstance(n,ast.Assign) and isinstance(n.targets[0],ast.Name) else None
    a=next(i for i,n in enumerate(nodes) if first(n)==start);b=next(i for i,n in enumerate(nodes) if first(n)==end)
    need(a<b,'ast_interval');return nodes[a:b]
def modules(lc):
    def response(state,p,b,profile,at):
        # Same pure response construction as the retained R23
        # intervention_response. No new signature or admission.
        try:return dict(status='CANDIDATE_TRANSITION',state=lc.step(state,p,b,at,profile=profile))
        except (ValueError,KeyError,TypeError,IndexError) as e:return dict(status='BLOCKED',reason=type(e).__name__+':'+str(e))
    def project(u):
        # Reconstructed hypothesis. R27 and R29 source specify these
        # projected status forms; the old rq.project file is missing.
        need(u['status'] in ('CANDIDATE_TRANSITION','BLOCKED'),'response_status')
        return {'status':'CANDIDATE_TRANSITION'} if u['status']=='CANDIDATE_TRANSITION' else dict(u)
    rq=types.SimpleNamespace(OPS=tuple(lc.ROLES),response=response,project=project,h=h,seal=seal,require=need)
    ct=extract('r27_local/contextual_transport.py','recover_r27_original_slice',
        lambda ns:named(ns,{'BASE','TIME','REL','ALPH','HORIZON','R26_ANCHOR','forward','Arena','expand','restrict'}),
        dict(rq=rq,copy=copy,json=json,seal=seal,h=h,need=need,lru_cache=lru_cache,Counter=Counter))
    k5=extract('r29_local/k5_memory_composition_r3.py','recover_r29_original_slice',lambda ns:interval(ns,'BLOBS','read_inputs'),
        dict(H=h,seal=seal,json=json,lru_cache=lru_cache,dataclass=dataclass,replace=replace,combinations=combinations,product=product))
    g=extract('r30_local/k5_memory_holonomy_r3.py','recover_r30_original_slice',lambda ns:interval(ns,'ROOTS','FRAG'),
        dict(k5=k5,H=h,seal=seal,need=need,lru_cache=lru_cache,product=product,combinations=combinations))
    return rq,ct,k5,g
def fixed_records(repo,r23):
    sys.path.insert(0,str(CORE/'r34'))
    from terminal_read import AuthenticatedArchive
    import lifecycle_common as lc
    import run_common as r22
    from research.minimal_core.r23 import memory_image as mi
    need(blob(Path(lc.__file__))=='2724d61bf605936d6fed48715a5c9215791dc265' and blob(Path(r22.__file__))=='35a6230a7609af6a41a752a23166ef67fa2016f9','original_engine')
    auth=AuthenticatedArchive(repo,MEM/'data/r21',r23)
    inv=read(r23/'root-inventory.json')
    need(len(inv)==25 and all(h(auth.archive.restore(k))==v['sha256'] for k,v in inv.items()),'exact_root_bytes')
    graph=read(r23/'provenance-image.json');ev=read(r23/'response-evidence.json')['responses']
    need(len(graph)==99 and set(ev)==set(auth.records),'history_domain')
    records={}
    for label,rec in auth.records.items():
        b=rec['basis'];pr=lc.profile_for(b,rec['mode']);ks=r22.keys(rec['keyprefix'])
        rr=[json.loads(x) for x in rec['raw'].splitlines()]
        rows=[(x['seq'],x['ref'],seal(x['body']),x['tag'],x['accepted_at'],x['acceptance_tag']) for x in rr]
        frames=[]
        for n in range(len(rows)+1):
            s,tip,last,seen=lc.replay_rows(b,pr,rec['policy'],ks,rows[:n])
            frames.append((s,tip,last,set(seen)))
        need(frames[-1][1]==rec['tip'] and frames[-1][0]['memorial']==rec['memorial'],'terminal_replay')
        payload={op:next(x['body'] for x in rr if x['body']['op']==op) for op in lc.ROLES}
        records[label]=dict(rec=rec,b=b,pr=pr,ks=ks,rr=rr,rows=rows,frames=frames,payload=payload)
    need(sum(len(x['frames']) for x in records.values())==99 and sum(len(x['rows']) for x in records.values())==92,'prefix_inventory')
    return records,graph,ev,lc,mi
def binding(label,n,r,template):
    rec=r['rec'];f=r['frames'][n]
    return dict(history=label,seq=n,tip=f[1],basis_sha256=h(seal(r['b'])),archive_sha256=rec['archive_sha256'],policy=rec['policy'],mode=rec['mode'],authority_granted=False,template_sha256=template)
def templates(payload):
    # Finite candidate encodings of the missing root_binding helper.
    # Not a claim that any candidate was the original source.
    return {'payload_object':h(seal(payload)),
            'payload_object_newline':h(seal(payload)+b'\n'),
            'ordered_payloads':h(seal(list(payload.values()))),
            'ordered_pairs':h(seal(list(payload.items()))),
            'data_object':h(seal({k:v['data'] for k,v in payload.items()})),
            'ordered_data':h(seal([v['data'] for v in payload.values()]))}
def attest(stage,raw,out):
    name,size,pin,oid=EXPECTED[stage]
    got=h(raw);exact=got==pin and len(raw)==size
    if not exact:
        (out/(name+'.candidate')).write_bytes(raw)
        raise ValueError('original_output_hash_mismatch:'+str(stage)+':'+got)
    (out/name).write_bytes(raw)
    need(blob(out/name)==oid,'expected_git_blob')
    print('PASS exact reconstructed original output',stage,len(raw),got,flush=True)
    return dict(stage=stage,path=name,bytes=len(raw),sha256=got,blob=oid,exact_original_bytes=True,full_original_run=False)
def r27(out,records,graph,ev,rq,ct,mi):
    prior=read(pinned('r27_local/context_result.json'))
    need(prior['context']['alphabets']=={k:list(v) for k,v in ct.ALPH.items()} and prior['context']['horizon']==ct.HORIZON,'context_identity')
    # Exact first-response hashes are independent historical oracles.
    first=Counter()
    for label in sorted(records):
        r=records[label];dig=[]
        for n,f in enumerate(r['frames']):
            first['prefixes']+=1
            if n<len(r['rr']):
                row=r['rr'][n];u=rq.response(f[0],row['body'],r['b'],r['pr'],row['accepted_at'])
                need(u==dict(status='CANDIDATE_TRANSITION',state=r['frames'][n+1][0]),'actual_next')
                first['actual_next']+=1
            for op in ct.BASE:
                u,_=ct.forward(op,f[:3],r['b'],r['pr'],r['payload']);dig.append([n,op,h(seal(u))]);first['first_candidates']+=1
        need(h(seal(dig))==ev[label]['response_digest'],'original_response_digest:'+label)
        first['r23_digest']+=1
    need(dict(first)==prior['common'],'original_first_counts')
    attempts=[];chosen=None
    orders=[('sorted',tuple(sorted(records))),('retained_record_order',tuple(records))]
    seen_orders=set()
    for order_name,order in orders:
        if order in seen_orders:continue
        seen_orders.add(order);roots={c:{} for c in ct.ALPH};arenas={c:ct.Arena(a) for c,a in ct.ALPH.items()};counts={c:Counter() for c in ct.ALPH}
        for label in order:
            r=records[label]
            for n,f in enumerate(r['frames']):
                for c,ar in arenas.items():
                    # Both inputs come from the same actual R22 replay;
                    # original independently authenticated checkpoint is
                    # absent. Do not claim its replay test was performed.
                    roots[c][label,n]=ct.expand(f[:3],f[:3],r['b'],r['pr'],r['payload'],ar,ct.HORIZON,counts[c])
        need({c:dict(v) for c,v in counts.items()}==prior['counts'],'original_context_counts')
        nc=Counter();maps={};sizes={c:len(ar.nodes) for c,ar in arenas.items()}
        for source,target in [('D','B'),('D','C'),('D','A'),('B','A'),('C','A')]:
            m={}
            for k,i in roots[source].items():need(ct.restrict(arenas[source],arenas[target],i,m,nc)==roots[target][k],'root_restriction')
            maps[source,target]=m
        for i,j in maps['D','A'].items():
            need(maps['B','A'][maps['D','B'][i]]==j and maps['C','A'][maps['D','C'][i]]==j,'restriction_square');nc['commutative_nodes']+=1
        for (source,target),m in maps.items():
            a,b=arenas[source],arenas[target]
            for i,j in m.items():
                d,es=a.nodes[i];e,fs=b.nodes[j];need(d==e,'depth')
                for sym in b.alphabet:
                    u,c=es[a.alphabet.index(sym)];v,f=fs[b.alphabet.index(sym)];need(u==v and (c is None and f is None or c is not None and m[c]==f),'edge_naturality');nc['transition_squares']+=1
        need(dict(nc)==prior['naturality'] and all(len(arenas[c].nodes)==sizes[c] for c in ct.ALPH),'naturality_exact')
        stats={};witnesses=[];glue=Counter();keys=sorted(roots['A'])
        for c,ar in arenas.items():
            ids=roots[c];s=Counter()
            for x,y in combinations(keys,2):
                a,b=ids[x],ids[y];w=ar.witness(a,b)
                if a==b:need(w is None,'false_witness');s['same']+=1
                else:
                    need(w and ar.trace(a,w)!=ar.trace(b,w),'witness_invalid');s['distinct']+=1
                    witnesses.append(dict(context=c,a=list(x),b=list(y),word=list(w)))
            stats[c]=dict(root_classes=len(set(ids.values())),dag_nodes=sizes[c],pairs=dict(s))
        for x,y in combinations(keys,2):
            a,b,c,d=[roots[k][x]==roots[k][y] for k in ct.ALPH]
            need((not b or a) and (not c or a) and (not d or b and c),'refinement')
            if b and c:
                glue['locally_equal']+=1
                if d:glue['globally_equal']+=1
                else:glue['mixed_obstructions']+=1
            if a and not d:glue['original_equivalence_split']+=1
        need(stats==prior['classes'] and dict(glue)==prior['local_to_global'] and len(witnesses)==18348,'context_class_witnesses')
        openx=prior['open_example'];label,n=openx['history'];r=records[label];cur=r['frames'][n][:3];trail=[]
        for a in openx['word']:
            u,cur=ct.forward(a,cur,r['b'],r['pr'],r['payload']);trail.append(rq.project(u));need(cur is not None,'open_frontier')
        need(trail==openx['trace'],'open_example')
        base={'context':prior['context']}
        for c,ar in arenas.items():
            for i,(d,e) in ar.nodes.items():base['node/'+c+'/'+str(i)]=dict(depth=d,edges={a:[json.loads(o),f] for a,(o,f) in zip(ar.alphabet,e)})
        temp={label:templates(r['payload']) for label,r in records.items()}
        for name in temp[order[0]]:
            values=dict(base)
            for c,ids in roots.items():
                for (label,n),i in ids.items():values['root/'+c+'/'+label+'/'+str(n)]=dict(binding=binding(label,n,records[label],temp[label][name]),node=i)
            raw=seal(values)+b'\n';need(len(values)==742,'context_inventory')
            exact=h(raw)==EXPECTED[27][2] and len(raw)==EXPECTED[27][1]
            attempts.append(dict(history_order=order_name,template_encoding=name,bytes=len(raw),sha256=h(raw),exact=exact))
            if len(attempts)==1:(out/'r27-first-candidate.json').write_bytes(raw)
            if exact:chosen=(values,raw,order_name,name,counts,stats,nc,glue,witnesses);break
        if chosen:break
    write(out/'r27-attempts.json',attempts)
    need(chosen is not None,'R27_original_bytes_unmatched')
    values,raw,order_name,name,counts,stats,nc,glue,witnesses=chosen
    row=attest(27,raw,out)
    (out/'context_witnesses_recomputed.jsonl').write_bytes(b''.join(seal(w)+b'\n' for w in witnesses))
    @lru_cache(None)
    def anc(k,stack=()):
        need(k in graph and k not in stack,'graph_cycle')
        return frozenset([k]).union(*(anc(p,stack+(k,)) for p in graph[k]))
    closures={k:anc(k) for k in graph};rev=0
    for node in graph:
        affected=mi.affected(graph,{node})
        for target in graph:need((target in affected)==(node in closures[target]),'revocation_pair');rev+=1
    need(rev==prior['revocation_pairs']==9801,'revocation_inventory')
    x=prior['separate_provenance'];a,b=x['a'],x['b'];left=values['root/D/'+a[0]+'/'+str(a[1])];right=values['root/D/'+b[0]+'/'+str(b[1])]
    need(left['node']==right['node'] and x['revoked'] in closures[a[0]+':'+str(a[1])] and x['revoked'] not in closures[b[0]+':'+str(b[1])],'distinct_provenance')
    write(out/'r27-recompute.json',dict(output=row,history_order=order_name,template_encoding=name,counts={c:dict(v) for c,v in counts.items()},classes=stats,naturality=dict(nc),local_to_global=dict(glue),first=dict(first),witness_count=len(witnesses),revocation_pairs=rev,original_r24_r25_authentication=False,original_r26_baseline=False,original_merkle_store=False,authority=False))
    return values,closures,row
def r29(out,records,stored,rq,ct,k5,lc):
    prior=read(pinned('r29_local/normal_r3/r29_result.json'))
    need(k5.geom_check()==prior['geometry'],'genuine_k5_combinatorics')
    historical=Counter();candidate=Counter();segments=[];noncommuting=[]
    for label in sorted(records):
        r=records[label];rec=r['rec'];roots=r['frames'];rr=r['rr'];b=r['b'];pr=r['pr'];ks=r['ks'];rows=r['rows']
        scope=h(seal(dict(kind='archived_read_only',history=label,archive=rec['archive_sha256'],basis=h(seal(b)),policy=rec['policy'],mode=rec['mode'])))
        def replay(n):
            a,t,l,s=lc.replay_rows(b,pr,rec['policy'],ks,rows[:n],roots[n][1])
            need((a,t,l,set(s))==roots[n],'actual_replay_prefix')
            return a,t,l,set(s)
        for n in range(len(rr)-4):
            stages=[]
            for j in range(n,n+5):
                f,g=roots[j:j+2];need(replay(j+1)==g,'actual_segment_replay');historical['actual_replay_steps']+=1
                stages.append(k5.segment(k5.bd(scope,j,f,f[3]),k5.bd(scope,j+1,g,g[3]),rr[j]['ref']))
            def exec_tree(tree,current):
                if type(tree) is int:
                    j=n+tree;need(current==roots[j],'execution_source')
                    a=replay(j+1);historical['tree_native_steps']+=1;return a
                return exec_tree(tree[1],exec_tree(tree[0],current))
            for s in k5.SHAPES:need(exec_tree(s,roots[n])==roots[n+5],'native_tree_endpoint')
            flat,witness=k5.test_bundle(stages,historical);historical['windows']+=1
            segments.append(dict(kind='archived_signed_replay',history=label,start=n,end=n+5,scope=scope,effect=k5.serial(flat),effect_sha256=k5.effect_digest(flat),route_witness_sha256=witness,authority_granted=False))
    for label in sorted(records):
        r=records[label]
        for n,f in enumerate(r['frames']):
            root=stored[f'root/D/{label}/{n}'];binding=root['binding'];scope=h(seal(dict(kind='hypothetical_context_D',binding=binding,anchor=prior['r27_anchor']['root'])))
            spent=tuple(f[3])
            def traverse(node,cur,word,stages):
                d=stored['node/D/'+str(node)];need(d['depth']==ct.HORIZON-len(word) and set(d['edges'])==set(ct.ALPH['D']),'bounded_node')
                for a in ct.ALPH['D']:
                    u,v=ct.forward(a,cur,r['b'],r['pr'],r['payload']);o,child=d['edges'][a]
                    need(rq.project(u)==o,'native_cached_response');candidate['native_edge_checks']+=1
                    if v is None:
                        need(child is None and u['status']=='BLOCKED','blocked_child');candidate['blocked_edges']+=1;continue
                    need(child is not None and u['status']=='CANDIDATE_TRANSITION','open_before_horizon');candidate['candidate_edges']+=1
                    k=len(word);w=word+(a,)
                    x=k5.segment(k5.bd(scope,k,cur,spent),k5.bd(scope,k+1,v,spent),h(seal([list(w),cur[1],v[1]])))
                    ss=stages+[x]
                    if k==4:
                        flat,digest=k5.test_bundle(ss,candidate);candidate['five_step_words']+=1
                        need(flat.src.spent_digest==flat.dst.spent_digest,'probe_consumption')
                        segments.append(dict(kind='hypothetical',history=label,start=n,word=list(w),effect_sha256=k5.effect_digest(flat),source_tip=flat.src.tip,target_hypothetical_tip=flat.dst.tip,route_witness_sha256=digest,authority_granted=False))
                    else:traverse(child,v,w,ss)
            traverse(root['node'],f[:3],(),[])
            node=stored['node/D/'+str(root['node'])]
            for a,c in combinations(ct.ALPH['D'],2):
                oa,ia=node['edges'][a];oc,ic=node['edges'][c]
                if ia is None or ic is None:continue
                v1=stored['node/D/'+str(ia)]['edges'][c][0];v2=stored['node/D/'+str(ic)]['edges'][a][0]
                if v1['status']==v2['status']:continue
                ua,fa=ct.forward(a,f[:3],r['b'],r['pr'],r['payload']);uc,fc=ct.forward(c,f[:3],r['b'],r['pr'],r['payload'])
                need(fa is not None and fc is not None,'first_steps')
                ua2,_=ct.forward(c,fa,r['b'],r['pr'],r['payload']);uc2,_=ct.forward(a,fc,r['b'],r['pr'],r['payload'])
                need(rq.project(ua2)==v1 and rq.project(uc2)==v2,'order_witness')
                noncommuting.append(dict(history=label,prefix=n,left=[a,c],right=[c,a],left_second=v1,right_second=v2))
    need(dict(historical)==prior['historical'] and dict(candidate)==prior['candidate'] and len(segments)==prior['receipt_count']==920,'original_segment_counts')
    need(len(noncommuting)==prior['noncommuting_pairs']==23 and noncommuting[:10]==prior['noncommuting_examples'],'noncommuting_exact')
    row=attest(29,b''.join(seal(x)+b'\n' for x in segments),out)
    write(out/'r29-recompute.json',dict(output=row,geometry=prior['geometry'],historical=dict(historical),candidate=dict(candidate),noncommuting=noncommuting,original_authenticated_R27_store=False,full_flag_and_fault_replay=False,authority=False))
    return segments,row
def r30(out,segments,closures,graph,mi,k5,g):
    prior=read(pinned('r30_local/normal_r3/r30_result.json'))
    obs=read(pinned('r30_local/normal_r3/obstruction_evidence.json'))
    counts=Counter()
    need(all(g.path_end(p,13)==0 for p in g.PATHS) and g.path_end(g.DEFECT,13)==13 and g.DEFECT and not any(g.abel(g.DEFECT)),'free_word_loop')
    for r,s,t in product(g.ROOTS,repeat=3):
        for gen in g.gens(t):need(g.transport(r,s,g.transport(s,t,(gen,)))==g.transport(r,t,(gen,)),'chart_composition');counts['generator_composition']+=1
    for r,s in product(g.ROOTS,repeat=2):
        for gen in g.gens(s):
            for eps in (1,-1):need(g.evaluate(r,g.transport(r,s,(gen*eps,)))==g.evaluate(s,(gen*eps,)),'evaluation_compatibility');counts['signed_generator_evaluation']+=1
        for gen in g.gens(r):need(g.transport(r,s,g.transport(s,r,(gen,)))==(gen,),'root_roundtrip');counts['root_roundtrip']+=1
    words={f'pair/{i}/{j}':g.mul(g.inv(g.coord(0,i)),g.coord(0,j)) for i,j in product(g.ROOTS,repeat=2)}
    for i,j in product(g.ROOTS,repeat=2):
        need((not g.evaluate(0,words[f'pair/{i}/{j}']))==(i==j),'distinct_route_words');counts['route_pair_identity_checks']+=1
    faces=[];oriented=[0]*21
    for f in range(9):
        i,j,pos=g.face_routes(f);w=words[f'pair/{i}/{j}'];words[f'face/{f}']=w
        long=tuple(t+1 for t in k5.route_tags(k5.LONG[f]));short=tuple(t+1 for t in k5.route_tags(k5.SHORT[f]));rev=f in k5.REVERSE
        outward=g.mul(short,g.inv(long)) if rev else g.mul(long,g.inv(short));suffix=g.PATHS[i][pos+len(long):];base=g.mul(g.inv(suffix),g.inv(long if rev else short));based=g.mul(base,outward,g.inv(base))
        need(g.path_end(outward,k5.LONG[f][0])==k5.LONG[f][0] and g.path_end(base,0)==k5.LONG[f][0] and based==(g.evaluate(0,w) if rev else g.inv(g.evaluate(0,w))),'oriented_face')
        for k,x in enumerate(g.abel(outward)):oriented[k]+=x
        counts['oriented_face_checks']+=1
        faces.append(dict(face=f,long=list(k5.LONG[f]),short=list(k5.SHORT[f]),global_long=i,global_short=j,position=pos,reversed_outward_orientation=rev,outward_graph_loop=list(outward),based_outward_graph_loop=list(based)))
    need(faces==obs['faces'] and not any(oriented),'face_evidence')
    words['defect']=(g.D,);wcomm=g.comm(g.coord(0,1),g.coord(0,2));words['commutator']=wcomm;words['commutator_cube']=g.mul(wcomm,wcomm,wcomm)
    sections={};exact={}
    for label,w in words.items():
        f=g.family(w);v=g.evaluate(0,w);need(g.descend(f)==w,'descent');exact[label]=v
        for r in g.ROOTS:
            need(g.evaluate(r,f[r])==v,'root_observable');counts['root_evaluations']+=1
            need(tuple(g.transport(s,r,f[r]) for s in g.ROOTS)==f,'anchor_reconstruction');counts['anchor_reconstructions']+=1
        for r,s in product(g.ROOTS,repeat=2):need(not g.mismatch(f,r,s),'section_overlap');counts['compatible_overlaps']+=1
        sections[label]=dict(anchor=list(w),exact_edge_word=list(v))
    tamper=[];f0=g.family(wcomm)
    for bad_root in g.ROOTS:
        f=list(f0);f[bad_root]=g.mul(f[bad_root],g.transport(bad_root,0,wcomm));f=tuple(f);bad=[]
        for r,s in product(g.ROOTS,repeat=2):
            m=g.mismatch(f,r,s)
            if m:
                need(not any(g.abel(g.evaluate(r,m))) and g.evaluate(r,m),'coarse_sensor_failure');bad.append([r,s,list(m)]);counts['invisible_nonzero_mismatches']+=1
        need(len(bad)==16,'tamper_inventory')
        for r,s,t in product(g.ROOTS,repeat=3):
            need(g.mul(g.mismatch(f,r,s),g.transport(r,s,g.mismatch(f,s,t)))==g.mismatch(f,r,t),'mismatch_cocycle');counts['mismatch_cocycle']+=1
        try:g.descend(f)
        except ValueError as e:need('cech_obstruction' in str(e),'wrong_obstruction')
        else:raise ValueError('tamper_accepted')
        tamper.append(dict(root=bad_root,mismatches=bad))
    need(tamper==obs['tamper'],'obstruction_evidence')
    # Same independently implemented finite S3 sensor as recovered R32.
    # Not execution of the lost original v0.72 fragment.
    I=(0,1,2);A=(1,0,2);B=(0,2,1)
    def compose(x,y):return tuple(x[y[i]] for i in range(3))
    def inverse(x):return tuple(x.index(i) for i in range(3))
    def s3(w,a):
        v=I
        for x in w:v=compose(v,a[abs(x)-1] if x>0 else inverse(a[abs(x)-1]))
        return v
    for a,b in permutations(range(21),2):
        assignment=[I]*21;assignment[a]=A;assignment[b]=B
        if s3(exact['commutator'],assignment)!=I:break
    else:raise ValueError('nonabelian_sensor_missing')
    need(list(s3(exact['commutator'],assignment))==obs['sensor']['commutator']['permutation'] and s3(exact['commutator_cube'],assignment)==I and exact['commutator_cube'] and not any(g.abel(exact['commutator_cube'])),'finite_sensor_obstruction')
    atlas=dict(version='r30_nine_route_atlas_v1',roots=list(g.ROOTS),routes=[list(p) for p in g.PATHS],face_data=faces,sections=sections,defect_at_13=list(g.DEFECT),sensor_edge_tags=[a,b],source_blob=k5.BLOBS,scope='free comparison edge words, not native F55 words or lifecycle inverses')
    aid=h(seal(atlas));need(aid==prior['storage']['atlas_sha256'],'original_inner_atlas_hash')
    affected={r:mi.affected(graph,{r}) for r in graph};bindings=[]
    for i,row in enumerate(segments):
        need(row['authority_granted'] is False and g.witness(row['effect_sha256'])==row['route_witness_sha256'],'source_route_witness');counts['r29_witness_reconstruction']+=1
        if row['kind']=='archived_signed_replay':need(h(seal(row['effect']))==row['effect_sha256'],'archived_effect');n=row['end']
        else:need(row['kind']=='hypothetical','source_kind');n=row['start']
        node=f"{row['history']}:{n}";need(node in graph,'provenance_node')
        for r in graph:need((node in affected[r])==(r in closures[node]),'revocation_relation');counts['revocation_pairs']+=1
        bindings.append(dict(index=i,record_sha256=h(seal(row)),effect_sha256=row['effect_sha256'],route_witness_sha256=row['route_witness_sha256'],origin=node,atlas_sha256=aid,kind=row['kind'],authority_granted=False))
    need(len({b['record_sha256'] for b in bindings})==920,'record_identity')
    image=dict(version='r30_shared_atlas_v1',bindings=bindings,objects={aid:atlas});raw=seal(image)+b'\n'
    row=attest(30,raw,out)
    parsed=json.loads(raw);expanded=sha256();recovered=sha256();size=0
    for b,record in zip(bindings,segments,strict=True):
        c=parsed['bindings'][b['index']];item=parsed['objects'][c['atlas_sha256']]
        need(b==c and h(seal(record))==c['record_sha256'] and h(seal(item))==aid,'read_binding')
        old=seal(dict(binding=b,atlas=atlas))+b'\n';new=seal(dict(binding=c,atlas=item))+b'\n'
        need(old==new,'expanded_bytes_changed');expanded.update(old);recovered.update(new);size+=len(old);counts['expanded_records_recovered']+=1
    need(size==prior['storage']['expanded_bytes'] and expanded.hexdigest()==recovered.hexdigest()==prior['storage']['expanded_sha256'],'expanded_original_hash')
    need(dict(counts)=={k:v for k,v in prior['counts'].items() if k!='gauge_checks'},'original_r30_counts_except_gauge')
    write(out/'r30-recompute.json',dict(output=row,counts=dict(counts),inner_atlas_sha256=aid,expanded_bytes=size,expanded_sha256=expanded.hexdigest(),sensor_edge_tags=[a if type(a) is int else atlas['sensor_edge_tags'][0],atlas['sensor_edge_tags'][1]],original_gauge_checks_rerun=False,full_original_fault_suite=False,authority=False))
    return row
def run(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False);verify_prior()
    repo=CORE.parents[1]
    b,pin,pins,inv=v1.inputs()
    with tempfile.TemporaryDirectory(prefix='reassembly-recompute-') as tmp:
        r23=v1.make_directory(Path(tmp)/'r23',b,pin,pins,inv)
        records,graph,ev,lc,mi=fixed_records(repo,r23)
        rq,ct,k5,g=modules(lc)
        stored,closures,x=r27(out,records,graph,ev,rq,ct,mi)
        segments,y=r29(out,records,stored,rq,ct,k5,lc)
        z=r30(out,segments,closures,graph,mi,k5,g)
    verify_prior()
    write(out/'result.json',dict(status='SCOPED_R27_R29_R30_EXACT_OUTPUT_RECOMPUTATION_PASS',outputs=[x,y,z],total_bytes=sum(a['bytes'] for a in (x,y,z)),original_output_matches=3,original_r24_r25_authentication=False,original_r26_full_replay=False,original_R27_merkle=False,original_R29_full_replay=False,original_R30_full_replay=False,original_R31_full_replay=False,original_R33_R1_recovered=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False,scope='exact original R27/R29/R30 output bytes from retained R34/R22 history and original pure AST slices; missing historical helpers reconstructed as hypotheses; no original authentication-store or full original fault/gauge certification'))
    print('SCOPED_R27_R29_R30_EXACT_OUTPUT_RECOMPUTATION_PASS',3,flush=True)
if __name__=='__main__':
    if sys.argv[1]=='verify':verify_prior();print('PASS retained v9 independent 35 hashes and historical recovery pins')
    else:run(Path(sys.argv[1]))
