#!/usr/bin/env python3
"""Apply the accepted exact patch in the isolated runner index, audit both scopes."""
import hashlib,json,os,subprocess,sys
from pathlib import Path
BASE="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
TREE="45d894f3884a0d18a457765c053859018ec0a15f"
F="formal/Kuu/F112/PolygonNativeC60DepthContextChargeV6_83.lean"
H="6bba5147429932380c279088cf64645a74c4ce2d4a0524e203400e8c92c96a93"
B="8bcaf281cdf04c8242a54fbc8599a6e7079bc267"
P="c87d89876834fe247742eb8c518d75bf585d7acda9e74334d9ae7126d4087fa2"
C="c9db810f8f8dc11b7187f7954cbf01d601c267f4291c99da08703ccc7a05d168"
root=Path.cwd();out=Path(os.environ["RUNNER_TEMP"])/"qi-v683-r2"
mode=sys.argv[1];assert mode in ("apply","post")
observed=[]
def sha(b):return hashlib.sha256(b).hexdigest()
def put():
 (out/("patch-"+mode+"-observations.json")).write_text(json.dumps(observed,sort_keys=True,ensure_ascii=False,indent=2)+"\n")
def check(label,ok,value=None):
 observed.append({"label":label,"ok":bool(ok),"value":value});put()
 print("V683_R2_PATCH_CHECK",label,"PASS" if ok else "FAIL",flush=True)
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
 rr=json.loads((out/"r1-synthesis-reobservation.json").read_bytes())
 check("retained CodeAI candidate receipt",rr["status"]=="EXACT_R1_CANDIDATE_RETAINED" and rr["candidate_digest"]==C and rr["source_sha256"]==H and rr["patch_sha256"]==P)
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
