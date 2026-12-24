import pathlib,json,sys,collections,random,statistics,csv,hashlib,gzip
from strictcore import KINDS, ARMS, POLICIES
S={'pilot':(range(12001,12004),120),'main':(range(13001,13031),1000),'long':(range(14001,14007),10000),'replay':(range(13001,13004),1000)}
def boot(a,alpha=.05):
 r=random.Random(71716);n=len(a)
 b=sorted(sum(r.choice(a) for _ in range(n))/n for j in range(10000))
 return [statistics.mean(a),b[int(5000*alpha)],b[min(9999,int(10000-5000*alpha))]]
def metrics(r):
 m=r['metrics'];n=r['cycles']
 return dict(brier=m['brier']/n,tail_brier=r['bins']['last20'][0]/r['bins']['last20'][1],right=m.get('right',0)/n,hold=m.get('hold',0)/n,confident_wrong=m.get('confident_wrong',0)/n,glue_right=m.get('glue_right',0)/m['glue_n'],glue_hold=m.get('glue_hold',0)/m['glue_n'],glue_wrong_ready=m.get('glue_wrong_ready',0)/m['glue_n'],glue_sensitivity=m.get('glue_tp',0)/max(1,m.get('glue_pos',0)),glue_specificity=m.get('glue_tn',0)/max(1,m.get('glue_neg',0)),iv_right=m.get('iv_right',0)/m['iv_n'],iv_hold=m.get('iv_hold',0)/m['iv_n'],rows=m['rows'],meta_wrong=m.get('meta_wrong',0)/max(1,m.get('meta_n',0)),meta_baseline=m.get('meta_nochange_wrong',0)/max(1,m.get('meta_n',0)),valid=m['valid_observations']/n)
def main(root,out,raw=False):
 root=pathlib.Path(root);out=pathlib.Path(out);out.mkdir(parents=True,exist_ok=True)
 summary={}; cells=[]; allrows={}
 for stage,(seeds,n) in S.items():
  expected={(s,k,a,p) for s in seeds for k in KINDS for a in ARMS for p in POLICIES};rows={}
  for f in (root/stage).glob('*.json'):
   r=json.loads(f.read_bytes());key=(r['seed'],r['kind'],r['arm'],r['policy']);assert r['cycles']==n and key in expected and key not in rows
   if raw:
    h=hashlib.sha256();num=0
    with gzip.open(f.with_suffix('.trace.gz'),'rb') as z:
     for line in z:h.update(line);num+=1
    assert h.hexdigest()==r['trace_digest'] and num==n,(key,h.hexdigest(),r['trace_digest'])
   rows[key]=r;cells.append(dict(stage=stage,seed=key[0],kind=key[1],arm=key[2],policy=key[3],**metrics(r),trace_digest=r['trace_digest'],observation_digest=r['observation_digest']))
  assert set(rows)==expected,(stage,len(rows),len(expected))
  allrows[stage]=rows
  for s in seeds:
   for k in KINDS:
    assert len({rows[s,k,a,'fixed']['observation_digest'] for a in ARMS})==1
    for p in POLICIES:assert rows[s,k,'E',p]['trace_digest']==rows[s,k,'F',p]['trace_digest']
  stageout={}
  for k in KINDS:
   for p in POLICIES:
    for a in ARMS:
     vals=[metrics(rows[s,k,a,p]) for s in seeds];stageout[k+'/'+p+'/'+a]={m:statistics.mean(v[m] for v in vals) for m in vals[0]}
    for a in 'BCD':
     for metric in ('brier','tail_brier','right','glue_right','confident_wrong','iv_right','rows'):
      delta=[metrics(rows[s,k,'E',p])[metric]-metrics(rows[s,k,a,p])[metric] for s in seeds]
      stageout[k+'/'+p+'/E-'+a+'/'+metric]=boot(delta,.05/3 if k=='collision' and p=='fixed' and metric=='tail_brier' else .05)
   for a in ARMS:
    for p in ('active','dependent'):
     for metric in ('brier','tail_brier','right','glue_right'):
      stageout[k+'/'+a+'/'+p+'-fixed/'+metric]=boot([metrics(rows[s,k,a,p])[metric]-metrics(rows[s,k,a,'fixed'])[metric] for s in seeds])
    stageout[k+'/'+a+'/dependent-active/brier']=boot([metrics(rows[s,k,a,'dependent'])['brier']-metrics(rows[s,k,a,'active'])['brier'] for s in seeds])
  summary[stage]=dict(cells=len(rows),cycles=len(rows)*n,results=stageout)
 for key,r in allrows['replay'].items():assert r==allrows['main'][key],key
 summary['replay_exact']=len(allrows['replay'])
 (out/'summary.json').write_text(json.dumps(summary,sort_keys=True,indent=2))
 with (out/'seed_metrics.csv').open('w') as f:
  w=csv.DictWriter(f,fieldnames=list(cells[0]));w.writeheader();w.writerows(cells)
if __name__=='__main__':main(sys.argv[1],sys.argv[2],len(sys.argv)>3)
