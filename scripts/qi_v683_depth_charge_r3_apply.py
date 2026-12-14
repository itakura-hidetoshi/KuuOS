#!/usr/bin/env python3
"""Apply the accepted exact patch in the isolated runner index, audit both scopes."""
import hashlib,json,os,subprocess,sys
from pathlib import Path
BASE="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
TREE="45d894f3884a0d18a457765c053859018ec0a15f"
F="formal/Kuu/F112/PolygonNativeC60DepthContextChargeV6_83.lean"
H="8b0b13b3cb670b7e1f15b6945c379838484390e90047c2afddf8fb4ce5f4de74"
B="41dbcf612229c1667b9a90cd031afc6400363eac"
root=Path.cwd();out=Path(os.environ["RUNNER_TEMP"])/"qi-v683-r3"
mode=sys.argv[1];assert mode in ("apply","post")
accepted=json.loads((out/"r3-synthesis-reobservation.json").read_bytes()); P=accepted["patch_sha256"]; C=accepted["candidate_digest"]
observed=[]
def sha(b):return hashlib.sha256(b).hexdigest()
def put():
 (out/("patch-"+mode+"-observations.json")).write_text(json.dumps(observed,sort_keys=True,ensure_ascii=False,indent=2)+"\n")
def check(label,ok,value=None):
 observed.append({"label":label,"ok":bool(ok),"value":value});put()
 print("V683_R3_PATCH_CHECK",label,"PASS" if ok else "FAIL",flush=True)
 if not ok:raise RuntimeError(label)
def git(*args):
 r=subprocess.run(["git",*args],cwd=root,capture_output=True)
 observed.append({"git":list(args),"returncode":r.returncode,"stdout_sha256":sha(r.stdout),"stderr_sha256":sha(r.stderr),"stdout_bytes":len(r.stdout),"stderr":r.stderr.decode("utf-8",errors="replace")[:2000]});put()
 if r.returncode:raise RuntimeError("git command failed: "+repr(args))
 return r.stdout
def paths(b):return [x.decode("utf-8") for x in b.split(b"\0") if x]
def outside():
 # Only .lake generated dependencies/build products are excluded.
 return paths(git("ls-files","-z","--others","--exclude-standard","--",".",":(exclude,top).lake/**"))
def cache_paths():return paths(git("ls-files","-z","--others","--exclude-standard","--",".lake"))
def identity():
 check("canonical HEAD",git("rev-parse","HEAD").decode().strip()==BASE)
 check("canonical tree",git("rev-parse","HEAD^{tree}").decode().strip()==TREE)
def applied():
 identity()
 index=paths(git("diff","--cached","--name-status","-z","HEAD"))
 check("exact single staged addition",index==["A",F],index)
 work=paths(git("diff","--name-only","-z"))
 check("index/worktree equality",work==[],work)
 staged=git("show",":"+F)
 check("exact staged source",sha(staged)==H and git("rev-parse",":"+F).decode().strip()==B)
 check("exact working source",not (root/F).is_symlink() and (root/F).read_bytes()==staged==(out/"candidate-source.lean").read_bytes())
 outside_files=outside()
 check("no unrelated non-cache untracked files",not outside_files,outside_files[:40])
 cache=cache_paths()
 check("all remaining untracked paths within .lake",all(x.startswith(".lake/") for x in cache),{"count":len(cache),"path_list_sha256":sha("\0".join(cache).encode())})
if mode=="apply":
 identity()
 rr=json.loads((out/"r3-synthesis-reobservation.json").read_bytes())
 check("retained CodeAI candidate receipt",rr["status"]=="EXACT_R3_CANDIDATE_ACCEPTED" and rr["candidate_digest"]==C and rr["source_sha256"]==H and rr["patch_sha256"]==P)
 check("retained source and patch bytes",sha((out/"candidate.patch").read_bytes())==P and sha((out/"candidate-source.lean").read_bytes())==H)
 before=paths(git("diff","HEAD","--name-only","-z"))
 check("no pre-existing tracked delta",not before,before)
 check("fresh candidate target",not (root/F).exists() and not (root/F).is_symlink())
 unknown=outside();check("no non-cache untracked before application",not unknown,unknown[:40])
 cache=cache_paths()
 check("generated .lake scope isolated",all(x.startswith(".lake/") for x in cache),{"count":len(cache),"path_list_sha256":sha("\0".join(cache).encode())})
 git("apply","--check","--index",str(out/"candidate.patch"))
 git("apply","--index",str(out/"candidate.patch"))
applied()
(out/("patch-"+mode+"-receipt.json")).write_text(json.dumps({"status":"EXACT_CANDIDATE_APPLIED" if mode=="apply" else "EXACT_CANDIDATE_RETAINED_AFTER_LEAN","canonical_head":BASE,"canonical_tree":TREE,"candidate_digest":C,"source_blob":B,"source_sha256":H,"patch_sha256":P,"candidate_changed":False,"proof_authority":False,"runner_index_only":True,"remote_canonical_changed":False},sort_keys=True,indent=2)+"\n")
