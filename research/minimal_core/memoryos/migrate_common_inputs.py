"""One-time conversion of previously certified fixtures to ordinary Git files."""
import json,sys,zipfile
from pathlib import Path,PurePosixPath
from .inputs import HERE,CORE,blob,h,need
FIXTURES=[
 ('r21','evidence/r21/independent-ci-47577910529-job-145855411775.json','c2e9f1509c81f4b830ce0b8492982c3d5aff268c',15956797678,25),
 ('r42','evidence/r42/independent-ci-47620844678-job-145991338734.json','067b460d3d764646f5a47d1967b9244fc4a64d0c',15975537236,15),
 ('r51','evidence/r51/independent-ci-47634271284-job-146033654525.json','d74ec642d0f2319a3d7fadf9c0de5e7797728064',15980608827,13)]
def pins():
    for tag,path,pin,art,count in FIXTURES:
        p=CORE/path;need(blob(p)==pin,'receipt_pin:'+tag);e=json.loads(p.read_bytes())
        a=e['artifact'] if tag=='r21' else e['independent']['artifact']
        m=a['member_sha256'] if tag=='r21' else a['members']
        sha=a['reported_sha256'] if tag=='r21' else a['sha256']
        need(a['id']==art and len(m)==count,'member_inventory:'+tag)
        yield tag,art,a['size'],sha,m
def verify():
    for tag,_,_,_,m in pins():
        d=HERE/'data'/tag
        got={str(p.relative_to(d)):h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
        need(got==m,'ordinary_input_pin:'+tag)
def main(tmp):
    for tag,art,size,sha,m in pins():
        d=HERE/'data'/tag;need(not d.exists(),'append_only:'+tag)
        p=Path(tmp)/(str(art)+'.zip')
        need(p.stat().st_size==size and h(p.read_bytes())==sha,'archive_pin:'+tag)
        with zipfile.ZipFile(p) as z:
            names=z.namelist();need(z.testzip() is None and len(names)==len(m) and set(names)==set(m),'archive_crc:'+tag)
            for n in names:
                x=PurePosixPath(n);need(not x.is_absolute() and '..' not in x.parts,'archive_path')
                b=z.read(n);need(h(b)==m[n],'member_pin:'+n)
                q=d/n;q.parent.mkdir(parents=True,exist_ok=True);q.write_bytes(b)
    verify()
    print('PASS all 53 R21/R42/R51 original fixture files retained')
if __name__=='__main__':
    if sys.argv[1]=='verify':verify()
    else:main(sys.argv[1])
