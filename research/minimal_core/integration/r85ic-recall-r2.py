"""R85I-C recall. Copyright Hidetoshi Itakura. Apache-2.0."""
import json, os, subprocess, sys
from pathlib import Path

role, folder = sys.argv[1:]
out = Path(folder)
if role == 'audit':
    if (out/'sandbox.json').read_bytes() != (out/'independent.json').read_bytes():
        raise ValueError("recall disagreement")
    (out/'qualification.json').write_text('{"decision":"HOLD"}\n')
    sys.exit()
root = Path("canonical").resolve()
sys.path.insert(0,str(root))
from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import recall_kernel_memory

def git(*args):
    return subprocess.check_output(["git",*args],cwd=root,text=True).strip()

if git("rev-parse","HEAD") != os.environ["MAIN"]:
    raise ValueError("root drift")
entries = []
for row in git("ls-tree","HEAD").splitlines():
    part, name = row.split("\t",1)
    mode, kind, sha = part.split()
    entries.append(dict(mode=mode,type=kind,sha=sha,path=name))
obs = dict(repository="itakura-hidetoshi/KuuOS",scope="canonical_main",truncated=False,
           root_entries=entries,source_head=os.environ["MAIN"],source_tree=git("rev-parse","HEAD^{tree}"))
terms = ["posterior","Bayes","likelihood","identifiability","stopping","submodular","modelaverag","valueofinformation"]
r = recall_kernel_memory(root,obs,"R85I finite latent model inference and stopping",terms=terms,mode="any",limit=500)
print(r["status"],r["lexical_receipt"]["total_hits"])
(out/(role+".json")).write_text(json.dumps(r,sort_keys=True,ensure_ascii=False)+"\n")
index = [(x["path"],x["name_lexical"]) for x in r["lexical_receipt"]["hits"]]
(out/(role+".index.json")).write_text(json.dumps(index,indent=1)+"\n")

# R2: exact main changed following PR 3773.
