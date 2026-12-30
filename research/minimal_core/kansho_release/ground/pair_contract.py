"""Matched task generator and offline scorer for a later authorized provider run.
Never sends a prompt. Host must independently authenticate all receipts.
"""
from hashlib import sha256
import json
from random import Random
import sys
from replay_v2 import fit, local_graph, measure, rooted


def canonical(x):
    return json.dumps(x,sort_keys=True,separators=(',',':'))


def digest(x):
    return sha256(canonical(x).encode()).hexdigest()


def tasks(path):
    graph = local_graph(path)
    method = fit([(rooted(graph,i),31+i) for i in range(12)])
    for i in range(12,32):
        g = rooted(graph,i)
        labels = sorted(g)
        Random(4900+i).shuffle(labels)
        masked = {labels[x]:{labels[y] for y in ps} for x,ps in g.items()}
        spec = dict(prerequisites=[sorted(masked[j]) for j in range(32)],
                    objective='Emit one JSON permutation of 0..31. One pass. Maximize nodes whose prerequisites have already succeeded.',
                    syntax='P means parents, C means children. Starting at each node, follow each letter on sets. Minus sorts final distinct counts descending. Plus sorts ascending. NONE means no prior.')
        for arm,tip in [('before','NONE'),('after',method)]:
            yield dict(task=digest(spec),arm=arm,prompt=canonical(dict(spec,prior=tip)),graph=masked)


def score(case,raw):
    if not isinstance(raw,str) or len(raw)>4096:
        return 0
    try:
        order=json.loads(raw)
    except (ValueError,RecursionError):
        return 0
    if (type(order)!=list or len(order)!=32 or any(type(x)!=int for x in order)
        or sorted(order)!=list(range(32))):
        return 0
    return len(measure(case['graph'],order))


def compare_records(path,records):
    # Only a consistency check. Labels without authorized observations are NO_DATA.
    expected={(x['task'],x['arm']):x for x in tasks(path)}
    if not records:
        return {'status':'NO_DATA'}
    scores, sessions, config = {},set(),set()
    for r in records:
        key=r['task'],r['arm']
        case=expected[key]
        if (key in scores or not r['session'] or r['session'] in sessions
            or digest(case['prompt'])!=r['prompt_digest']):
            raise ValueError('duplicate or drift')
        sessions.add(r['session'])
        for k in ('input_cap','output_cap','input_used','output_used','scan_cap'):
            if type(r[k])!=int or r[k]<0:
                raise ValueError('invalid count')
        if (r['input_used']>r['input_cap'] or r['output_used']>r['output_cap']
            or r['scan_cap']!=32 or not r['snapshot'] or not r['settings_digest']):
            raise ValueError('invalid budget or model')
        config.add((r['snapshot'],r['settings_digest'],r['input_cap'],r['output_cap'],r['scan_cap']))
        scores[key]=score(case,r['raw'])
    if scores.keys()!=expected.keys() or len(config)!=1:
        raise ValueError('incomplete or mixed')
    return dict(status='matched_metadata_only',scores={arm:sum(s for (_,a),s in scores.items()
                if a==arm) for arm in ('before','after')})


if __name__=='__main__':
    path=sys.argv[1]
    if len(sys.argv)>2:
        with open(sys.argv[2]) as stream:
            print(canonical(compare_records(path,json.load(stream))))
    else:
        for t in tasks(path):
            print(canonical({k:v for k,v in t.items() if k!='graph'}))
