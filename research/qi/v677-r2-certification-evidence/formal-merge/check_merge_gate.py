"""Check one freshly observed v6.77 integration snapshot; performs no mutation."""
import argparse, hashlib, json
from pathlib import Path

BASE = '0f1bc92f4460aec84d1265eb9a298633069d36a9'
HEAD = '061b374c7460c0324cccee7ff75cf475def9ecfb'
MERGE = 'ed9d343430ca66d57a5d4174f9290db2b94f7139'
TREE = 'f0baa0e62b510d38c47a91c415c259fd613aab38'
SOURCE = 'formal/KUOS/Architecture/QiC60StrictKuuContextualObstructionTransportV6_77.lean'
BLOB = '2cdb1c975919eca35df1d7a5cb74a96a6f5d1b45'
SHA256 = '9149553405491f7ace2d1870dd9f001e447eedd01fb32181de54f9aec5edd9d0'
PROTECTED = '3a09839782ea82661ddbf8e13a0fd08e893079b4'
RUN = 49000366677

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--snapshot',type=Path,required=True)
    p.add_argument('--governance-audit',type=Path,required=True)
    p.add_argument('--out',type=Path,required=True)
    a=p.parse_args(); s=json.loads(a.snapshot.read_bytes()); g=json.loads(a.governance_audit.read_bytes())
    assert not a.out.exists()
    pr=s['pr']; protected=s['protected_pr']; tm=s['test_merge']; hc=s['head_commit']
    assert s['main']['object']['sha']==BASE
    assert pr['number']==3761 and pr['state']=='open' and not pr['draft'] and not pr['merged']
    assert pr['mergeable'] is True and pr['head']['sha']==HEAD and pr['base']['sha']==BASE
    assert pr['base']['ref']=='main' and pr['merge_commit_sha']==MERGE
    assert pr['changed_files']==1 and pr['additions']==177 and pr['deletions']==0
    assert len(s['files'])==1
    f=s['files'][0]
    assert f['filename']==SOURCE and f['status']=='added' and f['sha']==BLOB
    assert f['additions']==177 and f['deletions']==0
    assert protected['number']==1558 and protected['state']=='open' and protected['draft'] is True
    assert protected['head']['sha']==PROTECTED
    assert tm['sha']==MERGE and tm['tree']['sha']==TREE and [p['sha'] for p in tm['parents']]==[BASE,HEAD]
    assert hc['sha']==HEAD and hc['tree']['sha']==TREE and [p['sha'] for p in hc['parents']]==[BASE]
    sf=s['test_merge_source']; raw=sf['content'].encode()
    assert sf['sha']==BLOB and len(raw)==8302 and hashlib.sha256(raw).hexdigest()==SHA256
    assert hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()==BLOB
    r=s['run']; jobs=s['jobs']['jobs']
    assert r['id']==RUN and r['head_sha']==HEAD and r['status']=='completed' and r['conclusion']=='success'
    assert r['event']=='pull_request' and r['run_attempt']==1
    assert r['path']=='.github/workflows/pr-governance-gate.yml'
    assert len(jobs)==s['jobs']['total_count']==5
    assert all(j['head_sha']==HEAD and j['run_id']==RUN and j['status']=='completed' and j['conclusion']=='success' for j in jobs)
    assert g['status']=='V677_R2_CURRENT_BASE_GOVERNANCE_BYTES_VERIFIED'
    for k,v in dict(run=RUN,pr=3761,head=HEAD,base=BASE,test_merge=MERGE,test_merge_tree=TREE,
                    source_blob=BLOB,source_sha256=SHA256,all_jobs_success=5,new_declaration_axioms=12,
                    axioms_equal_independent=True,errors=0,warnings=0,sorryAx=0).items():
        assert g[k]==v,(k,g[k],v)
    assert {j['name']:j['id'] for j in jobs}==g['jobs']
    out={'status':'FRESH_PREMERGE_SNAPSHOT_VERIFIED','observed_at_utc':s['observed_at_utc'],
         'main':BASE,'head':HEAD,'test_merge':MERGE,'tree':TREE,'source_blob':BLOB,'source_sha256':SHA256,
         'pr':3761,'governance_run':RUN,'protected_pr':1558,'protected_head':PROTECTED,
         'snapshot_sha256':hashlib.sha256(a.snapshot.read_bytes()).hexdigest(),
         'governance_audit_sha256':hashlib.sha256(a.governance_audit.read_bytes()).hexdigest(),
         'merge_performed':False,'scope':'Fresh read-only snapshot; authorization is the user request, not this receipt.'}
    with a.out.open('x') as f:json.dump(out,f,indent=2,sort_keys=True);f.write('\n')
    print(json.dumps(out,sort_keys=True))

if __name__=='__main__':main()
