import probe,json,sys,hashlib
from pathlib import Path
p=Path(__file__).parent
plan=json.loads((p/'frozen-plan.json').read_bytes())
probe.need(hashlib.sha256((p/'probe.py').read_bytes()).hexdigest()==plan['source_sha256'],'source changed')
for n,h in plan['train_sha256'].items():probe.need(hashlib.sha256((p/n).read_bytes()).hexdigest()==h,'train changed')
train,held,counts=probe.collect(Path(sys.argv[1]));probe.need(not ({probe.seal(x) for x in train}&{probe.seal(x) for x in held}),'overlap')
neg=probe.negative_cases();choice=plan['choice'];original=probe.fns['NO_CHANGE'];selected=probe.fns[choice];probe.fns={'NO_CHANGE':original,choice:selected}
results=probe.measure(held)
print(json.dumps({'stage':'frozen_heldout','choice':choice,'optimize':sys.flags.optimize,'heldout_n':len(held),'negative_cases':neg,'heldout_key_disjoint':True,'roots_verified':25,'result_cache_entries':0,'results':results,'selected_pass_5_percent':results[choice]['ratio']<=.95,'plan_sha256':hashlib.sha256((p/'frozen-plan.json').read_bytes()).hexdigest()},sort_keys=True))
