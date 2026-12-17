"""Verified research selection. No service start or authority transfer."""
from pathlib import Path
import sys,hashlib,json,runpy
sys.path.insert(0,str(Path(__file__).resolve().parent))
from grave_registry_v2 import require,decode,read,git,verify,select,check_imports,ancestor,oid
prefix='research/minimal_core/'
def legacy(tip):
    code=prefix+'r9/grave_registry.py'
    read(tip,code,'6800892b2e033989922f176478c2baef939a89f2')
    old=runpy.run_path(code)
    retired=set()
    for path,blob in old['RECORDS'].items():
        raw=read(tip,prefix+'lifecycle/archive-r9/'+Path(path).name,blob)
        retired.update(old['validate_record'](decode(raw)))
    return retired
def certify(record,e,tip):
    root=record['root']
    require(git('rev-parse',oid(root)+'^{tree}').decode().strip()==record['tree'],'tree')
    for role in ['former','successor']:
        q=e[role]
        expected=prefix+'r51/'+q['stage']+e['module']
        require(q['path']==expected and q['receipt'].startswith(prefix+'r51/receipt_'),'module binding')
        data=decode(read(tip,q['receipt'],q['receipt_blob']))
        require(data['stage']==q['stage'],'stage')
        require((data['main_tested'],data['tree'])==(root,record['tree']),'same root')
        require(data['diagnostic']=='SUCCESS' and data['production'] is False,'audit')
        live,audit=data['runs'][-2:]
        require(live['sha']==q['head'] and audit['jobs'] and all(j[2]=='success' for j in audit['jobs']),'binding')
        ancestor(q['head'],audit['sha']);ancestor(audit['sha'],tip)
    require(data['limits']==dict(cpu_s=180,wall_s=240,supervisor_cpu_s=5,poll_ms=20),'limits')
    require(len(data['matched_diagnostic_outputs'])>=31,'outputs')
    require(len({x['boot'] for x in data['Measure'].values()})==2 and len({x['profile'] for x in data['Measure'].values()})==1,'independence')
    require(e['module'] in ('Driver.py','Drain.c'),'unsupported component')
    require(len(data['Measure'])==2 and data['controls']['build']['boot'] not in {x['boot'] for x in data['Measure'].values()},'third runner')
    for x in data['Measure'].values():
        require([r['mode'] for r in x['rows']]==['normal','optimized'] and all(r['paired_payloads']==129 and not r['unmatched'] and r['objects']==250 and r['refusal'] is None for r in x['rows']),'observation coverage')
    for name in ['outer','outer-O']:
        v=data['controls'][name]
        require(v['fresh']==8320 and v['rejected']==64,'outer mutation')
    for label in ['B9','B10','B11','B12']:
        v=data['controls'][label]
        require(v['counts'][2]==768 and v['payload']==data['controls']['Z9']['payload'],'collector replay')
    require(data['dispatch']==dict(total=16512,accepted=7),'dispatch')
    if record['scope']=='live':
        require(data['live']=='SUCCESS' and data['comparison']['original']=='PASS','live')
        for a in data['Gates']['cycles'].values():
            require(a['stopped'] and [r['mode'] for r in a['rows']]==['normal','optimized'] and all(r['budget_pass'] is True and r['supervisor_inclusive_ns']<=5000000000 and r['cycle_inclusive_ns']<=180000000000 for r in a['rows']),'resources')
        require(len(data['Gates']['cycles'])==2,'coverage')
        for x in data['Measure'].values():
            require(len(x['rows'])==2 and all(r['paired_payloads']==129 and not r['unmatched'] and r['wall_ns']<=240000000000 for r in x['rows']),'ipc')
    else:require(record['scope']=='diagnostic' and e['kind']=='diagnostic','no live promotion')
    return True
def registry(tip):
    return verify(tip,{'r51-v1':certify},legacy(tip))
if __name__=='__main__':
    index=registry(sys.argv[1])
    if len(sys.argv)>2:
        sys.stdout.buffer.write(select(index,sys.argv[2],sys.argv[3]))
    else:
        check_imports(index)
        print(json.dumps(index,sort_keys=True))
