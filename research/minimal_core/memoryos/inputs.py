"""Fixed R23 fixture directory reader; ordinary files, no archive dependency.

The original independent receipt remains the authority for the member pins.
Neither the presence of files nor a successful read creates execution rights.
"""
import hashlib,json
from pathlib import Path

HERE=Path(__file__).resolve().parent
CORE=HERE.parent
PINS_PATH=HERE/'r23_member_pins.json'
DATA=HERE/'data'/'r23'
SOURCE_RECEIPT=CORE/'evidence/r23/independent-ci-47580801634-job-145864556067.json'
RECEIPT_BLOB='603453a8fd2e7c673a9815a95665d4c85b7499a9'
def h(b):return hashlib.sha256(b).hexdigest()
def seal(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def blob(p):
    b=p.read_bytes()
    return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def need(ok,reason):
    if not ok:raise ValueError(reason)
def expected():
    need(blob(SOURCE_RECEIPT)==RECEIPT_BLOB,'R23_receipt_blob')
    source=json.loads(SOURCE_RECEIPT.read_bytes())['artifact']
    pins=json.loads(PINS_PATH.read_bytes())
    need(pins==source['member_sha256'] and len(pins)==12,'R23_member_inventory')
    return pins
def read_members(directory=DATA):
    pins=expected()
    directory=Path(directory)
    if not directory.is_dir() or directory.is_symlink():raise ValueError('NO_DATA:directory')
    children=list(directory.iterdir())
    need(all(p.is_file() and not p.is_symlink() for p in children),'unsafe_member')
    present={p.name for p in children}
    if set(pins)-present:raise ValueError('NO_DATA:member')
    need(present==set(pins),'unexpected_member')
    result={}
    for name,pin in pins.items():
        b=(directory/name).read_bytes()
        need(h(b)==pin,'member_hash:'+name)
        result[name]=b
    return result
