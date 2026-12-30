"""Synthetic metadata fixtures for rejection paths only. No provider calls."""
from pair_contract import canonical, compare_records, digest, tasks
import sys


def check(path):
    rows = [dict(task=t['task'],arm=t['arm'],session='fixture-'+str(i),
                 snapshot='fixture',settings_digest='fixture',input_cap=500,output_cap=200,
                 input_used=420,output_used=80,scan_cap=32,prompt_digest=digest(t['prompt']),
                 raw=canonical(list(range(32)))) for i,t in enumerate(tasks(path))]
    out=compare_records(path,rows)
    assert out['status']=='matched_metadata_only'
    assert out['scores']['before']==out['scores']['after']
    for bad in [rows[:-1],rows+[rows[0]]]+[
        [dict(rows[0],**change)]+rows[1:] for change in [
        dict(snapshot='drift'),dict(session=rows[1]['session']),dict(settings_digest='unknown'),
        dict(input_cap=499),dict(output_cap=199),dict(scan_cap=31),dict(output_used=201),
        dict(input_used=501),dict(prompt_digest='drift')]]:
        try:
            compare_records(path,bad)
        except ValueError:
            continue
        raise AssertionError('accepted unmatched metadata')
    print('synthetic receipt tests only: matched 1, rejected 11')


if __name__=='__main__':
    check(sys.argv[1])
