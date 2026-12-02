#!/usr/bin/env python3
"""Independent R5 Lean compile and exact receipt replay; no merge authority."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time
import zipfile
import qi_v611_r5_sandbox as s

BASE=s.BASE
TREE=s.BASE_TREE
HEAD='692dee447a94c753f707b0ff0a0228823124d37f'
SANDBOX_TREE='985c7e4b9b0bfbfb2fb0c73e338b16d5ad95fe8a'
BRANCH='validation/qi-v611-r5-20261202'
RUN=46860723261
JOB=143388988987
ART=15594700929
SIZE=414555208
ARCHIVE='75d8ba904fcd3daa41c9feba3f8bfec409ecd552f14c636b7e44aaf2c7b71c82'
EXPECTED=json.loads("{\"canonical_head\":\"ab59f97213be5802aa36e1788f1c4ec243b1620b\",\"canonical_tree\":\"a14bb2a2a93d8e14e067a5b7e1022e467cffef96\",\"direct_audit_count\":40,\"direct_receipt_sha256\":\"98d5c297d8e153cb3b9329000512f3a388f19c6db94fd9d77170e16ab1824308\",\"direct_seconds\":5.224468760999969,\"error_warning_sorryAx\":[0,0,0],\"geometry_dependencies\":{\"KUOS.Architecture.QiC60FacewiseHigherAssemblyV6_9\":{\"olean_sha256\":\"76d238fe99ee68ed6e3e65fbb607eca1740cb08639a4664e374942056d1bdcdf\",\"source_blob\":\"3ebb23e37487857d16fea380b3edbb32b4655d8a\",\"source_sha256\":\"2d769fcafc6ee486c7d521e0409e8fe5eb1c366b12ada057a9c8827cf7292ef1\"},\"KUOS.Architecture.QiC60GenuineIncidenceCoreV6_8\":{\"olean_sha256\":\"d369c7276f3df0d582ed762015faf1ee831ceeb0fc007b091f9a0f664c3e97c2\",\"source_blob\":\"00851c28b36558c0946dea78e7a0e5c8062d0ba8\",\"source_sha256\":\"a0be994814dd6121a082ff794e66a5e50a8d238c3ea2dea23e2d3b08c17cb53c\"},\"Kuu.F112.FaceRewrite\":{\"olean_sha256\":\"4e613e12170f00206266edea7d1874c303055fdb2e8a8e6ca0750d2a9924f20c\",\"source_blob\":\"adb74230b78a4c1a412a3f3beadf44d9e8b83897\",\"source_sha256\":\"6b8988c7b38055c90a03ff85cf9bb1a54dba938b8cd3062df08da1b15a490224\"},\"Kuu.F112.KernelEquivalence\":{\"olean_sha256\":\"075f602dc5baf910be9304e5affc4afd871bdc49dce314d29ce4ec70c1aea288\",\"source_blob\":\"6ef03706e8a81d3c380896246ccf0e18e191b89d\",\"source_sha256\":\"7de14123805b78d14662b708e2ae96329070e77187b924db0c406f7d2e92dfd9\"},\"Kuu.F112.Localization\":{\"olean_sha256\":\"2d5b0d77f51f6e2af128d11a1845efeaf7afca95894c6bfdc6e7183f7053e7d5\",\"source_blob\":\"e6880da49a6d3f63a5ba2d3a19b1f5a036bf2874\",\"source_sha256\":\"41006abf512b3832ecf2d6ae202d618cb441be0175d17a9bb11951368fa53e68\"},\"Kuu.F112.NativeAxisTraces\":{\"olean_sha256\":\"242ed5cc69ca64f5a93e7521534c3905a8f9d82776683b554138bca8b77f43bb\",\"source_blob\":\"8d1894c02f31d80e23fc7698096cc660ff632f9d\",\"source_sha256\":\"a32e88f4af8dbdc7f08480ce7f3c7eab64be73fdfe73ddf402823d1d21a4dcd2\"},\"Kuu.F112.NativeBlocks\":{\"olean_sha256\":\"ac87fa9be9bd5a98c7e5f500f0034c7870ae5dc4e3258ced0dc8851eca7e3346\",\"source_blob\":\"892960b1b61bcc5e91caed25c335de881d5860c3\",\"source_sha256\":\"d3e01e1d7c6ee8a2e994e82e1d59fa46bed819e187a57a0bb6cb505961e8b036\"},\"Kuu.F112.Overlap\":{\"olean_sha256\":\"96ac2fd739231217187a61956ef49b2a207d10ba897a7c74ca7374baf27f0322\",\"source_blob\":\"d8dfd87c5003c80999af0f5f3634c284bbcb30b6\",\"source_sha256\":\"88d4ce316f2c7679f909c3e32f973e6b873f7f660fdbf1017e1630bc7df4ee90\"},\"Kuu.F112.Physical\":{\"olean_sha256\":\"2799e21482c76f07e93305fc28e0b9f5451c926e0f09001fea1bb19ec6e320ad\",\"source_blob\":\"26b68718d073ba5d9d69e9a4d7eb5f326ce9ab39\",\"source_sha256\":\"78b140d2950102c4cfb2404b221212efdebc6a6d96c57da5d833d78e668f335a\"},\"Kuu.F112.PolygonBoundary\":{\"olean_sha256\":\"9fc56dabc0c3d8c3516c4591d7c847df577d4f7c03d563227eb000bc27dbdff2\",\"source_blob\":\"d3b03bffb1d0262ecc45080383510f3795cfa964\",\"source_sha256\":\"bb082f30c49323ea9a4ae5a95554897f4a92e5d37fe62eff7fcfa8b1bb1927b9\"},\"Kuu.F112.PolygonNativeBlocks\":{\"olean_sha256\":\"21748ee06ea355834dd5f570e3cfbf00bfe1e34ec287ff52cece6777379cb2d9\",\"source_blob\":\"d280504da9c90be7fac66a535761ac4e69260abd\",\"source_sha256\":\"ef73c8f72af58405b420439b4c9df7763739203431920f7d71e8a4e2f76b0f04\"},\"Kuu.F112.PolygonNativeC60PhysicalGaugeAtlas\":{\"olean_sha256\":\"37a6b4e4c604eccef095985bc83e13f39025a6dfc26ce035c1e0ce23f4e700a7\",\"source_blob\":\"14cd46eea79c1f06663c24ab4bae5877206aa669\",\"source_sha256\":\"c15d8d7b05fdae3b82e45105760a7b2b0f6695b59b2e561998f57c0dffa23570\"},\"Kuu.F112.PolygonNativeF40FunctorComparison\":{\"olean_sha256\":\"d954e3a7d0d6516213949f15ea1f998c94089267301bae68a248987ab9f4b121\",\"source_blob\":\"5d7a25ce39befea6648226c29af658e90151d1e4\",\"source_sha256\":\"8f4b2d8ef8cd348a468024f2ed37e8ec873f5d064c943553e2b34c2a531da0ee\"},\"Kuu.F112.PolygonNativeF45Source\":{\"olean_sha256\":\"890bc2e661bcaef1eeebe6ef69f7a8f5bbfcf082b70d101b4805a386a8cb296f\",\"source_blob\":\"f3bde81f1c72040b806467f108cf93dad2458c99\",\"source_sha256\":\"e1434e5ef503ae3a2a8bcfc131c73f0f1a581ab0f4abce4bf9ce9b027077201e\"},\"Kuu.F112.PolygonNativeF54DepthRoutes\":{\"olean_sha256\":\"b9d94c9130d541b02d40d203442499119a17fa4a3f37fbe6cfcff446f3b7baec\",\"source_blob\":\"629bf71faa7f800f21b07991cafe486d1ecb5276\",\"source_sha256\":\"9a77100638574a8744fc62a0a30585431906cb2b68a28b224eef887dd0137d21\"},\"Kuu.F112.PolygonNativeF55P89StrictHorizontalCategory\":{\"olean_sha256\":\"d1eb9e24881f5b09f7e640c5f24ac532616e45a5ae0d31295177822f65b40ab6\",\"source_blob\":\"8b3f62d582d408abc55cc21788d32dea7cb6186a\",\"source_sha256\":\"78d1101cb3a132b1cd043193563de55afb4aed133b8cb7bbaddbe32ac757f7da\"},\"Kuu.F112.PolygonNativeF55P91FullWitnessRouteQuotient\":{\"olean_sha256\":\"45174690d57832489f3ed311dca21f9c52925703e8d7b91811492cbb02cd5624\",\"source_blob\":\"714a12259bc0db677e8808285cc5ec04c46cba74\",\"source_sha256\":\"7599701b0b08f687afa60aae33408ff9d3e3229286382dd755ca3af8aa33c697\"},\"Kuu.F112.PolygonNativeF55P93AssocFourCellCoherence\":{\"olean_sha256\":\"b91a7dd97b6a00fd1ea1bf19e48ff169bf8aeaf1299ecc159785cb3ec6234aef\",\"source_blob\":\"7b86558938d42c2984ae3673b6a75268ba94bb60\",\"source_sha256\":\"55104d32e9fbcb474ded529e3d16d879dc8ae3fe0e4a245982f4dee8d1511814\"},\"Kuu.F112.PolygonNativeF55P93FourQuotientStrictInterchange\":{\"olean_sha256\":\"8e9c8feddd0e48ffce0ffecd0f7b67e6b049271e8727ad273568765ae0928710\",\"source_blob\":\"70461c7b2f54582f7c23155b8aa40e585dea7d99\",\"source_sha256\":\"9964b7f1395f1c5b90e3dbdcb1c0ce313ff6604d712cd756986c9115353f85a0\"},\"Kuu.F112.PolygonNativeF55Presented\":{\"olean_sha256\":\"8a1b46a8dd0622d04ce847e76978ae91063a7c6a0dbddad6b22592186baba01a\",\"source_blob\":\"40317a59e86a57dcde95af8a7a6bf63405ac22c8\",\"source_sha256\":\"6b381e6a8bb4ce47ee3763e468f1767937aa01b5212bb4fcb37e222790dfb207\"},\"Kuu.F112.PolygonNativeF55Square\":{\"olean_sha256\":\"fbced45b4c30c987024d03def99eb0a46a93ef1f9040ad7cd92dbccf404783fa\",\"source_blob\":\"039575f44d7092bed2f1c6e46f150dd345a7a7a2\",\"source_sha256\":\"203e9fcd3c8c675b8f6a9e194264b81fbcd9d9d9ee330dff309129931553ecf2\"},\"Kuu.F112.PolygonRawLoop\":{\"olean_sha256\":\"55c00cbcb334569c31e7e539538a11e98b15c89934c39c3fd8ec87cc2ffbc39d\",\"source_blob\":\"2284228470adedba8fdcb3f5bae513c05ee6e993\",\"source_sha256\":\"ca134255048a6008ca9e94fd3839d2e08c53d8eb25e0e3db9299f8b6ceeb2547\"},\"Kuu.F112.PolygonSource\":{\"olean_sha256\":\"130050efea04fb2eb7ca7b8e2f4943904123d72863a87e38147b77c78ab909d5\",\"source_blob\":\"68534c0cc933827c5266539791dd994d517740b0\",\"source_sha256\":\"a1b92411b7933eeed7f7ecbe342aed4b55554cbd85774400fa1d2f48d306a927\"},\"Kuu.F112.Zigzag\":{\"olean_sha256\":\"ae780cde1f2d5e50537dc80e64a7bd6920021ae5379c6111d99434c62ec7fa92\",\"source_blob\":\"b6d8f1a82ca0f8dfe185be2dbbf74603a2a52ddc\",\"source_sha256\":\"c9901557e52051787818b3b714a9f5261470ce9d2fff289cd6525c8dd88be30a\"}},\"historical_f125_concrete_transport\":\"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS\",\"independent_ci\":false,\"mathlib_path_dependency\":{\"olean_sha256\":\"e64d46eb7d9b83c8c527c5610751cf7e91a41da6425895da4fb8313c57ec549d\",\"source_blob\":\"47dd7d5fe2a7cb6aeb72d481ab36b12e7243b09f\",\"source_sha256\":\"98da5237c15bfd8b96e0d0bb5282d0d4fbd0ac6ca58120d757f4411eb0b6b89a\"},\"mcp_axioms\":{\"selectedV611AxesComposite\":[\"Classical.choice\",\"Quot.sound\",\"propext\"],\"selectedV611AxesDistinct\":[\"Classical.choice\",\"Quot.sound\",\"propext\"],\"selectedV611BothP89\":[\"Classical.choice\",\"Quot.sound\",\"propext\"],\"selectedV611BothP93\":[\"Classical.choice\",\"Quot.sound\",\"propext\"],\"selectedV611CommonEdge\":[\"Classical.choice\",\"Quot.sound\",\"propext\"],\"selectedV611CommonEndpoint\":[\"Classical.choice\",\"Quot.sound\",\"propext\"],\"selectedV611FlagVertices\":[\"Classical.choice\",\"Quot.sound\",\"propext\"],\"selectedV611P89CompWitness\":[\"Classical.choice\",\"Quot.sound\",\"propext\"],\"selectedV611P89Raw_map\":[\"Classical.choice\",\"Quot.sound\",\"propext\"],\"selectedV611P93CompWitness\":[\"Classical.choice\",\"Quot.sound\",\"propext\"],\"selectedV611P93Raw_map\":[\"Classical.choice\",\"Quot.sound\",\"propext\"],\"selectedV611PhysicalSupport\":[\"Classical.choice\",\"Quot.sound\",\"propext\"],\"selectedV611RouteObj_injective\":[\"Classical.choice\",\"Quot.sound\",\"propext\"],\"selectedV611Routes_ne\":[\"Classical.choice\",\"Quot.sound\",\"propext\"],\"selectedV611Support\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},\"mcp_seconds\":29.904317701999958,\"mcp_theorem_count\":15,\"mcp_version\":\"lean-lsp-mcp 0.30.0\\n\\nDownloading cryptography (4.7MiB)\\nDownloading pydantic-core (2.2MiB)\\nDownloading pygments (1.2MiB)\\n Downloaded pygments\\n Downloaded pydantic-core\\n Downloaded cryptography\\nInstalled 43 packages in 15ms\",\"merge_authority\":false,\"olean_sha256\":\"9339fd5c8aade82e4c64c88fe8bde12ee8227a01720dfc658b0e0c81e9eba2e5\",\"parent_olean_sha256\":\"3ef5055b87340dd30280310183bc36c50cc4bdee1310378540e6e0f92048009d\",\"parent_receipt_sha256\":\"e2b5ea98fe13c90fac3221b19436c35ea53e79d053162ff4ca474a1e5f3b4926\",\"prior_failure_lineage\":{\"prior_independent_archive_sha256\":\"1e61de5319d991e27128ca64e7637249bad71ed50855c9ab721b8b6d3705afd7\",\"v605_r1_failure_archive_sha256\":\"e0d4acc0a797eebea8e84df3bf40167b9f1c58e46fbfb9b5d28a6705b43e70f3\",\"v607_historical_olean_sha256\":\"6289f321609ea1e426b9ecb6f9d32367d8721b3e068a6da46476765d898ce6a1\",\"v608_r1_failure_archive_sha256\":\"63e71b47e0d27d0b6a77090e68b8dabc0a81cd5584620f756838d6698c188737\",\"v609_r1_failure_archive_sha256\":\"3adbd431d2112c3e2440dabc95609100fd7c8ac6ec32360ce3ad05c4a79f571b\",\"v609_r2_failure_archive_sha256\":\"fa2ffcffb5c732c481d0eadfdd1b72b436afad03ac14a05d2a8e936b0f74e64b\",\"v610_r1_failure_archive_sha256\":\"c4f6dea5486347c4a6756bfbaec371dd7b78aa3422e4ee61999143b00d0b0ea6\",\"v610_r2_failure_archive_sha256\":\"c15a755b7c7967917e3e1dce2f5b4d57a7277c7337b9cd61170a78099a08dfa2\"},\"prior_independent_archive_sha256\":\"4c50fcaeb8aa9a983c056420f7ff69d905246cbf7b37d88235c993a9203b3b7c\",\"scope\":\"SHARED_EDGE_SUPPORTED_FREE_WITNESS_SPAN\",\"source_blob\":\"729ba599bbbfe67f5b1cd21dc433cb6fc80fa426\",\"source_sha256\":\"fc3a8a18d4f6ea275b43b492231001a891afab14d7fec847ebb8080ec8cca8b8\",\"standalone_parent_olean_sha256\":\"4ec62a3a8220856c282cd3d95efde2503f11eb9c6277af944bb80ebc71cc0012\",\"status\":\"QI_V611_R5_SANDBOX_GREEN\",\"v611_r1_interruption_archive_sha256\":\"4cabaa54067e1727b5d6d98c1431ce6cd7a58dfcf85d96eb88b830dd2adf2ad2\",\"v611_r2_failure_archive_sha256\":\"4305aca4b44e8e0283da9644ad05fb7ee336474a58b2e850cc73d117ec987b31\",\"v611_r3_failure_archive_sha256\":\"47220a136265905cf93e3e4af2e483223b7a24776fec5b4f9e685f8a3753a101\",\"v611_r4_failure_archive_sha256\":\"22c8bb38bf333c5533429cd64fb1c102299ec99a205f18e46e041499e3b2e07a\",\"validation_head\":\"692dee447a94c753f707b0ff0a0228823124d37f\"}")

GEOMETRY=EXPECTED['geometry_dependencies']
MATHLIB_PATH=EXPECTED['mathlib_path_dependency']
PARENT=EXPECTED['parent_olean_sha256']
OLEAN=EXPECTED['olean_sha256']
PARENT_RECEIPT=EXPECTED['parent_receipt_sha256']
DIRECT=EXPECTED['direct_receipt_sha256']
FAILURES={k:v for k,v in EXPECTED.items() if re.fullmatch(r'v611_r[1-4]_(?:failure|interruption)_archive_sha256',k)}
need,sha,blob,save,file_sha=s.need,s.sha,s.blob,s.save,s.file_sha

def main():
    p=argparse.ArgumentParser()
    for k in ('root','candidate','out'):
        p.add_argument('--'+k,required=True,type=Path)
    a=p.parse_args()
    root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    vh=os.environ['GITHUB_SHA']
    need(os.environ.get('GITHUB_ACTIONS')=='true' and int(os.environ['GITHUB_RUN_ID'])!=RUN,'SEPARATE_RUN')
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),'PATH_SCOPE')
    out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    def git(*args,cwd=root):
        return subprocess.check_output(['git',*args],cwd=cwd)
    def canonical():
        need(git('rev-parse','HEAD').decode().strip()==BASE and git('rev-parse','HEAD^{tree}').decode().strip()==TREE,'BASE_DRIFT')
        need((root/'lean-toolchain').read_text().strip()==s.LEAN,'LEAN_PIN')
        need([x['rev'] for x in json.loads((root/'lake-manifest.json').read_bytes())['packages'] if x['name']=='mathlib']==[s.MATHLIB],'MATHLIB_PIN')
        need(git('rev-parse','HEAD',cwd=root/'.lake/packages/mathlib').decode().strip()==s.MATHLIB,'MATHLIB_CHECKOUT')
        need(blob((root/s.PARENT).read_bytes())==s.PARENT_BLOB and file_sha(root/s.PARENT)==s.PARENT_SHA,'PARENT_SOURCE')
        subprocess.run(['git','diff','--exit-code',BASE,'--','formal','lean','lakefile.toml','lake-manifest.json','lean-toolchain'],cwd=root,check=True)
    canonical()
    need(git('rev-parse',HEAD+'^{tree}',cwd=candidate.parent).decode().strip()==SANDBOX_TREE and git('rev-parse',vh+'^',cwd=candidate.parent).decode().strip()==HEAD,'SANDBOX_ANCESTRY')
    raw=candidate.read_bytes()
    names,thms=s.inventory(raw)
    need(git('rev-parse','HEAD',cwd=candidate.parent).decode().strip()==vh and git('show',vh+':'+s.SOURCE,cwd=candidate.parent)==raw==git('show',HEAD+':'+s.SOURCE,cwd=candidate.parent),'CANDIDATE_COMMIT')
    art=c.api(f'actions/artifacts/{ART}')
    run=c.api(f'actions/runs/{RUN}')
    w=art['workflow_run']
    need(art['id']==ART and art['name']=='qi-v611-r5-sandbox-46860723261-1' and not art['expired'] and art['size_in_bytes']==SIZE and art['digest']=='sha256:'+ARCHIVE,'ARTIFACT_BINDING')
    need(w['id']==RUN and w['head_sha']==HEAD and w['head_branch']==BRANCH and w['repository_id']==w['head_repository_id']==c.REPO_ID,'ARTIFACT_SCOPE')
    need(run['id']==RUN and run['head_sha']==HEAD and run['head_branch']==BRANCH and run['status']=='completed' and run['conclusion']=='success' and run['run_attempt']==1 and run['path'].split('@',1)[0]=='.github/workflows/qi-v611-r5-sandbox.yml' and run['repository']['id']==run['head_repository']['id']==c.REPO_ID,'RUN_SCOPE')
    jobs=c.api(f'actions/runs/{RUN}/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'JOB_INVENTORY')
    job=jobs['jobs'][0]
    need(job['id']==JOB and job['head_sha']==HEAD and job['status']=='completed' and job['conclusion']=='success','JOB_SCOPE')
    steps={x['name']:x for x in job['steps']}
    for n in ('Bind candidate and frozen canonical input','Install exact pinned Lean','Resolve only pinned dependencies without non-additive lineage overlay','Restore only exact transitive project dependency closure on canonical cache miss','Install exact actual Lean MCP launcher','Authenticate prior evidence, audit Lake parent and execute fresh direct Lean plus actual MCP','Retain all evidence including failures'):
        need(steps[n]['status']=='completed' and steps[n]['conclusion']=='success','STEP:'+n)
    save(out/'sandbox-job.json',jobs)
    archive=out/'sandbox-retained.zip'
    c.download_zip({'artifact_id':ART,'artifact_digest':ARCHIVE,'artifact_size':SIZE},archive)
    need(file_sha(archive)==ARCHIVE,'ARCHIVE_SHA')
    def unique(z):
        need(len(z.namelist())==len(set(z.namelist())),'DUPLICATE_ARCHIVE_MEMBER')
    def get(z,n):
        info=z.getinfo(n)
        need(not info.is_dir() and 0<info.file_size<=128*1024*1024,'MEMBER_SIZE:'+n)
        return z.read(n)
    def obj(z,n):
        return json.loads(get(z,n))
    def extract(z,n,path,size,digest):
        info=z.getinfo(n)
        need(not info.is_dir() and info.file_size==size,'NESTED_SIZE:'+n)
        with z.open(info) as f,path.open('xb') as g:shutil.copyfileobj(f,g)
        need(file_sha(path)==digest,'NESTED_SHA:'+n)
        return path
    with zipfile.ZipFile(archive) as z:
        unique(z)
        members=z.namelist()
        d=obj(z,'validation/direct.json')
        r=obj(z,'validation/sandbox.json')
        old_parent=obj(z,'lake-parent.json')
        old_standalone=obj(z,'v610-standalone-receipt.json')
        need(r==EXPECTED,'SANDBOX_RECEIPT_EXACT')
        need(sha(get(z,'validation/direct.json'))==DIRECT and sha(get(z,'lake-parent.json'))==PARENT_RECEIPT,'RECEIPT_DIGEST')
        need(d['status']=='QI_V611_R5_DIRECT_LOCAL_ONLY' and d['base']==BASE and d['base_tree']==TREE and d['validation_head']==HEAD and d['source_blob']==s.BLOB and d['source_sha256']==s.SOURCE_SHA and d['parent_blob']==s.PARENT_BLOB and d['parent_olean_sha256']==PARENT and d['parent_receipt_sha256']==PARENT_RECEIPT and d['independent_ci'] is False and d['merge_authority'] is False and d['direct_seconds']==r['direct_seconds'],'DIRECT_BINDING')
        old_olean=get(z,'validation/candidate.olean')
        need(d['olean_sha256']==sha(old_olean)==OLEAN,'SANDBOX_OLEAN')
        audited=s.audits(get(z,'validation/direct.log').decode(),names)
        need(d['axioms']==audited and len(audited)==40,'DIRECT_AUDITS')
        need(old_parent['status']=='QI_V610_LAKE_PARENT_AUDITED' and old_parent['canonical_head']==BASE and old_parent['canonical_tree']==TREE and old_parent['validation_head']==HEAD and old_parent['source_blob']==s.PARENT_BLOB and old_parent['source_sha256']==s.PARENT_SHA and old_parent['lake_olean_sha256']==PARENT and old_parent['standalone_olean_sha256']==s.PARENT_OLEAN_SHA and old_parent['byte_equal_to_standalone'] is False and old_parent['audit_count']==31 and old_parent['error_warning_sorryAx']==[0,0,0],'PARENT_BINDING')
        need(old_parent['geometry_dependencies']==GEOMETRY and old_parent['mathlib_path_dependency']==MATHLIB_PATH and old_parent['prior_failure_lineage']==s.FAILURES==r['prior_failure_lineage'],'DEPENDENCY_RECEIPTS')
        need(old_parent['prior_independent_archive_sha256']==s.PARENT_ARCHIVE==r['prior_independent_archive_sha256'] and all(old_parent[k]==v for k,v in FAILURES.items()),'LINEAGE_BINDING')
        need(sha(get(z,'lake-parent-audit.log'))==old_parent['audit_log_sha256'] and old_parent['axioms']==old_standalone['axioms'],'PARENT_AXIOMS')
        oldcache=obj(z,'scoped-cache.json')
        need(oldcache['status']=='QI_V611_R3_SCOPED_CACHE_RESTORED' and oldcache['canonical_head']==BASE and oldcache['canonical_tree']==TREE and oldcache['project_modules']==921 and oldcache['reused_modules']==916 and len(oldcache['rebuild_modules'])==5 and len(oldcache['missing_artifact_modules'])==2 and not oldcache['full_scope_cache'] and not oldcache['proof_authority'],'CACHE_BINDING')
        need(sha(get(z,'closure-plan.json'))==oldcache['closure_plan_sha256'] and sha(get(z,'artifact-availability.json'))==oldcache['artifact_availability_sha256'],'CACHE_PLAN_DIGEST')
        with tempfile.TemporaryDirectory(prefix='qi-v611-independent-chain-',dir=out.parent) as tmp:
            tmp=Path(tmp)
            r4=extract(z,'v611-r4-failure-retained.zip',tmp/'r4.zip',413570908,FAILURES['v611_r4_failure_archive_sha256'])
            with zipfile.ZipFile(r4) as fz:
                unique(fz)
                need('validation/direct.json' not in fz.namelist() and 'validation/sandbox.json' not in fz.namelist(),'R4_NO_GREEN')
                l=get(fz,'validation/direct.log')
                need(l.count(b'error:')==3 and all(f':{n}:'.encode() in l for n in (67,217,228)) and l.count(b'unsolved goals')==2,'R4_DIAGNOSTIC')
                p4=obj(fz,'lake-parent.json')
                need(p4['validation_head']=='7c00ba39c1620994b5e8d2f6472fb1bdb620f478' and p4['canonical_head']==BASE and p4['canonical_tree']==TREE and p4['axioms']==old_parent['axioms'] and p4['lake_olean_sha256']==PARENT and p4['geometry_dependencies']==GEOMETRY,'R4_PARENT')
                r3=extract(fz,'v611-r3-failure-retained.zip',tmp/'r3.zip',412819133,FAILURES['v611_r3_failure_archive_sha256'])
            r4.unlink()
            with zipfile.ZipFile(r3) as fz:
                unique(fz)
                need('validation/direct.json' not in fz.namelist() and 'validation/sandbox.json' not in fz.namelist(),'R3_NO_GREEN')
                l=get(fz,'validation/direct.log')
                need(l.count(b'error:')==6 and all(f':{n}:'.encode() in l for n in (65,79,91,93,209,220)),'R3_DIAGNOSTIC')
                p3=obj(fz,'lake-parent.json')
                need(p3['validation_head']=='32e678eef85d1fc65f690928e7195a523a577b95' and p3['canonical_head']==BASE and p3['canonical_tree']==TREE and p3['axioms']==old_parent['axioms'] and p3['lake_olean_sha256']==PARENT and p3['geometry_dependencies']==GEOMETRY,'R3_PARENT')
                r2=extract(fz,'v611-r2-failure-retained.zip',tmp/'r2.zip',89301,FAILURES['v611_r2_failure_archive_sha256'])
                r1=extract(fz,'v611-r1-interruption-retained.zip',tmp/'r1.zip',411978546,FAILURES['v611_r1_interruption_archive_sha256'])
            r3.unlink()
            with zipfile.ZipFile(r2) as fz:
                unique(fz)
                need('validation/direct.json' not in fz.namelist() and 'validation/sandbox.json' not in fz.namelist() and 'scoped-cache.json' not in fz.namelist(),'R2_NO_GREEN')
                p2=obj(fz,'closure-plan.json')
                need(p2['canonical_head']==BASE and p2['canonical_tree']==TREE and len(p2['project_graph'])==921 and len(p2['reusable'])==918 and len(p2['rebuild'])==3 and b'MISSING_CERTIFIED_MODULE:KUOS.DependentOriginationC60KuuNontrivialPhysicalStarSourceFunctorV5_264' in get(fz,'scoped-cache.log'),'R2_DIAGNOSTIC')
            r2.unlink()
            with zipfile.ZipFile(r1) as fz:
                unique(fz)
                need('validation/direct.json' not in fz.namelist() and 'validation/sandbox.json' not in fz.namelist(),'R1_NO_GREEN')
                previous=extract(fz,'v610-independent-retained.zip',tmp/'v610.zip',s.PARENT_SIZE,s.PARENT_ARCHIVE)
            r1.unlink()
            with zipfile.ZipFile(previous) as fz:
                unique(fz)
                need(get(fz,'validation/independent.json')==get(z,'v610-standalone-receipt.json'),'V610_RECEIPT')
                need(sha(get(fz,'validation/candidate.olean'))==s.PARENT_OLEAN_SHA,'V610_STANDALONE_OLEAN')
                need(old_standalone['status']=='QI_V610_R3_INDEPENDENT_LEAN_GREEN' and old_standalone['validation_head']==s.PARENT_HEAD and old_standalone['canonical_head']=='8edd6426158b060d7743da10cd6a3ab4afe4117a' and old_standalone['canonical_tree']=='2c820f60fe57d4475a65e0daccd6f764faca7ff9' and old_standalone['source_blob']==s.PARENT_BLOB and old_standalone['source_sha256']==s.PARENT_SHA and old_standalone['olean_sha256']==s.PARENT_OLEAN_SHA and old_standalone['direct_audit_count']==31 and old_standalone['fresh_independent_direct'] is True and old_standalone['olean_bytes_equal'] is True and old_standalone['sandbox_archive_sha256']==s.PARENT_SANDBOX and old_standalone['historical_f125_concrete_transport']=='BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS','V610_INDEPENDENT')
                need(all(old_standalone[k]==v for k,v in s.FAILURES.items()) and b'46838097200' in get(fz,'prior-verifier-failure.txt'),'V610_FAILURE_LINEAGE')
                with fz.open('validation/sandbox-retained.zip') as stream:
                    need(s.stream_sha(stream)==s.PARENT_SANDBOX,'V610_SANDBOX_DIGEST')
            previous.unlink()
        need(obj(z,'validation/mcp-initialize.json')['result']['serverInfo']['version']==s.MCP_VERSION,'MCP_VERSION')
        for severity in ('error','warning'):
            s.diagnostics(obj(z,'validation/mcp-diagnostics-'+severity+'.json'))
        mp={}
        need({x for x in members if x.startswith('validation/mcp-verify-')}=={f'validation/mcp-verify-{i:02d}.json' for i in range(len(thms))},'MCP_INVENTORY')
        for i,n in enumerate(thms):
            reply=s.structured(obj(z,f'validation/mcp-verify-{i:02d}.json'))
            mp[n]=s.normalize(reply.get('axioms'))
            need(reply.get('warnings')==[] and mp[n]==audited[n],'MCP_AUDIT:'+n)
        need(mp==r['mcp_axioms'] and len(mp)==15,'MCP_RECEIPT')
        stages=['before-direct','after-direct','before-mcp','mcp-initialized','mcp-diagnostics-error','mcp-diagnostics-warning']
        for i in range(len(thms)):
            stages.extend([f'mcp-before-{i:02d}',f'mcp-after-{i:02d}'])
        stages.append('final')
        need(len(stages)==37 and {x for x in members if x.startswith('validation/inputs-')}=={'validation/inputs-'+t+'.json' for t in stages},'SNAPSHOT_INVENTORY')
        for t in stages:
            need(obj(z,'validation/inputs-'+t+'.json')=={'stage':t,'source_sha256':s.SOURCE_SHA,'candidate_sha256':s.SOURCE_SHA,'parent_olean_sha256':PARENT,'geometry_dependencies':GEOMETRY,'mathlib_path_dependency':MATHLIB_PATH},'SNAPSHOT_DRIFT:'+t)
    save(out/'sandbox-replay.json',{'status':'QI_V611_R5_EXACT_SANDBOX_REPLAY','sandbox_run':RUN,'sandbox_job':JOB,'artifact':ART,'archive_sha256':ARCHIVE,'direct_audits':len(audited),'actual_mcp_receipts':len(mp),'stable_input_snapshots':len(stages),'geometry_dependencies':GEOMETRY,'mathlib_path_dependency':MATHLIB_PATH,'prior_independent_archive_sha256':s.PARENT_ARCHIVE,'prior_failure_lineage':s.FAILURES,**FAILURES,'fresh_mcp_calls':0,'merge_authority':False})
    print('QI_V611_R5_EXACT_SANDBOX_REPLAY',len(audited),len(mp),len(stages),flush=True)
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need(version==d['lean_version']==old_parent['lean_version']==old_standalone['lean_version'] and 'version 4.30.0-rc2' in version,'LEAN_VERSION')
    canonical()
    with (out/'lake-parent-build.log').open('x') as f:
        proc=subprocess.Popen(['lake','build',s.PARENT_MODULE,s.F40],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1)
        for line in proc.stdout:
            f.write(line);f.flush()
            print(line,end='',flush=True)
        proc.wait()
    need(proc.returncode==0,'PARENT_BUILD')
    parent=root/('.lake/build/lib/lean/'+s.PARENT_MODULE.replace('.','/')+'.olean')
    need(parent.is_file() and file_sha(parent)==PARENT,'PARENT_OLEAN')
    parent_names=re.findall(r'(?m)^#print axioms ([sS]electedV610\w+)\s*$',(root/s.PARENT).read_text())
    need(len(parent_names)==len(set(parent_names))==31 and set(parent_names)==set(old_parent['axioms']),'PARENT_NAMES')
    audit=out/'AuditLakeParentV610.lean'
    audit.write_text('import '+s.PARENT_MODULE+'\n'+'\n'.join('#print axioms '+s.PARENT_NS+n for n in parent_names)+'\n')
    proc=subprocess.run(['lake','env','lean','-DwarningAsError=true','-Dweak.sorryAsError=true',str(audit)],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    (out/'lake-parent-audit.log').write_text(proc.stdout)
    print(proc.stdout,flush=True)
    need(proc.returncode==0 and not re.search(r'\b(?:error|warning):|\bsorryAx\b',proc.stdout),'PARENT_DIAGNOSTIC')
    fresh_parent={}
    for full,_,ax in re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])",proc.stdout,re.S):
        if full.startswith(s.PARENT_NS):
            n=full.removeprefix(s.PARENT_NS)
            need(n in parent_names and n not in fresh_parent,'PARENT_NAME')
            fresh_parent[n]=s.normalize([v.strip() for v in ax.split(',') if v.strip()])
    need(fresh_parent==old_parent['axioms']==old_standalone['axioms'],'FRESH_PARENT_AUDITS')
    save(out/'lake-parent-replay.json',{'canonical_head':BASE,'canonical_tree':TREE,'validation_head':vh,'audit_count':len(fresh_parent),'axioms':fresh_parent,'lake_olean_sha256':PARENT,'prior_independent_archive_sha256':s.PARENT_ARCHIVE,'error_warning_sorryAx':[0,0,0]})
    def dependencies():
        canonical()
        need(parent.is_file() and file_sha(parent)==PARENT,'PARENT_DRIFT')
        actual={}
        for m in GEOMETRY:
            stem=m.replace('.','/')
            src=root/('formal/'+stem+'.lean')
            ole=root/('.lake/build/lib/lean/'+stem+'.olean')
            need(src.is_file() and ole.is_file(),'MODULE_MISSING:'+m)
            actual[m]={'source_blob':blob(src.read_bytes()),'source_sha256':file_sha(src),'olean_sha256':file_sha(ole)}
        need(actual==GEOMETRY,'GEOMETRY_DRIFT')
        m=root/'.lake/packages/mathlib'
        src=m/(s.MATHLIB_PATH+'.lean')
        ole=m/('.lake/build/lib/lean/'+s.MATHLIB_PATH+'.olean')
        need(src.is_file() and ole.is_file(),'MATHLIB_PATH_MISSING')
        need({'source_blob':blob(src.read_bytes()),'source_sha256':file_sha(src),'olean_sha256':file_sha(ole)}==MATHLIB_PATH,'MATHLIB_PATH_DRIFT')
    dependencies()
    target=root/s.SOURCE
    need(not target.exists(),'OVERWRITE_FORBIDDEN')
    with target.open('xb') as f:f.write(raw)
    fresh=out/'candidate.olean'
    need(not fresh.exists(),'FRESH_OUTPUT')
    start=time.monotonic()
    with (out/'independent-direct.log').open('x') as f:
        proc=subprocess.run(['lake','env','lean','-DwarningAsError=true','-Dweak.sorryAsError=true','-o',str(fresh),s.SOURCE],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    elapsed=time.monotonic()-start
    log=(out/'independent-direct.log').read_text()
    print(log,flush=True)
    need(proc.returncode==0 and fresh.is_file(),'INDEPENDENT_LEAN_FAILED')
    rows=s.audits(log,names)
    need(rows==audited and all(rows[n]==mp[n] for n in thms),'INDEPENDENT_AXIOMS')
    need(file_sha(fresh)==OLEAN and fresh.read_bytes()==old_olean,'INDEPENDENT_OLEAN_MISMATCH')
    dependencies()
    need(target.read_bytes()==raw==candidate.read_bytes(),'FINAL_SOURCE_DRIFT')
    result={'status':'QI_V611_R5_INDEPENDENT_LEAN_GREEN','canonical_head':BASE,'canonical_tree':TREE,'validation_head':vh,'source_blob':s.BLOB,'source_sha256':s.SOURCE_SHA,'scope':r['scope'],'historical_f125_concrete_transport':r['historical_f125_concrete_transport'],'sandbox_run':RUN,'sandbox_job':JOB,'sandbox_artifact':ART,'sandbox_archive_sha256':ARCHIVE,'fresh_independent_direct':True,'direct_seconds':elapsed,'direct_audit_count':len(rows),'axioms':rows,'parent_audit_count':len(fresh_parent),'lake_parent_olean_sha256':PARENT,'standalone_parent_olean_sha256':s.PARENT_OLEAN_SHA,'replayed_actual_mcp_audit_count':len(mp),'stable_input_snapshots_replayed':len(stages),'fresh_mcp_calls':0,'olean_sha256':OLEAN,'olean_bytes_equal':True,'geometry_dependencies':GEOMETRY,'mathlib_path_dependency':MATHLIB_PATH,'prior_independent_archive_sha256':s.PARENT_ARCHIVE,'prior_failure_lineage':s.FAILURES,**FAILURES,'lean_version':version,'error_warning_sorryAx':[0,0,0],'governance_completed':False,'merge_authority':False}
    save(out/'independent.json',result)
    print(json.dumps(result,sort_keys=True),flush=True)

if __name__=='__main__':main()
