import json, hashlib, zipfile, pathlib, re
root = pathlib.Path(__file__).resolve().parent
meta=json.loads((root/'verification.json').read_bytes())
digest=lambda x: hashlib.sha256(x).hexdigest()
zs={}
for a in meta['artifacts']:
    p=root/'artifacts'/f"{a['id']}.zip"
    data=p.read_bytes()
    assert len(data)==a['size_in_bytes'] and 'sha256:'+digest(data)==a['digest']
    z=zipfile.ZipFile(p)
    assert not z.testzip() and len(z.namelist())==len(set(z.namelist()))
    rev=a['workflow_run']['head_branch'].split('-')[-2]
    k=rev+('-ind' if '-independent-' in a['name'] else '-sb')
    assert k not in zs
    zs[k]=z
    assert z.read('base.txt').decode().strip()==meta['base']
    assert z.read('proposal.txt').decode().strip()==a['workflow_run']['head_sha']
    if rev=='r1':
        assert set(z.namelist())=={'base.txt','proposal.txt','candidate-blob.txt'}
        assert z.read('candidate-blob.txt').decode().strip()==meta[rev]['elements'][0]['sha']
        b=(root/'r1-source.lean').read_bytes()
    else:
        b=z.read('candidate.lean')
    assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==meta[rev]['elements'][0]['sha']
s=zs['r5-sb']; i=zs['r5-ind']
assert i.read('sandbox.zip')==(root/'artifacts/17425314771.zip').read_bytes()
assert i.read('independent-receipt.json')==(root/'independent-receipt.json').read_bytes()
d=json.loads(i.read('independent-receipt.json'))
h=d.pop('receipt_digest')
assert digest(json.dumps(d,sort_keys=True,separators=(',',':')).encode())==h
assert d['independent_runner']!=d['sandbox_runner'] and d['independent_ci'] and d['actual_mcp_evaluation']
assert d['candidate_head']==meta['r5']['sha'] and d['candidate_blob']==meta['r5']['elements'][0]['sha']
assert len(d['exact_compared_members'])==11
for n,h0 in d['exact_compared_members'].items():
    assert s.read(n)==i.read(n) and digest(s.read(n))==h0
ax=json.loads(s.read('direct-axioms.json'))
assert ax==d['axioms'] and len(ax)==32 and all(set(v)=={'Classical.choice','Quot.sound','propext'} for v in ax.values())
assert len(d['mcp_axioms'])==22 and all(ax[k]==v for k,v in d['mcp_axioms'].items())
c=s.read('closure.txt').decode()
assert not re.search('Gray|GradedThreeCell|F51|F77|PhaseRecon|sorryAx|native_decide',c,re.I)
assert all('.'+n+'\n' in c for n in ['sectionTest','powers','densityPost','testSquare','binaryFunctor','copyEquiv','copySquare','exampleRing','liftPair','representedMatches','onPairs','normalActs','restoreActs','offsetSquare','offsetProdRead','repairedActs','twistRing','sameSum','sameProd','chosenLeft','repairedOperations','criterion','assocIff','distIff','repairIff','beyondUnit'])
print('OK',len(c.splitlines()),h)











