#!/usr/bin/env python3
"""Source-bound v6.00 R1 isolated validation. No GitHub mutation or merge.
Run only inside an exact pinned main checkout with authorized runner access.
Selftest is synthetic gate testing, never Lean evidence.
"""
import argparse, hashlib, json, os, re, shutil, subprocess, sys
from pathlib import Path

BASE='3f000e991228b20dece1049bbeec5876e807440b'
CANDIDATE_SHA='a1ae240dcd88640e4581df93044a71b7eae9161150f739a25116cce42a169c8b'
CANDIDATE_BLOB='23c207c01d74e37b959c4203e9c0b24034e9e091'
LEAN='leanprover/lean4:v4.30.0-rc2'
MATHLIB='5450b53e5ddc75d46418fabb605edbf36bd0beb6'
PARENT='formal/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeOriginalSourceBridgeV5_99.lean'
PARENT_BLOB='1cb4ef177ada5f15f0faf53876cc046c1e6c35e8'
SOURCE='formal/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeInfiniteFiberV6_0.lean'
NS='KUOS.Architecture.WuxingPentagonUnified.FivefoldP77FiniteRefinement.PentagonAdjoinedSixCell.'
ALLOWED={'propext','Classical.choice','Quot.sound'}

def need(value, reason):
    if not value: raise RuntimeError(reason)

def sha(raw): return hashlib.sha256(raw).hexdigest()
def blob(raw): return hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()
def save(path,data): path.write_text(json.dumps(data,ensure_ascii=False,indent=2,sort_keys=True)+'\n')

def inventory(raw):
    need(sha(raw)==CANDIDATE_SHA and blob(raw)==CANDIDATE_BLOB,'CANDIDATE_IDENTITY')
    s=raw.decode('utf-8')
    names=re.findall(r'(?m)^(?:def|theorem) (\w+)',s)
    thms=re.findall(r'(?m)^theorem (\w+)',s)
    need(len(names)==len(set(names))==18 and len(thms)==14,'DECLARATION_COUNT')
    need(names==re.findall(r'(?m)^#print axioms (\w+)\s*$',s),'AUDIT_INVENTORY')
    return names, thms

def parse_audit(log,names):
    need(not re.search(r'\b(?:error|warning):|\bsorryAx\b',log),'LEAN_DIAGNOSTIC')
    found=re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])",log,re.S)
    rows={}
    for full, _, value in found:
        if not full.startswith(NS+'selectedV600'): continue
        name=full.removeprefix(NS)
        need(name in names and name not in rows,'UNKNOWN_OR_DUPLICATE_AUDIT:'+name)
        used=sorted(set(a.strip() for a in value.split(',') if a.strip()))
        need(set(used)<=ALLOWED,'NONSTANDARD_AXIOMS:'+name)
        rows[name]=used
    need(set(rows)==set(names),'MISSING_AUDIT:'+str(sorted(set(names)-set(rows))))
    return rows

def selftest(candidate):
    raw=candidate.read_bytes(); names,_=inventory(raw)
    good='\n'.join(f"'{NS+n}' does not depend on any axioms" for n in names)
    assert len(parse_audit(good,names))==18
    cases=[('missing',good.rsplit('\n',1)[0]),('duplicate',good+'\n'+good.splitlines()[0]),('warning',good+'\nwarning: fixture'),('error',good+'\nerror: fixture'),('sorryAx',good.replace('does not depend on any axioms','depends on axioms: [sorryAx]',1)),('foreign',good.replace('does not depend on any axioms','depends on axioms: [Fake.axiom]',1)),('wrong_namespace',good.replace(NS,'Wrong.',1))]
    for name, bad in cases:
        try: parse_audit(bad,names)
        except RuntimeError: pass
        else: raise AssertionError('fixture admitted: '+name)
    try: inventory(raw+b'\n')
    except RuntimeError: pass
    else: raise AssertionError('changed source admitted')
    print(json.dumps({'status':'SYNTHETIC_GATE_TEST_ONLY','positive':1,'negative_rejected':len(cases)+1,'lean_executed':False,'mcp_executed':False}))

def check_pins(root):
    need((root/'lean-toolchain').read_text().strip()==LEAN,'LEAN_PIN')
    p=json.loads((root/'lake-manifest.json').read_text())['packages']
    need([x['rev'] for x in p if x['name']=='mathlib']==[MATHLIB],'MATHLIB_PIN')
    need(blob((root/PARENT).read_bytes())==PARENT_BLOB,'PARENT_BLOB')

def main():
    p=argparse.ArgumentParser(); p.add_argument('--candidate',required=True,type=Path);p.add_argument('--root',type=Path);p.add_argument('--out',type=Path);p.add_argument('--selftest',action='store_true'); a=p.parse_args()
    if a.selftest: selftest(a.candidate);return
    need(a.root is not None and a.out is not None,'ROOT_AND_OUTPUT_REQUIRED')
    root=a.root.resolve();out=a.out.resolve();out.mkdir(parents=True,exist_ok=False)
    raw=a.candidate.read_bytes(); names,thms=inventory(raw);check_pins(root)
    need(shutil.which('lake') and shutil.which('lean') and shutil.which('uvx'),'RUNTIME_MISSING')
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need('version 4.30.0-rc2' in version,'LEAN_BINARY_PIN')
    target=root/SOURCE; need(not target.exists(),'OVERWRITE_FORBIDDEN'); target.write_bytes(raw)
    # The workflow checks out BASE by exact SHA. This script does not itself attest Git HEAD.
    def run(cmd,logfile):
        with (out/logfile).open('w') as f:
            proc=subprocess.run(cmd,cwd=root,stdout=f,stderr=subprocess.STDOUT,check=False)
        need(proc.returncode==0,'COMMAND_FAILED:'+logfile+':'+str(proc.returncode))
    parent_olean=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeOriginalSourceBridgeV5_99.olean'
    if parent_olean.is_file():
        (out/'dependencies.log').write_text('REUSE_VERIFIED_CANONICAL_PARENT_OLEAN\n'+sha(parent_olean.read_bytes())+'\n')
    else:
        run(['bash','scripts/build_lean4.sh','--no-update','--no-cache','--target','KUOS.Architecture.QiWuxingGK5CHP77C60GaugeOriginalSourceBridgeV5_99'],'dependencies.log')
    need(parent_olean.is_file(),'PARENT_OLEAN_MISSING')
    check_pins(root); need(target.read_bytes()==raw,'SOURCE_DRIFT')
    run(['lake','env','lean','-DwarningAsError=true','-Dweak.sorryAsError=true','-o',str(out/'candidate.olean'),SOURCE],'direct.log')
    need((out/'candidate.olean').is_file() and target.read_bytes()==raw,'DIRECT_ARTIFACT_OR_SOURCE')
    rows=parse_audit((out/'direct.log').read_text(),names)
    direct={'status':'LOCAL_DIRECT_ONLY','base_expected':BASE,'source_blob':CANDIDATE_BLOB,'source_sha256':CANDIDATE_SHA,'lean_version':version,'axioms':rows,'olean_sha256':sha((out/'candidate.olean').read_bytes()),'independent_ci':False}
    save(out/'direct.json',direct)
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient, PROTOCOL_VERSION, call_tool, tool_map, DISABLED_DURING_PROBE
    cmd=['uvx','--from','lean-lsp-mcp==0.30.0','lean-lsp-mcp','--transport','stdio']
    env={'LEAN_PROJECT_PATH':str(root),'LEAN_LOG_LEVEL':'NONE','LEAN_MCP_DISABLED_TOOLS':DISABLED_DURING_PROBE,'LEAN_MCP_SCRATCH_SLOTS':'1'}
    client=MCPClient(cmd,cwd=root,env=env,timeout_seconds=240)
    def structured(response):
        r=response.get('result',{}).get('structuredContent');need(isinstance(r,dict),'MCP_STRUCTURED_RESULT_MISSING');return r
    mcp_rows={}
    try:
        init=client.request('initialize',{'protocolVersion':PROTOCOL_VERSION,'capabilities':{},'clientInfo':{'name':'Qi-v600-R1','version':'1'}});save(out/'mcp-initialize.json',init)
        client.notify('notifications/initialized'); tools=tool_map(client.request('tools/list'));need({'lean_verify','lean_diagnostic_messages'}<=set(tools),'MCP_TOOLS_MISSING')
        for severity in ('error','warning'):
            response=call_tool(client,'lean_diagnostic_messages',{'file_path':SOURCE,'timeout_s':180,'severity':severity});save(out/f'mcp-diagnostics-{severity}.json',response); d=structured(response)
            need(response.get('result',{}).get('isError') is False and d.get('success') is True and d.get('partial') is False and d.get('timed_out') is False and d.get('failed_dependencies')==[] and d.get('items')==[],'MCP_DIAGNOSTICS:'+severity)
        for i,name in enumerate(thms):
            response=call_tool(client,'lean_verify',{'file_path':SOURCE,'theorem_name':NS+name,'scan_source':False});save(out/f'mcp-verify-{i:02d}.json',response);d=structured(response)
            axioms=d.get('axioms');need(isinstance(axioms,list) and all(isinstance(x,str) for x in axioms),'MCP_AXIOM_FORMAT:'+name)
            used=sorted(set(axioms));need(response.get('result',{}).get('isError') is False and d.get('warnings')==[] and used==rows[name],'MCP_AXIOM_MISMATCH:'+name);mcp_rows[name]=used
    finally: client.close()
    check_pins(root);need(target.read_bytes()==raw,'MCP_SOURCE_DRIFT');need(len(mcp_rows)==14,'MCP_INCOMPLETE')
    save(out/'sandbox.json',{'status':'DIRECT_AND_REAL_MCP_LOCAL_ONLY','base_expected':BASE,'source_blob':CANDIDATE_BLOB,'source_sha256':CANDIDATE_SHA,'direct_receipt_sha256':sha((out/'direct.json').read_bytes()),'direct_audit_count':18,'mcp_theorem_count':14,'mcp_axioms':mcp_rows,'independent_ci':False,'merge_authority':False})

if __name__=='__main__': main()
