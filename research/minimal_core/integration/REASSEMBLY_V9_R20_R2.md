# Reassembly v9 R20 R2 — fixed execution directory
R1 run 47964546171, job 147135054430, tested head f6034466849f414f7b0a0e0bca8f07c4d21af783, saved failure head 98d9a51b9491abddb2cb766189cfd91cb5f4a3f4. Retrieved actual job log: 4439 lines.
Exact error:
```
2026-12-08T01:40:49.8498038Z /home/runner/work/_temp/a675615a-f973-41cc-a908-f2d19d7b41ed.sh: line 4: cd: /home/runner/work/_temp/r19-runtime: No such file or directory
```
R19 and R18 evidence checks and fixed runtime setup succeeded; the candidate was not executed. R1 retained one tested-head file, no candidate output or Python log. R2 changes only the workflow path binding and preflight checks; the R20 runtime and probe remain byte-identical. Preserve the old workflow and failure. No inference of candidate success from a setup failure.
