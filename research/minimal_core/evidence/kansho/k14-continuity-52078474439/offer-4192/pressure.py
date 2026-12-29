def study(rows):
    # Per-window hypothetical CPU microseconds and elapsed nanoseconds.
    # Only full original prefixes have observed realized costs.
    assert len(rows)==len({tuple(r[:3]) for r in rows})==378
    results=[]
    for margin in (0,5,10,20,"prior_max"):
        for cpu,wall in ((100000,100000000),(50000,100000000),(100000,50000000)):
            hist={}
            full=total=short=miss=0
            for seed,stride,i,n,pc,pw,ac,aw in sorted(rows):
                k=seed,stride
                assert pc%n==pw%n==0 and n>0
                m=hist.get(k,0) if margin=="prior_max" else margin
                u=(pc//n*(100+m)+99)//100
                v=(pw//n*(100+m)+99)//100
                miss+=int(ac>u*n or aw>v*n)
                q=min(n,cpu//u,wall//v)
                assert q==max(j for j in range(n+1) if u*j<=cpu and v*j<=wall)
                total+=q
                short+=int(q<n)
                full+=int(q==n and (ac>cpu or aw>wall))
                hist[k]=max(m,(100*ac+pc-1)//pc-100,(100*aw+pw-1)//pw-100)
            results.append([margin,cpu,wall,miss,total,short,full])
    return results

if __name__=="__main__":
    from pathlib import Path
    import json
    d=json.loads(Path(__file__).with_name("pressure.json").read_text())
    assert [study(r) for r in d["rows"]]==d["results"]
    print("Reproduced hypothetical CPU and elapsed pressure study")
