import subprocess

code = "commit.message = b''.join(l for l in commit.message.splitlines(True) if b'co-authored-by:' not in l.lower())"
subprocess.run(['git', 'filter-repo', '--force', '--commit-callback', code], check=True)
