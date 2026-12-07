"""One-time historical evidence migration. NOT imported by normal execution."""
import zipfile,json,sys
from pathlib import Path
from .inputs import HERE,CORE,DATA,expected,need,h
PREV=CORE/'recovery_capsules/20261207_restart_v1'
def main():
    p=PREV/'inputs/r23-fixed-input.zip';raw=p.read_bytes()
    need(len(raw)==39616 and h(raw)=='ab3925e4e1fcf1905b2eaae79b4ea0533ea0a66190676bb2cb75606a53510a05','legacy_zip_pin')
    pins=expected()
    with zipfile.ZipFile(p) as z:
        names=z.namelist();need(z.testzip() is None and len(names)==len(pins) and set(names)==set(pins),'legacy_zip_inventory')
        members={k:z.read(k) for k in pins}
    need(all(h(v)==pins[k] for k,v in members.items()),'legacy_members')
    DATA.mkdir(parents=True,exist_ok=False)
    for k,v in members.items():(DATA/k).write_bytes(v)
    print('PASS materialized all 12 independent R23 members')
if __name__=='__main__':main()
