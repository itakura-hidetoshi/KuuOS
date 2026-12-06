"""R31 R2: actual sensor-column view readout and exact reconstruction.
Uses R31 R1's native v0.78 proposal loop and R30 immutable evidence. Each
candidate view has a separately pinned manifest; only active column files and
a finite decoder are loaded. The original archive and its authority remain
separate. No external action, source mutation, or formal certification.
"""
from pathlib import Path
from itertools import combinations
from collections import Counter
from copy import deepcopy
from functools import lru_cache
import sys,json
import r31_self_organizing_memory as r1
H=r1.H;canon=r1.canon;need=r1.need;Missing=r1.Missing;Held=r1.Held
HERE=Path(__file__).resolve().parent
R1=HERE/'normal'/'r31_result.json'
R1_SOURCE='a5c94f43fcba78cf5756f1a1c0bde1c45165c04a8e98aa13e5ddb072a73c3f05'
# Use strictly typed canonical bytes for manifest and data objects.
def put(p,obj):
    raw=canon(obj)+b'\n';p.write_bytes(raw);return H(raw)
def get(p,expected):
    raw=r1.read(p);need(H(raw)==expected,'file_hash_mismatch:'+p.name)
    x=json.loads(raw);need(canon(x)+b'\n'==raw,'file_not_canonical');return x,len(raw)
def unpack(v):
    if isinstance(v,list):return tuple(unpack(x) for x in v)
    return v

def construct_view(e,mode,active,directory):
    active=tuple(active);need(tuple(sorted(set(active)))==active and set(active)<=set(r1.MODES[mode]),'support_scope')
    tab,w=r1.table_for(e.rows,active,mode)
    if tab is None:raise Held('HOLD:inexact_support')
    directory.mkdir(parents=True,exist_ok=True)
    labels=list(e.rows);columns={s:[e.rows[k][s] for k in labels] for s in active}
    # Key classes are ordered by first occurrence in the fixed label list.
    # Store only missing output columns, one value per class. Alias exact
    # duplicate columns rather than storing them again. This is finite
    # functional dependency, not a general group homomorphism.
    representatives={}
    for label,v in e.rows.items():representatives.setdefault(tuple(v[s] for s in active),label)
    missing=tuple(s for s in r1.MODES[mode] if s not in active)
    stored={};aliases={};patterns={}
    for s in active:patterns[tuple(e.rows[k][s] for k in representatives.values())]=s
    for s in missing:
        values=tuple(e.rows[k][s] for k in representatives.values())
        if values in patterns:aliases[s]=patterns[values]
        else:stored[s]=values;patterns[values]=s
    files={f'{s}.json':put(directory/f'{s}.json',v) for s,v in columns.items()}
    decoder=dict(version='r31_finite_decoder_v1',stored=stored,aliases=aliases,class_count=len(representatives))
    files['decoder.json']=put(directory/'decoder.json',decoder)
    manifest=dict(version='r31_scoped_readout_view_v1',source_atlas_sha256=e.root,source_r1_sha256=H(r1.read(R1)),mode=mode,active=list(active),target=list(r1.MODES[mode]),labels=labels,files=files,authority_granted=False,writeback=False)
    pin=put(directory/'manifest.json',manifest)
    return pin,dict(active=list(active),classes=len(representatives),column_bytes=sum((directory/f'{s}.json').stat().st_size for s in active),decoder_bytes=(directory/'decoder.json').stat().st_size,manifest_bytes=(directory/'manifest.json').stat().st_size,total_bytes=sum((directory/f).stat().st_size for f in files)+ (directory/'manifest.json').stat().st_size)

def read_view(directory,expected,mode,expected_atlas,expected_r1):
    manifest,n=get(directory/'manifest.json',expected)
    need(set(manifest)=={'version','source_atlas_sha256','source_r1_sha256','mode','active','target','labels','files','authority_granted','writeback'} and manifest['version']=='r31_scoped_readout_view_v1','manifest_schema')
    need(manifest['source_atlas_sha256']==expected_atlas and manifest['source_r1_sha256']==expected_r1 and manifest['authority_granted'] is False and manifest['writeback'] is False,'view_scope')
    if mode not in r1.MODES:raise Missing('NO_DATA:context')
    if manifest['mode']!=mode:raise Held('HOLD:context_changed')
    target=tuple(manifest['target']);active=tuple(manifest['active']);labels=manifest['labels'];files=manifest['files']
    need(target==r1.MODES[mode] and tuple(sorted(set(active)))==active and set(active)<=set(target),'view_domain')
    need(type(labels) is list and len(labels)==len(set(labels))==93 and all(type(k) is str for k in labels) and labels==sorted(labels),'label_inventory')
    need(set(files)=={f'{s}.json' for s in active}|{'decoder.json'},'file_inventory')
    columns={};reads=['manifest.json']
    for s in active:
        name=s+'.json';v,size=get(directory/name,files[name]);need(type(v) is list and len(v)==len(labels),'column_inventory');columns[s]=tuple(unpack(x) for x in v);n+=size;reads.append(name)
    d,size=get(directory/'decoder.json',files['decoder.json']);n+=size;reads.append('decoder.json')
    need(set(d)=={'version','stored','aliases','class_count'} and d['version']=='r31_finite_decoder_v1','decoder_schema')
    indices={};row_class=[]
    for i in range(len(labels)):
        k=tuple(columns[s][i] for s in active);row_class.append(indices.setdefault(k,len(indices)))
    need(type(d['class_count']) is int and len(indices)==d['class_count'],'decoder_class_count')
    stored=d['stored'];aliases=d['aliases'];need(set(stored).isdisjoint(aliases) and set(stored)|set(aliases)==set(target)-set(active),'decoder_domain')
    need(all(type(v) is list and len(v)==len(indices) for v in stored.values()),'decoder_length')
    need(all(s in set(active)|set(stored) for s in aliases.values()),'alias_target')
    outputs={}
    for i,label in enumerate(labels):
        v={s:columns[s][i] for s in active};v.update({s:unpack(a[row_class[i]]) for s,a in stored.items()})
        for s,t in aliases.items():v[s]=v[t]
        need(set(v)==set(target),'output_schema');outputs[label]=tuple(v[s] for s in target)
    return outputs,dict(read_bytes=n,files=reads,authority_granted=False)

def independent_ancestors(graph):
    @lru_cache(None)
    def visit(n,stack=()):
        need(n not in stack,'causal_cycle');need(n in graph,'unknown_node')
        return frozenset([n]).union(*(visit(p,stack+(n,)) for p in graph[n]))
    return {n:visit(n) for n in graph}

def binding_guard(e,b,row,index,revoked,closures):
    need(type(index) is int and 0<=index<len(e.bindings),'binding_index')
    if b is None or row is None:raise Missing('NO_DATA:binding_or_record')
    need(b==e.bindings[index] and H(r1.seal(row))==b['record_sha256'] and b['authority_granted'] is False and b['atlas_sha256']==e.root,'binding_mismatch')
    if type(revoked) not in (tuple,list,set,frozenset) or not all(type(x) is str for x in revoked):raise ValueError('revocation_schema')
    if not set(revoked)<=set(e.graph):raise Missing('NO_DATA:unknown_revocation')
    return 'HOLD' if set(revoked)&closures[b['origin']] else 'CANDIDATE_ONLY'

def main(out):
    out.mkdir(parents=True,exist_ok=True)
    need(H(r1.read(Path(r1.__file__)))==R1_SOURCE,'r1_source_pin');need(r1.read(R1)==r1.read(HERE/'optimized/r31_result.json'),'r1_repeat')
    old=json.loads(r1.read(R1));need(old['source_sha256']==R1_SOURCE and old['status']=='LOCAL_R31_SCOPED_SELF_ORGANIZATION_PASS','r1_result')
    e=r1.Evidence();e.stable();counts=Counter();audit={};faults=[];pinned={};best={}
    for mode,domain in r1.MODES.items():
        rows=[]
        for n in range(len(domain)+1):
            for active in combinations(domain,n):
                table,w=r1.table_for(e.rows,active,mode);counts['supports_evaluated']+=1
                if table is None:rows.append(dict(active=list(active),status='REJECTED',witness=w));continue
                name=mode+'_'+'_'.join(active);d=out/'views'/name;pin,stats=construct_view(e,mode,active,d)
                got,read=read_view(d,pin,mode,e.root,H(r1.read(R1)))
                need(got=={k:tuple(v[s] for s in domain) for k,v in e.rows.items()},'readout_changed')
                need(read['read_bytes']==stats['total_bytes'],'read_accounting');counts['readout_rows']+=len(got);counts['valid_views']+=1
                record=dict(name=name,manifest_sha256=pin,status='PASS',**stats,read=read);rows.append(record);pinned[name]=(d,pin)
        audit[mode]=rows;valid=[r for r in rows if r['status']=='PASS'];best[mode]=min(valid,key=lambda r:(r['total_bytes'],len(r['active']),r['active']))
    # Exact output reconstruction INCLUDING decoder and manifest overhead can
    # change the preference relative to an active-column-only cost.
    s=r1.initial(r1.COARSE,e.protected);sequence=[];cycles=[];targets={k:tuple(v['active']) for k,v in best.items()}
    for name,mode in [('coarse','coarse'),('activate_exact','exact'),('return_coarse','coarse'),('reactivate_exact','exact')]:
        before=s;s,rs=r1.run_stage(e,s,mode,targets[mode],name);cycles+=rs
        need(r1.support(s)==targets[mode] and rs[-1]['status']=='NO_CHANGE','view_switch_not_converged')
        d,pin=pinned[best[mode]['name']];got,info=read_view(d,pin,mode,e.root,H(r1.read(R1)))
        need(got=={k:tuple(v[t] for t in r1.MODES[mode]) for k,v in e.rows.items()},'view_reobservation')
        counts['switch_readout_rows']+=len(got);sequence.append(dict(name=name,mode=mode,source_support=list(r1.support(before)),final_support=list(r1.support(s)),cycles=len(rs),adoptions=sum(x['status']=='ADOPTED' for x in rs),manifest_sha256=pin,view_total_bytes=info['read_bytes']))
    d,pin=pinned[best['coarse']['name']];ed,ep=pinned[best['exact']['name']];r1pin=H(r1.read(R1))
    def deny(name,fn,reason):
        try:fn()
        except (ValueError,KeyError,TypeError) as exc:
            need(reason in str(exc),'wrong_fault:'+name+':'+str(exc));faults.append(dict(name=name,reason=str(exc)));return
        raise ValueError('missing_fault:'+name)
    deny('coarse_cannot_answer_exact',lambda:read_view(d,pin,'exact',e.root,r1pin),'HOLD:context_changed')
    deny('untrusted_manifest',lambda:read_view(d,'0'*64,'coarse',e.root,r1pin),'file_hash_mismatch')
    deny('wrong_atlas',lambda:read_view(d,pin,'coarse','0'*64,r1pin),'view_scope')
    deny('wrong_r1',lambda:read_view(d,pin,'coarse',e.root,'0'*64),'view_scope')
    deny('unknown_context',lambda:read_view(d,pin,'unknown',e.root,r1pin),'NO_DATA:context')
    # Isolated fault copies: never change the validated view or original data.
    import shutil
    for name,filename,delete in [('missing_active',best['coarse']['active'][0]+'.json',True),('missing_decoder','decoder.json',True),('tamper_active',best['coarse']['active'][0]+'.json',False),('tamper_decoder','decoder.json',False),('missing_manifest','manifest.json',True)]:
        fdir=out/'faults'/name;shutil.copytree(d,fdir,dirs_exist_ok=True);p=fdir/filename
        if delete:p.unlink()
        else:p.write_bytes(p.read_bytes()+b' ')
        deny(name,lambda:read_view(fdir,pin,'coarse',e.root,r1pin),'NO_DATA:' if delete else 'file_hash_mismatch')
    # An inactive sensor column is absent by construction. The selected
    # view still yields every target output, without any fallback to it.
    inactive=set(r1.SENSORS)-set(best['coarse']['active']);need(all(not (d/(s+'.json')).exists() for s in inactive),'inactive_column_present')
    result,_=read_view(d,pin,'coarse',e.root,r1pin);need(len(result)==93,'inactive_absence_readout');counts['inactive_absent']=len(inactive)
    # R30 ancestry is independently recomputed in reverse direction, instead
    # of defining it from the forward affected sets as the R1 audit did.
    closures=independent_ancestors(e.graph)
    need(all(closures[n]==frozenset(e.ancestors[n]) for n in e.graph),'reverse_ancestry');counts['reverse_ancestry_nodes']=len(closures)
    # Evaluate actual binding guard for every binding and revocation in both
    # view contexts, with no execution permissions.
    for mode in r1.MODES:
        for i,(b,row) in enumerate(zip(e.bindings,e.records,strict=True)):
            # Verify binding once, then compare independently computed
            # ancestor closure for all revocations; actual guard exercised on
            # both the unrevoked binding and each hypothetical revocation.
            need(binding_guard(e,b,row,i,(),closures)=='CANDIDATE_ONLY','unrevoked_binding');counts['unrevoked_guards']+=1
            for rev,a in e.affected.items():
                observed=binding_guard(e,b,row,i,(rev,),closures)
                need((observed=='HOLD')==(b['origin'] in a),'forward_reverse_revocation');counts['revocation_guards']+=1;counts['hypothetical_hold']+=int(observed=='HOLD')
    deny('missing_binding',lambda:binding_guard(e,None,e.records[0],0,(),closures),'NO_DATA:binding_or_record')
    deny('missing_record',lambda:binding_guard(e,e.bindings[0],None,0,(),closures),'NO_DATA:binding_or_record')
    deny('cross_history',lambda:binding_guard(e,e.bindings[-1],e.records[0],0,(),closures),'binding_mismatch')
    deny('unknown_revocation',lambda:binding_guard(e,e.bindings[0],e.records[0],0,('unknown',),closures),'NO_DATA:unknown_revocation')
    deny('authority_injection',lambda:binding_guard(e,dict(e.bindings[0],authority_granted=True),e.records[0],0,(),closures),'binding_mismatch')
    e.stable();need(r1.read(R1)==r1.read(HERE/'optimized/r31_result.json'),'r1_unchanged')
    summary=dict(status='LOCAL_R31_R2_SCOPED_READOUT_PASS',canonical_head=r1.MAIN,research_head=r1.RESEARCH,r1_sha256=r1pin,source_sha256=H(Path(__file__).read_bytes()),r1_source_sha256=R1_SOURCE,counts=dict(counts),audit=audit,best=best,sequence=sequence,faults=faults,scope='finite 93-section outputs only, includes actual manifest and decoder bytes; local view roots not independent authority; no native F55 bridge',authority_granted=False,actual_revocation=False,host_state_write=False,original_deleted=False,canonical_memoryos_writeback=False,lean_executed=False,independent_ci=False)
    put(out/'r31_r2_result.json',summary);(out/'r31_r2_cycles.jsonl').write_bytes(b''.join(canon(x)+b'\n' for x in cycles));print(json.dumps({k:summary[k] for k in ('status','counts','best','sequence','faults')},indent=2),flush=True)
if __name__=='__main__':main(Path(sys.argv[1]))
