#!/usr/bin/env python3
"""Qi v6.11 R5: exact parent, fresh direct Lean and actual Lean MCP."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time
import zipfile
import shutil

PARENT = "formal/KUOS/Architecture/QiC60SharedEdgeHigherTransportV6_10.lean"
PARENT_BLOB = "db0ca1c961e6e84e3f375fbf100fa496ab357ec9"
PARENT_SHA = "2a9353fdabd8134f69d1ad61f9138724cc76f3775b274af210d12e5d7c22e15b"
PARENT_OLEAN_SHA = "4ec62a3a8220856c282cd3d95efde2503f11eb9c6277af944bb80ebc71cc0012"
SOURCE = "formal/KUOS/Architecture/QiC60SharedEdgeWitnessDiagramV6_11.lean"
BLOB = "729ba599bbbfe67f5b1cd21dc433cb6fc80fa426"
SOURCE_SHA = "fc3a8a18d4f6ea275b43b492231001a891afab14d7fec847ebb8080ec8cca8b8"
NS = "KUOS.Architecture.QiC60SharedEdgeV611."
LEAN = 'leanprover/lean4:v4.30.0-rc2'
MATHLIB = '5450b53e5ddc75d46418fabb605edbf36bd0beb6'
ALLOWED = {'propext', 'Classical.choice', 'Quot.sound'}
MCP_VERSION = '0.30.0'
BASE = "ab59f97213be5802aa36e1788f1c4ec243b1620b"
BASE_TREE = "a14bb2a2a93d8e14e067a5b7e1022e467cffef96"


def need(ok, reason):
    if not ok:
        raise RuntimeError(reason)


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def blob(raw):
    return hashlib.sha1(b'blob ' + str(len(raw)).encode() + b'\0' + raw).hexdigest()


def save(path, obj):
    with path.open('x') as f:
        f.write(json.dumps(obj, sort_keys=True, indent=2, ensure_ascii=False) + '\n')


def normalize(ax):
    need(isinstance(ax, list) and all(isinstance(x, str) for x in ax), 'AXIOM_FORMAT')
    aliases = {'Classical.choice.{u}': 'Classical.choice', 'Quot.sound.{u}': 'Quot.sound'}
    result = [aliases.get(x, x) for x in ax]
    need(len(set(result)) == len(result) and set(result) <= ALLOWED, 'NONSTANDARD_OR_DUPLICATE_AXIOM')
    return sorted(result)


def inventory(raw):
    need(blob(raw) == BLOB and sha(raw) == SOURCE_SHA, 'CANDIDATE_HASH')
    s = raw.decode('utf-8')
    names = re.findall(r'(?m)^(?:def|theorem|inductive|abbrev|instance) ([sS]electedV611\w+)', s)
    thms = re.findall(r'(?m)^theorem (selectedV611\w+)', s)
    need(len(names) == len(set(names)) == 40 and len(thms) == 15, 'DECLARATION_INVENTORY')
    need(names == re.findall(r'(?m)^#print axioms ([sS]electedV611\w+)\s*$', s), 'AUDIT_INVENTORY')
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r'\b(?:sorry|admit|axiom|unsafe|native_decide)\b', without_comments_strings(s)), 'FORBIDDEN_SOURCE_TOKEN')
    return names, thms


def audits(log, names):
    need(not re.search(r'\b(?:error|warning):|\bsorryAx\b', log), 'LEAN_DIAGNOSTIC')
    found = re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])", log, re.S)
    result = {}
    for full, _, raw in found:
        if not full.startswith((NS + 'selectedV611', NS + 'SelectedV611')):
            continue
        n = full.removeprefix(NS)
        need(n in names and n not in result, 'UNKNOWN_OR_DUPLICATE_AUDIT:' + n)
        result[n] = normalize([a.strip() for a in raw.split(',') if a.strip()])
    need(set(result) == set(names), 'MISSING_AUDIT:' + str(sorted(set(names) - set(result))))
    return result


def structured(response):
    value = response.get('result')
    need(isinstance(value, dict) and value.get('isError') is False, 'MCP_ERROR')
    items = value.get('content')
    need(isinstance(items, list) and all(isinstance(x, dict) for x in items), 'MCP_CONTENT')
    texts = [x.get('text') for x in items if x.get('type') == 'text']
    need(len(texts) == 1 and isinstance(texts[0], str), 'MCP_TEXT_RESULT')
    txt = json.loads(texts[0])
    obj = value.get('structuredContent')
    need(isinstance(obj, dict), 'MCP_STRUCTURED_RESULT')
    if set(obj) == {'result'}:
        obj = obj['result']
    need(isinstance(obj, dict) and obj == txt, 'MCP_REPRESENTATION_MISMATCH')
    return obj


def diagnostics(response):
    d = structured(response)
    need(d.get('success') is True and d.get('partial') is False and d.get('timed_out') is False
         and d.get('failed_dependencies') == [] and d.get('items') == [], 'MCP_DIAGNOSTICS')
    return d


PARENT_RUN = 46838271624
PARENT_JOB = 143312027515
PARENT_HEAD = 'fb79416d1ef2904eb9387983f5508ec2742a5553'
PARENT_ART = 15583386564
PARENT_SIZE = 411797015
PARENT_ARCHIVE = '4c50fcaeb8aa9a983c056420f7ff69d905246cbf7b37d88235c993a9203b3b7c'
PARENT_SANDBOX = '4569880a1d5e5c1e5c10400edc3217ac29c354b52dab9c0c130f973e4e7b8104'
PARENT_NS = 'KUOS.Architecture.QiC60SharedEdgeV610.'
PARENT_MODULE = 'KUOS.Architecture.QiC60SharedEdgeHigherTransportV6_10'
INHERITED_GEOMETRY = {"KUOS.Architecture.QiC60GenuineIncidenceCoreV6_8":{"olean_sha256":"d369c7276f3df0d582ed762015faf1ee831ceeb0fc007b091f9a0f664c3e97c2","source_blob":"00851c28b36558c0946dea78e7a0e5c8062d0ba8","source_sha256":"a0be994814dd6121a082ff794e66a5e50a8d238c3ea2dea23e2d3b08c17cb53c"},"Kuu.F112.FaceRewrite":{"olean_sha256":"4e613e12170f00206266edea7d1874c303055fdb2e8a8e6ca0750d2a9924f20c","source_blob":"adb74230b78a4c1a412a3f3beadf44d9e8b83897","source_sha256":"6b8988c7b38055c90a03ff85cf9bb1a54dba938b8cd3062df08da1b15a490224"},"Kuu.F112.KernelEquivalence":{"olean_sha256":"075f602dc5baf910be9304e5affc4afd871bdc49dce314d29ce4ec70c1aea288","source_blob":"6ef03706e8a81d3c380896246ccf0e18e191b89d","source_sha256":"7de14123805b78d14662b708e2ae96329070e77187b924db0c406f7d2e92dfd9"},"Kuu.F112.Localization":{"olean_sha256":"2d5b0d77f51f6e2af128d11a1845efeaf7afca95894c6bfdc6e7183f7053e7d5","source_blob":"e6880da49a6d3f63a5ba2d3a19b1f5a036bf2874","source_sha256":"41006abf512b3832ecf2d6ae202d618cb441be0175d17a9bb11951368fa53e68"},"Kuu.F112.NativeAxisTraces":{"olean_sha256":"242ed5cc69ca64f5a93e7521534c3905a8f9d82776683b554138bca8b77f43bb","source_blob":"8d1894c02f31d80e23fc7698096cc660ff632f9d","source_sha256":"a32e88f4af8dbdc7f08480ce7f3c7eab64be73fdfe73ddf402823d1d21a4dcd2"},"Kuu.F112.NativeBlocks":{"olean_sha256":"ac87fa9be9bd5a98c7e5f500f0034c7870ae5dc4e3258ced0dc8851eca7e3346","source_blob":"892960b1b61bcc5e91caed25c335de881d5860c3","source_sha256":"d3e01e1d7c6ee8a2e994e82e1d59fa46bed819e187a57a0bb6cb505961e8b036"},"Kuu.F112.Overlap":{"olean_sha256":"96ac2fd739231217187a61956ef49b2a207d10ba897a7c74ca7374baf27f0322","source_blob":"d8dfd87c5003c80999af0f5f3634c284bbcb30b6","source_sha256":"88d4ce316f2c7679f909c3e32f973e6b873f7f660fdbf1017e1630bc7df4ee90"},"Kuu.F112.Physical":{"olean_sha256":"2799e21482c76f07e93305fc28e0b9f5451c926e0f09001fea1bb19ec6e320ad","source_blob":"26b68718d073ba5d9d69e9a4d7eb5f326ce9ab39","source_sha256":"78b140d2950102c4cfb2404b221212efdebc6a6d96c57da5d833d78e668f335a"},"Kuu.F112.PolygonBoundary":{"olean_sha256":"9fc56dabc0c3d8c3516c4591d7c847df577d4f7c03d563227eb000bc27dbdff2","source_blob":"d3b03bffb1d0262ecc45080383510f3795cfa964","source_sha256":"bb082f30c49323ea9a4ae5a95554897f4a92e5d37fe62eff7fcfa8b1bb1927b9"},"Kuu.F112.PolygonNativeBlocks":{"olean_sha256":"21748ee06ea355834dd5f570e3cfbf00bfe1e34ec287ff52cece6777379cb2d9","source_blob":"d280504da9c90be7fac66a535761ac4e69260abd","source_sha256":"ef73c8f72af58405b420439b4c9df7763739203431920f7d71e8a4e2f76b0f04"},"Kuu.F112.PolygonNativeC60PhysicalGaugeAtlas":{"olean_sha256":"37a6b4e4c604eccef095985bc83e13f39025a6dfc26ce035c1e0ce23f4e700a7","source_blob":"14cd46eea79c1f06663c24ab4bae5877206aa669","source_sha256":"c15d8d7b05fdae3b82e45105760a7b2b0f6695b59b2e561998f57c0dffa23570"},"Kuu.F112.PolygonNativeF45Source":{"olean_sha256":"890bc2e661bcaef1eeebe6ef69f7a8f5bbfcf082b70d101b4805a386a8cb296f","source_blob":"f3bde81f1c72040b806467f108cf93dad2458c99","source_sha256":"e1434e5ef503ae3a2a8bcfc131c73f0f1a581ab0f4abce4bf9ce9b027077201e"},"Kuu.F112.PolygonNativeF54DepthRoutes":{"olean_sha256":"b9d94c9130d541b02d40d203442499119a17fa4a3f37fbe6cfcff446f3b7baec","source_blob":"629bf71faa7f800f21b07991cafe486d1ecb5276","source_sha256":"9a77100638574a8744fc62a0a30585431906cb2b68a28b224eef887dd0137d21"},"Kuu.F112.PolygonNativeF55P89StrictHorizontalCategory":{"olean_sha256":"d1eb9e24881f5b09f7e640c5f24ac532616e45a5ae0d31295177822f65b40ab6","source_blob":"8b3f62d582d408abc55cc21788d32dea7cb6186a","source_sha256":"78d1101cb3a132b1cd043193563de55afb4aed133b8cb7bbaddbe32ac757f7da"},"Kuu.F112.PolygonNativeF55P91FullWitnessRouteQuotient":{"olean_sha256":"45174690d57832489f3ed311dca21f9c52925703e8d7b91811492cbb02cd5624","source_blob":"714a12259bc0db677e8808285cc5ec04c46cba74","source_sha256":"7599701b0b08f687afa60aae33408ff9d3e3229286382dd755ca3af8aa33c697"},"Kuu.F112.PolygonNativeF55P93AssocFourCellCoherence":{"olean_sha256":"b91a7dd97b6a00fd1ea1bf19e48ff169bf8aeaf1299ecc159785cb3ec6234aef","source_blob":"7b86558938d42c2984ae3673b6a75268ba94bb60","source_sha256":"55104d32e9fbcb474ded529e3d16d879dc8ae3fe0e4a245982f4dee8d1511814"},"Kuu.F112.PolygonNativeF55P93FourQuotientStrictInterchange":{"olean_sha256":"8e9c8feddd0e48ffce0ffecd0f7b67e6b049271e8727ad273568765ae0928710","source_blob":"70461c7b2f54582f7c23155b8aa40e585dea7d99","source_sha256":"9964b7f1395f1c5b90e3dbdcb1c0ce313ff6604d712cd756986c9115353f85a0"},"Kuu.F112.PolygonNativeF55Presented":{"olean_sha256":"8a1b46a8dd0622d04ce847e76978ae91063a7c6a0dbddad6b22592186baba01a","source_blob":"40317a59e86a57dcde95af8a7a6bf63405ac22c8","source_sha256":"6b381e6a8bb4ce47ee3763e468f1767937aa01b5212bb4fcb37e222790dfb207"},"Kuu.F112.PolygonNativeF55Square":{"olean_sha256":"fbced45b4c30c987024d03def99eb0a46a93ef1f9040ad7cd92dbccf404783fa","source_blob":"039575f44d7092bed2f1c6e46f150dd345a7a7a2","source_sha256":"203e9fcd3c8c675b8f6a9e194264b81fbcd9d9d9ee330dff309129931553ecf2"},"Kuu.F112.PolygonRawLoop":{"olean_sha256":"55c00cbcb334569c31e7e539538a11e98b15c89934c39c3fd8ec87cc2ffbc39d","source_blob":"2284228470adedba8fdcb3f5bae513c05ee6e993","source_sha256":"ca134255048a6008ca9e94fd3839d2e08c53d8eb25e0e3db9299f8b6ceeb2547"},"Kuu.F112.PolygonSource":{"olean_sha256":"130050efea04fb2eb7ca7b8e2f4943904123d72863a87e38147b77c78ab909d5","source_blob":"68534c0cc933827c5266539791dd994d517740b0","source_sha256":"a1b92411b7933eeed7f7ecbe342aed4b55554cbd85774400fa1d2f48d306a927"},"Kuu.F112.Zigzag":{"olean_sha256":"ae780cde1f2d5e50537dc80e64a7bd6920021ae5379c6111d99434c62ec7fa92","source_blob":"b6d8f1a82ca0f8dfe185be2dbbf74603a2a52ddc","source_sha256":"c9901557e52051787818b3b714a9f5261470ce9d2fff289cd6525c8dd88be30a"}}
V609_MODULE = 'KUOS.Architecture.QiC60FacewiseHigherAssemblyV6_9'
V609_LAKE = '76d238fe99ee68ed6e3e65fbb607eca1740cb08639a4664e374942056d1bdcdf'
V609_BLOB = '3ebb23e37487857d16fea380b3edbb32b4655d8a'
F40 = 'Kuu.F112.PolygonNativeF40FunctorComparison'
F40_BLOB = '5d7a25ce39befea6648226c29af658e90151d1e4'
MATHLIB_PATH = 'Mathlib/CategoryTheory/PathCategory/Basic'
MATHLIB_BLOB = '47dd7d5fe2a7cb6aeb72d481ab36b12e7243b09f'
FAILURES = {"prior_independent_archive_sha256":"1e61de5319d991e27128ca64e7637249bad71ed50855c9ab721b8b6d3705afd7","v605_r1_failure_archive_sha256":"e0d4acc0a797eebea8e84df3bf40167b9f1c58e46fbfb9b5d28a6705b43e70f3","v607_historical_olean_sha256":"6289f321609ea1e426b9ecb6f9d32367d8721b3e068a6da46476765d898ce6a1","v608_r1_failure_archive_sha256":"63e71b47e0d27d0b6a77090e68b8dabc0a81cd5584620f756838d6698c188737","v609_r1_failure_archive_sha256":"3adbd431d2112c3e2440dabc95609100fd7c8ac6ec32360ce3ad05c4a79f571b","v609_r2_failure_archive_sha256":"fa2ffcffb5c732c481d0eadfdd1b72b436afad03ac14a05d2a8e936b0f74e64b","v610_r1_failure_archive_sha256":"c4f6dea5486347c4a6756bfbaec371dd7b78aa3422e4ee61999143b00d0b0ea6","v610_r2_failure_archive_sha256":"c15a755b7c7967917e3e1dce2f5b4d57a7277c7337b9cd61170a78099a08dfa2"}

def file_sha(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()

def stream_sha(f):
    hasher=hashlib.sha256()
    for b in iter(lambda:f.read(1024*1024),b''):
        hasher.update(b)
    return hasher.hexdigest()

def main():
    p=argparse.ArgumentParser()
    for k in ('root','candidate','out'):
        p.add_argument('--'+k, required=True, type=Path)
    a=p.parse_args()
    root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    evidence=out.parent
    need(os.environ.get('GITHUB_ACTIONS')=='true','GITHUB_ACTIONS')
    vh=os.environ['GITHUB_SHA']
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),'PATH_SCOPE')
    out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    def git(*args,cwd=root):
        return subprocess.check_output(['git',*args],cwd=cwd)
    def pins():
        need(git('rev-parse','HEAD').decode().strip()==BASE and git('rev-parse','HEAD^{tree}').decode().strip()==BASE_TREE,'BASE_DRIFT')
        need((root/'lean-toolchain').read_text().strip()==LEAN,'LEAN_PIN')
        need([x['rev'] for x in json.loads((root/'lake-manifest.json').read_text())['packages'] if x['name']=='mathlib']==[MATHLIB],'MATHLIB_PIN')
        need(git('rev-parse','HEAD',cwd=root/'.lake/packages/mathlib').decode().strip()==MATHLIB,'MATHLIB_CHECKOUT')
        need(blob((root/PARENT).read_bytes())==PARENT_BLOB and sha((root/PARENT).read_bytes())==PARENT_SHA,'PARENT_SOURCE')
        subprocess.run(['git','diff','--exit-code',BASE,'--','formal','lean','lakefile.toml','lake-manifest.json','lean-toolchain'],cwd=root,check=True)
    pins()
    raw=candidate.read_bytes()
    names,thms=inventory(raw)
    need(git('rev-parse','HEAD',cwd=candidate.parent).decode().strip()==vh and git('show',vh+':'+SOURCE,cwd=candidate.parent)==raw,'CANDIDATE_COMMIT')
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need('version 4.30.0-rc2' in version,'LEAN_VERSION')
    art=c.api(f'actions/artifacts/{PARENT_ART}')
    run=c.api(f'actions/runs/{PARENT_RUN}')
    w=art['workflow_run']
    need(art['id']==PARENT_ART and art['name']=='qi-v610-r3-independent-r2-46838271624-1' and not art['expired'] and art['size_in_bytes']==PARENT_SIZE and art['digest']=='sha256:'+PARENT_ARCHIVE,'PARENT_ARTIFACT')
    need(w['id']==PARENT_RUN and w['head_sha']==PARENT_HEAD and w['repository_id']==w['head_repository_id']==c.REPO_ID,'PARENT_ARTIFACT_SCOPE')
    need(run['head_sha']==PARENT_HEAD and run['status']=='completed' and run['conclusion']=='success' and run['run_attempt']==1 and run['path'].split('@',1)[0]=='.github/workflows/qi-v610-r3-independent-r2.yml' and run['repository']['id']==run['head_repository']['id']==c.REPO_ID,'PARENT_RUN')
    jobs=c.api(f'actions/runs/{PARENT_RUN}/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'PARENT_JOB_INVENTORY')
    job=jobs['jobs'][0]
    need(job['id']==PARENT_JOB and job['head_sha']==PARENT_HEAD and job['status']=='completed' and job['conclusion']=='success','PARENT_JOB')
    steps={x['name']:x for x in job['steps']}
    for name in ('Bind candidate and frozen canonical input','Fresh independent Lean and exact replay of 18 actual MCP receipts and 43 stable input snapshots','Retain all evidence including failures'):
        need(steps[name]['status']=='completed' and steps[name]['conclusion']=='success','PARENT_STEP:'+name)
    # R4 retained R1-R3 and reduced six elaboration diagnostics to three.
    # Preserve its complete archive and verify the nested R3 evidence.
    r4_id=15593232998
    r4_run=46859367881
    r4_head='7c00ba39c1620994b5e8d2f6472fb1bdb620f478'
    r4_digest='22c8bb38bf333c5533429cd64fb1c102299ec99a205f18e46e041499e3b2e07a'
    r4_size=413570908
    r4a=c.api(f'actions/artifacts/{r4_id}')
    r4r=c.api(f'actions/runs/{r4_run}')
    r4w=r4a['workflow_run']
    need(r4a['id']==r4_id and r4a['name']=='qi-v611-r4-sandbox-46859367881-1' and not r4a['expired'] and r4a['size_in_bytes']==r4_size and r4a['digest']=='sha256:'+r4_digest,'R4_ARTIFACT')
    need(r4w['id']==r4_run and r4w['head_sha']==r4_head and r4w['repository_id']==r4w['head_repository_id']==c.REPO_ID,'R4_ARTIFACT_SCOPE')
    need(r4r['head_sha']==r4_head and r4r['status']=='completed' and r4r['conclusion']=='failure' and r4r['run_attempt']==1 and r4r['path'].split('@',1)[0]=='.github/workflows/qi-v611-r4-sandbox.yml' and r4r['repository']['id']==r4r['head_repository']['id']==c.REPO_ID,'R4_RUN')
    r4j=c.api(f'actions/runs/{r4_run}/attempts/1/jobs?per_page=100')
    need(r4j['total_count']==len(r4j['jobs'])==1 and r4j['jobs'][0]['id']==143384232842 and r4j['jobs'][0]['head_sha']==r4_head and r4j['jobs'][0]['status']=='completed' and r4j['jobs'][0]['conclusion']=='failure','R4_JOB')
    r4s={x['name']:x for x in r4j['jobs'][0]['steps']}
    need(r4s['Restore only exact transitive project dependency closure on canonical cache miss']['conclusion']=='success' and r4s['Authenticate prior evidence, audit Lake parent and execute fresh direct Lean plus actual MCP']['conclusion']=='failure' and r4s['Retain all evidence including failures']['conclusion']=='success','R4_STEPS')
    r4retained=evidence/'v611-r4-failure-retained.zip'
    c.download_zip({'artifact_id':r4_id,'artifact_digest':r4_digest,'artifact_size':r4_size},r4retained)
    need(file_sha(r4retained)==r4_digest,'R4_ARCHIVE')
    with zipfile.ZipFile(r4retained) as rz:
        need(len(rz.namelist())==len(set(rz.namelist())),'R4_DUPLICATE')
        need('validation/direct.json' not in rz.namelist() and 'validation/sandbox.json' not in rz.namelist(),'R4_NO_GREEN')
        r4cache=json.loads(rz.read('scoped-cache.json'))
        need(r4cache['status']=='QI_V611_R3_SCOPED_CACHE_RESTORED' and r4cache['canonical_head']==BASE and r4cache['canonical_tree']==BASE_TREE and r4cache['project_modules']==921 and r4cache['reused_modules']==916 and len(r4cache['rebuild_modules'])==5,'R4_CACHE_RECEIPT')
        r4parent=json.loads(rz.read('lake-parent.json'))
        need(r4parent['status']=='QI_V610_LAKE_PARENT_AUDITED' and r4parent['canonical_head']==BASE and r4parent['canonical_tree']==BASE_TREE and r4parent['validation_head']==r4_head and r4parent['audit_count']==31 and r4parent['error_warning_sorryAx']==[0,0,0] and r4parent['lake_olean_sha256']=='3ef5055b87340dd30280310183bc36c50cc4bdee1310378540e6e0f92048009d' and r4parent['v611_r3_failure_archive_sha256']=='47220a136265905cf93e3e4af2e483223b7a24776fec5b4f9e685f8a3753a101','R4_PARENT_RECEIPT')
        oldlog=rz.read('validation/direct.log')
        need(oldlog.count(b'error:')==3 and all(f':{n}:'.encode() in oldlog for n in (67,217,228)) and b'Type mismatch: After simplification' in oldlog and oldlog.count(b'unsolved goals')==2,'R4_LEAN_DIAGNOSTICS')
    save(evidence/'v611-r4-failure-job.json',r4j)
    print('QI_V611_R4_FAILURE_RETAINED',r4_digest,flush=True)
    # R3 restored the exact scoped cache and audited its parent, then
    # reported six candidate elaboration diagnostics. Preserve the complete
    # failed archive once; replay its nested earlier evidence without duplication.
    r3_id=15590008363
    r3_run=46854760528
    r3_head='32e678eef85d1fc65f690928e7195a523a577b95'
    r3_digest='47220a136265905cf93e3e4af2e483223b7a24776fec5b4f9e685f8a3753a101'
    r3_size=412819133
    r3a=c.api(f'actions/artifacts/{r3_id}')
    r3r=c.api(f'actions/runs/{r3_run}')
    r3w=r3a['workflow_run']
    need(r3a['id']==r3_id and r3a['name']=='qi-v611-r3-sandbox-46854760528-1' and not r3a['expired'] and r3a['size_in_bytes']==r3_size and r3a['digest']=='sha256:'+r3_digest,'R3_ARTIFACT')
    need(r3w['id']==r3_run and r3w['head_sha']==r3_head and r3w['repository_id']==r3w['head_repository_id']==c.REPO_ID,'R3_ARTIFACT_SCOPE')
    need(r3r['head_sha']==r3_head and r3r['status']=='completed' and r3r['conclusion']=='failure' and r3r['run_attempt']==1 and r3r['path'].split('@',1)[0]=='.github/workflows/qi-v611-r3-sandbox.yml' and r3r['repository']['id']==r3r['head_repository']['id']==c.REPO_ID,'R3_RUN')
    r3j=c.api(f'actions/runs/{r3_run}/attempts/1/jobs?per_page=100')
    need(r3j['total_count']==len(r3j['jobs'])==1 and r3j['jobs'][0]['id']==143368329180 and r3j['jobs'][0]['head_sha']==r3_head and r3j['jobs'][0]['status']=='completed' and r3j['jobs'][0]['conclusion']=='failure','R3_JOB')
    r3s={x['name']:x for x in r3j['jobs'][0]['steps']}
    need(r3s['Restore only exact transitive project dependency closure on canonical cache miss']['conclusion']=='success' and r3s['Authenticate prior evidence, audit Lake parent and execute fresh direct Lean plus actual MCP']['conclusion']=='failure' and r3s['Retain all evidence including failures']['conclusion']=='success','R3_STEPS')
    r3retained=evidence.parent/('v611-r5-r3-replay-'+vh+'.zip')
    with zipfile.ZipFile(r4retained) as rz:
        info=rz.getinfo('v611-r3-failure-retained.zip')
        need(not info.is_dir() and info.file_size==r3_size,'R4_NESTED_R3_SIZE')
        with rz.open(info) as f,r3retained.open('xb') as g:shutil.copyfileobj(f,g)
    need(file_sha(r3retained)==r3_digest,'R3_ARCHIVE')
    with zipfile.ZipFile(r3retained) as rz:
        need(len(rz.namelist())==len(set(rz.namelist())),'R3_DUPLICATE')
        need('validation/direct.json' not in rz.namelist() and 'validation/sandbox.json' not in rz.namelist(),'R3_NO_GREEN')
        r3cache=json.loads(rz.read('scoped-cache.json'))
        need(r3cache['status']=='QI_V611_R3_SCOPED_CACHE_RESTORED' and r3cache['canonical_head']==BASE and r3cache['canonical_tree']==BASE_TREE and r3cache['project_modules']==921 and r3cache['reused_modules']==916 and len(r3cache['rebuild_modules'])==5 and len(r3cache['missing_artifact_modules'])==2,'R3_CACHE_RECEIPT')
        r3parent=json.loads(rz.read('lake-parent.json'))
        need(r3parent['status']=='QI_V610_LAKE_PARENT_AUDITED' and r3parent['canonical_head']==BASE and r3parent['canonical_tree']==BASE_TREE and r3parent['validation_head']==r3_head and r3parent['audit_count']==31 and r3parent['error_warning_sorryAx']==[0,0,0] and r3parent['lake_olean_sha256']=='3ef5055b87340dd30280310183bc36c50cc4bdee1310378540e6e0f92048009d','R3_PARENT_RECEIPT')
        oldlog=rz.read('validation/direct.log')
        need(oldlog.count(b'error:')==6 and all(f':{n}:'.encode() in oldlog for n in (65,79,91,93,209,220)) and b"'change' tactic failed" in oldlog and b'Application type mismatch' in oldlog and b'Invalid target:' in oldlog,'R3_LEAN_DIAGNOSTICS')
    save(evidence/'v611-r3-failure-job.json',r3j)
    print('QI_V611_R3_FAILURE_RETAINED',r3_digest,flush=True)
    def replay_member(name,size,digest):
        p=evidence.parent/('v611-r4-replay-'+vh+'-'+name)
        with zipfile.ZipFile(r3retained) as rz:
            info=rz.getinfo(name)
            need(not info.is_dir() and info.file_size==size,'NESTED_SIZE:'+name)
            with rz.open(info) as f,p.open('xb') as g:shutil.copyfileobj(f,g)
        need(file_sha(p)==digest,'NESTED_DIGEST:'+name)
        return p
    # R2 stopped before direct Lean: authenticate and retain the exact
    # dependency-closure evidence, including the missing artifact diagnostic.
    r2_id=15590113943
    r2_run=46852896158
    r2_head='f25f8dba6019760523d1b63b41842b1dd5c2240d'
    r2_digest='4305aca4b44e8e0283da9644ad05fb7ee336474a58b2e850cc73d117ec987b31'
    r2_size=89301
    r2a=c.api(f'actions/artifacts/{r2_id}')
    r2r=c.api(f'actions/runs/{r2_run}')
    r2w=r2a['workflow_run']
    need(r2a['id']==r2_id and r2a['name']=='qi-v611-r2-sandbox-46852896158-1' and not r2a['expired'] and r2a['size_in_bytes']==r2_size and r2a['digest']=='sha256:'+r2_digest,'R2_ARTIFACT')
    need(r2w['id']==r2_run and r2w['head_sha']==r2_head and r2w['repository_id']==r2w['head_repository_id']==c.REPO_ID,'R2_ARTIFACT_SCOPE')
    need(r2r['head_sha']==r2_head and r2r['status']=='completed' and r2r['conclusion']=='failure' and r2r['run_attempt']==1 and r2r['path'].split('@',1)[0]=='.github/workflows/qi-v611-r2-sandbox.yml' and r2r['repository']['id']==r2r['head_repository']['id']==c.REPO_ID,'R2_RUN')
    r2j=c.api(f'actions/runs/{r2_run}/attempts/1/jobs?per_page=100')
    need(r2j['total_count']==len(r2j['jobs'])==1 and r2j['jobs'][0]['id']==143361903720 and r2j['jobs'][0]['head_sha']==r2_head and r2j['jobs'][0]['status']=='completed' and r2j['jobs'][0]['conclusion']=='failure','R2_JOB')
    r2s={x['name']:x for x in r2j['jobs'][0]['steps']}
    need(r2s['Restore only exact transitive project dependency closure on canonical cache miss']['conclusion']=='failure' and r2s['Authenticate prior evidence, audit Lake parent and execute fresh direct Lean plus actual MCP']['conclusion']=='skipped' and r2s['Retain all evidence including failures']['conclusion']=='success','R2_STEPS')
    r2retained=replay_member('v611-r2-failure-retained.zip',r2_size,r2_digest)
    need(file_sha(r2retained)==r2_digest,'R2_ARCHIVE')
    with zipfile.ZipFile(r2retained) as rz:
        need(len(rz.namelist())==len(set(rz.namelist())),'R2_DUPLICATE')
        need('validation/direct.json' not in rz.namelist() and 'validation/sandbox.json' not in rz.namelist() and 'scoped-cache.json' not in rz.namelist(),'R2_NO_GREEN')
        r2p=json.loads(rz.read('closure-plan.json'))
        need(r2p['status']=='QI_V611_R2_SCOPED_CACHE_INPUTS' and r2p['canonical_head']==BASE and r2p['canonical_tree']==BASE_TREE and len(r2p['project_graph'])==921 and len(r2p['reusable'])==918 and len(r2p['rebuild'])==3,'R2_CLOSURE_PLAN')
        need(b'MISSING_CERTIFIED_MODULE:KUOS.DependentOriginationC60KuuNontrivialPhysicalStarSourceFunctorV5_264' in rz.read('scoped-cache.log'),'R2_DIAGNOSTIC')
    r2retained.unlink()
    save(evidence/'v611-r2-failure-job.json',r2j)
    print('QI_V611_R2_FAILURE_RETAINED',r2_digest,flush=True)
    # R1 timed out in Lake parent build. Authenticate and preserve it once,
    # then replay its nested, exact v6.10 independent archive.
    r1_id=15589326757
    r1_run=46845982141
    r1_head='360be02861b30e5fbc07b310510474f58621d47c'
    r1_digest='4cabaa54067e1727b5d6d98c1431ce6cd7a58dfcf85d96eb88b830dd2adf2ad2'
    r1_size=411978546
    ra=c.api(f'actions/artifacts/{r1_id}')
    rr=c.api(f'actions/runs/{r1_run}')
    rw=ra['workflow_run']
    need(ra['id']==r1_id and ra['name']=='qi-v611-r1-sandbox-46845982141-1' and not ra['expired'] and ra['size_in_bytes']==r1_size and ra['digest']=='sha256:'+r1_digest,'R1_ARTIFACT')
    need(rw['id']==r1_run and rw['head_sha']==r1_head and rw['repository_id']==rw['head_repository_id']==c.REPO_ID,'R1_ARTIFACT_SCOPE')
    need(rr['head_sha']==r1_head and rr['status']=='completed' and rr['conclusion']=='cancelled' and rr['run_attempt']==1 and rr['path'].split('@',1)[0]=='.github/workflows/qi-v611-r1-sandbox.yml' and rr['repository']['id']==rr['head_repository']['id']==c.REPO_ID,'R1_RUN')
    rj=c.api(f'actions/runs/{r1_run}/attempts/1/jobs?per_page=100')
    need(rj['total_count']==len(rj['jobs'])==1 and rj['jobs'][0]['id']==143338245185 and rj['jobs'][0]['conclusion']=='cancelled','R1_JOB')
    rs={x['name']:x for x in rj['jobs'][0]['steps']}
    need(rs['Authenticate prior evidence, audit Lake parent and execute fresh direct Lean plus actual MCP']['conclusion']=='cancelled' and rs['Retain all evidence including failures']['conclusion']=='success','R1_STEPS')
    retained=replay_member('v611-r1-interruption-retained.zip',r1_size,r1_digest)
    need(file_sha(retained)==r1_digest,'R1_ARCHIVE')
    archive=evidence.parent/('v611-r2-parent-replay-'+vh+'.zip')
    with zipfile.ZipFile(retained) as rz:
        need(len(rz.namelist())==len(set(rz.namelist())),'R1_DUPLICATE')
        need('validation/direct.json' not in rz.namelist() and 'validation/sandbox.json' not in rz.namelist(),'R1_NO_GREEN')
        need(rz.getinfo('v610-independent-retained.zip').file_size==PARENT_SIZE,'R1_PARENT_SIZE')
        with rz.open('v610-independent-retained.zip') as f,archive.open('xb') as g:shutil.copyfileobj(f,g)
    retained.unlink()
    need(file_sha(archive)==PARENT_ARCHIVE,'R1_PARENT_ARCHIVE')
    save(evidence/'v611-r1-interruption-job.json',rj)
    print('QI_V611_R1_INTERRUPTION_RETAINED',r1_digest,flush=True)
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),'PARENT_DUPLICATE')
        receipt_raw=z.read('validation/independent.json')
        pr=json.loads(receipt_raw)
        need(pr['status']=='QI_V610_R3_INDEPENDENT_LEAN_GREEN' and pr['validation_head']==PARENT_HEAD and pr['canonical_head']=='8edd6426158b060d7743da10cd6a3ab4afe4117a' and pr['canonical_tree']=='2c820f60fe57d4475a65e0daccd6f764faca7ff9','PARENT_RECEIPT_SCOPE')
        need(pr['source_blob']==PARENT_BLOB and pr['source_sha256']==PARENT_SHA and pr['olean_sha256']==PARENT_OLEAN_SHA and pr['fresh_independent_direct'] is True and pr['olean_bytes_equal'] is True,'PARENT_SOURCE_RECEIPT')
        need(pr['direct_audit_count']==31 and pr['replayed_actual_mcp_audit_count']==18 and pr['stable_input_snapshots_replayed']==43 and pr['parent_audit_count']==30 and pr['error_warning_sorryAx']==[0,0,0] and pr['fresh_mcp_calls']==0,'PARENT_AUDITS')
        need(pr['geometry_dependencies']==INHERITED_GEOMETRY and pr['lake_parent_olean_sha256']==V609_LAKE and pr['historical_f125_concrete_transport']=='BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS','PARENT_GEOMETRY')
        need(all(pr[k]==v for k,v in FAILURES.items()),'PARENT_FAILURE_LINEAGE')
        need(sha(z.read('validation/candidate.olean'))==PARENT_OLEAN_SHA,'PARENT_STANDALONE')
        need(pr['sandbox_archive_sha256']==PARENT_SANDBOX,'PARENT_SANDBOX_RECEIPT')
        with z.open('validation/sandbox-retained.zip') as f:
            need(stream_sha(f)==PARENT_SANDBOX,'PARENT_SANDBOX_BYTES')
        need(b'46838097200' in z.read('prior-verifier-failure.txt'),'PARENT_VERIFIER_FAILURE')
    archive.unlink()
    r3retained.unlink()
    (evidence/'v610-standalone-receipt.json').write_bytes(receipt_raw)
    save(evidence/'v610-independent-job.json',jobs)
    with (evidence/'lake-parent-build.log').open('x') as f:
        build=subprocess.Popen(['lake','build',PARENT_MODULE,F40],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1)
        for line in build.stdout:
            f.write(line);f.flush()
            print(line,end='',flush=True)
        build.wait()
    need(build.returncode==0,'PARENT_BUILD')
    parent=root/('.lake/build/lib/lean/'+PARENT_MODULE.replace('.','/')+'.olean')
    need(parent.is_file(),'LAKE_PARENT_MISSING')
    parent_hash=file_sha(parent)
    need(parent_hash==r3parent['lake_olean_sha256'],'R3_LAKE_PARENT_HASH_DRIFT')
    parent_names=re.findall(r'(?m)^#print axioms ([sS]electedV610\w+)\s*$',(root/PARENT).read_text())
    need(len(parent_names)==len(set(parent_names))==31 and set(parent_names)==set(pr['axioms']),'PARENT_NAMES')
    audit=evidence/'AuditLakeParentV610.lean'
    audit.write_text('import '+PARENT_MODULE+'\n'+'\n'.join('#print axioms '+PARENT_NS+n for n in parent_names)+'\n')
    proc=subprocess.run(['lake','env','lean','-DwarningAsError=true','-Dweak.sorryAsError=true',str(audit)],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    (evidence/'lake-parent-audit.log').write_text(proc.stdout)
    print(proc.stdout,flush=True)
    need(proc.returncode==0 and not re.search(r'\b(?:error|warning):|\bsorryAx\b',proc.stdout),'PARENT_AUDIT_DIAGNOSTIC')
    parent_rows={}
    for full,_,ax in re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])",proc.stdout,re.S):
        if full.startswith(PARENT_NS):
            n=full.removeprefix(PARENT_NS)
            need(n in parent_names and n not in parent_rows,'PARENT_AUDIT_NAME')
            parent_rows[n]=normalize([v.strip() for v in ax.split(',') if v.strip()])
    need(parent_rows==pr['axioms'],'PARENT_AUDIT_EXACT')
    def module_snapshot(module):
        stem=module.replace('.','/')
        src=root/('formal/'+stem+'.lean')
        ole=root/('.lake/build/lib/lean/'+stem+'.olean')
        need(src.is_file() and ole.is_file(),'MODULE_MISSING:'+module)
        return {'source_blob':blob(src.read_bytes()),'source_sha256':file_sha(src),'olean_sha256':file_sha(ole)}
    def mathlib_snapshot():
        m=root/'.lake/packages/mathlib'
        src=m/(MATHLIB_PATH+'.lean')
        ole=m/('.lake/build/lib/lean/'+MATHLIB_PATH+'.olean')
        need(src.is_file() and ole.is_file(),'MATHLIB_PATH_MODULE')
        row={'source_blob':blob(src.read_bytes()),'source_sha256':file_sha(src),'olean_sha256':file_sha(ole)}
        need(row['source_blob']==MATHLIB_BLOB,'MATHLIB_PATH_BLOB')
        return row
    def geometry_snapshot():
        obs={module:module_snapshot(module) for module in INHERITED_GEOMETRY}
        need(obs==INHERITED_GEOMETRY,'INHERITED_GEOMETRY_DRIFT')
        obs[V609_MODULE]=module_snapshot(V609_MODULE)
        need(obs[V609_MODULE]['source_blob']==V609_BLOB and obs[V609_MODULE]['olean_sha256']==V609_LAKE,'V609_LAKE_DRIFT')
        obs[F40]=module_snapshot(F40)
        need(obs[F40]['source_blob']==F40_BLOB,'F40_SOURCE_DRIFT')
        need(len(obs)==24,'GEOMETRY_INVENTORY')
        return obs
    geometry=geometry_snapshot()
    mathlib_path=mathlib_snapshot()
    need(geometry==r3parent['geometry_dependencies']==r4parent['geometry_dependencies'] and mathlib_path==r3parent['mathlib_path_dependency']==r4parent['mathlib_path_dependency'],'R3_R4_DEPENDENCY_DRIFT')
    parent_receipt={'status':'QI_V610_LAKE_PARENT_AUDITED','canonical_head':BASE,'canonical_tree':BASE_TREE,'validation_head':vh,'source_blob':PARENT_BLOB,'source_sha256':PARENT_SHA,'standalone_olean_sha256':PARENT_OLEAN_SHA,'lake_olean_sha256':parent_hash,'byte_equal_to_standalone':parent_hash==PARENT_OLEAN_SHA,'audit_count':31,'axioms':parent_rows,'audit_log_sha256':file_sha(evidence/'lake-parent-audit.log'),'prior_independent_archive_sha256':PARENT_ARCHIVE,'prior_failure_lineage':FAILURES,'v611_r1_interruption_archive_sha256':r1_digest,'v611_r2_failure_archive_sha256':r2_digest,'v611_r3_failure_archive_sha256':r3_digest,'v611_r4_failure_archive_sha256':r4_digest,'geometry_dependencies':geometry,'mathlib_path_dependency':mathlib_path,'lean_version':version,'error_warning_sorryAx':[0,0,0],'proof_authority':False,'merge_authority':False}
    save(evidence/'lake-parent.json',parent_receipt)
    print('QI_V610_LAKE_PARENT_AUDITED',json.dumps(parent_receipt,sort_keys=True),flush=True)
    pins()
    target=root/SOURCE
    need(not target.exists(),'OVERWRITE_FORBIDDEN')
    with target.open('xb') as f:f.write(raw)
    def stable(stage):
        obs={'stage':stage,'source_sha256':file_sha(target),'candidate_sha256':file_sha(candidate),'parent_olean_sha256':file_sha(parent),'geometry_dependencies':geometry_snapshot(),'mathlib_path_dependency':mathlib_snapshot()}
        save(out/('inputs-'+stage+'.json'),obs)
        need(obs['source_sha256']==obs['candidate_sha256']==SOURCE_SHA and obs['parent_olean_sha256']==parent_hash and obs['geometry_dependencies']==geometry and obs['mathlib_path_dependency']==mathlib_path,'INPUT_DRIFT:'+stage)
    stable('before-direct')
    result=out/'candidate.olean'
    start=time.monotonic()
    with (out/'direct.log').open('x') as f:
        proc=subprocess.run(['lake','env','lean','-DwarningAsError=true','-Dweak.sorryAsError=true','-o',str(result),SOURCE],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    dt=time.monotonic()-start
    log=(out/'direct.log').read_text()
    print(log,flush=True)
    need(proc.returncode==0 and result.is_file(),'DIRECT_LEAN_FAILED')
    rows=audits(log,names)
    stable('after-direct')
    direct={'status':'QI_V611_R5_DIRECT_LOCAL_ONLY','base':BASE,'base_tree':BASE_TREE,'validation_head':vh,'source_blob':BLOB,'source_sha256':SOURCE_SHA,'parent_blob':PARENT_BLOB,'parent_olean_sha256':parent_hash,'lean_version':version,'parent_receipt_sha256':file_sha(evidence/'lake-parent.json'),'direct_seconds':dt,'axioms':rows,'olean_sha256':file_sha(result),'independent_ci':False,'merge_authority':False}
    save(out/'direct.json',direct)
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,call_tool,tool_map,DISABLED_DURING_PROBE,server_version
    cmd=['uvx','--from',f'lean-lsp-mcp=={MCP_VERSION}','lean-lsp-mcp','--transport','stdio']
    version_mcp=server_version(cmd[:-2],root)
    env={'LEAN_PROJECT_PATH':str(root),'LEAN_LOG_LEVEL':'NONE','LEAN_MCP_DISABLED_TOOLS':DISABLED_DURING_PROBE,'LEAN_MCP_SCRATCH_SLOTS':'1'}
    mp={}
    start=time.monotonic()
    stable('before-mcp')
    client=MCPClient(cmd,cwd=root,env=env,timeout_seconds=240)
    try:
        init=client.request('initialize',{'protocolVersion':PROTOCOL_VERSION,'capabilities':{},'clientInfo':{'name':'Qi-v611-R5','version':'1'}})
        save(out/'mcp-initialize.json',init)
        need(init['result']['serverInfo']['version']==MCP_VERSION,'MCP_VERSION')
        client.notify('notifications/initialized')
        tools=tool_map(client.request('tools/list'))
        need({'lean_diagnostic_messages','lean_verify'}<=set(tools),'MCP_TOOLS')
        stable('mcp-initialized')
        for severity in ('error','warning'):
            r=call_tool(client,'lean_diagnostic_messages',{'file_path':SOURCE,'timeout_s':180,'severity':severity})
            save(out/f'mcp-diagnostics-{severity}.json',r)
            diagnostics(r)
            stable('mcp-diagnostics-'+severity)
        for i,n in enumerate(thms):
            stable(f'mcp-before-{i:02d}')
            r=call_tool(client,'lean_verify',{'file_path':SOURCE,'theorem_name':NS+n,'scan_source':False})
            save(out/f'mcp-verify-{i:02d}.json',r)
            d=structured(r)
            mp[n]=normalize(d.get('axioms'))
            need(d.get('warnings')==[] and mp[n]==rows[n],'MCP_AXIOM_MISMATCH:'+n)
            stable(f'mcp-after-{i:02d}')
            print('QI_V611_MCP_AXIOMS',n,json.dumps(mp[n]),flush=True)
    finally:
        client.close()
    mt=time.monotonic()-start
    pins()
    stable('final')
    need(len(mp)==15 and set(mp)==set(thms),'MCP_INCOMPLETE')
    receipt={'status':'QI_V611_R5_SANDBOX_GREEN','canonical_head':BASE,'canonical_tree':BASE_TREE,'validation_head':vh,'source_blob':BLOB,'source_sha256':SOURCE_SHA,'parent_olean_sha256':parent_hash,'olean_sha256':file_sha(result),'parent_receipt_sha256':file_sha(evidence/'lake-parent.json'),'standalone_parent_olean_sha256':PARENT_OLEAN_SHA,'direct_receipt_sha256':file_sha(out/'direct.json'),'direct_seconds':dt,'mcp_seconds':mt,'direct_audit_count':len(rows),'mcp_theorem_count':len(mp),'mcp_axioms':mp,'mcp_version':version_mcp,'error_warning_sorryAx':[0,0,0],'prior_independent_archive_sha256':PARENT_ARCHIVE,'prior_failure_lineage':FAILURES,'v611_r1_interruption_archive_sha256':r1_digest,'v611_r2_failure_archive_sha256':r2_digest,'v611_r3_failure_archive_sha256':r3_digest,'v611_r4_failure_archive_sha256':r4_digest,'geometry_dependencies':geometry,'mathlib_path_dependency':mathlib_path,'scope':'SHARED_EDGE_SUPPORTED_FREE_WITNESS_SPAN','historical_f125_concrete_transport':'BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS','independent_ci':False,'merge_authority':False}
    save(out/'sandbox.json',receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)

if __name__=='__main__':main()
