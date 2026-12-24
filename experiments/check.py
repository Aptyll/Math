"""Runs every experiment again and compares what it prints with the copy saved next to it.

    pip install -r experiments/requirements.txt        once
    python3 experiments/check.py                       all of them
    python3 experiments/check.py bowl-on-one-square    only these folders

name.py is compared with name.out. Words and whole numbers must match exactly.
Other numbers may differ by one in the last digit shown, or by less than a billionth,
because computers round differently. If a folder has a Makefile, `make test` must
pass too.

>>> agree("gap 3.14 at k=2", "gap  3.15 at k=2")
True
>>> agree("gap 3.14", "gap 3.16")
False
>>> agree("after 5 steps", "after 6 steps")
False
>>> agree("left over: 2.1e-16", "left over: -4.0e-13")
True
>>> agree("lost 1.400e-08", "lost 1.407e-08")
True
>>> agree("lost 1.400e-05", "lost 1.407e-05")
False
>>> agree("coarse", "fine")
False
"""
import doctest
import os
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from itertools import zip_longest
from pathlib import Path

HERE = Path(__file__).resolve().parent
SECONDS = 120
PATH = os.pathsep.join([str(Path(sys.executable).parent), os.environ["PATH"]])  # so that make finds the same Python
NUMBER = re.compile(r"[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?")


def last_digit(number):
    """What one step in the last digit shown is worth: 0.1 for 3.1, 0.001 for 2.5e-2."""
    digits, _, power = number.lower().partition("e")
    return 10.0 ** (int(power or 0) - len(digits.partition(".")[2]))


def close(p, q):
    if p == q:
        return True
    if not re.search("[.eE]", p + q):
        return False
    return abs(float(p) - float(q)) < max(1e-9, 1.5 * last_digit(p), 1.5 * last_digit(q))


def agree(old, new):
    words = [re.sub(r"\s", "", NUMBER.sub("#", line)) for line in (old, new)]
    return words[0] == words[1] and all(map(close, NUMBER.findall(old), NUMBER.findall(new)))


def problem(file):
    """What is wrong with one saved output or one Makefile. Nothing if all is well."""
    script = file.with_suffix(".py")
    command = ["make", "test"] if file.name == "Makefile" else [sys.executable, script.name]
    try:
        run = subprocess.run(command, cwd=file.parent, env={**os.environ, "PATH": PATH}, capture_output=True, text=True, timeout=SECONDS)
    except subprocess.TimeoutExpired:
        return f"still running after {SECONDS} seconds"
    if run.returncode:
        return "failed\n" + (run.stdout + run.stderr)[-2000:]
    if file.name == "Makefile":
        return None
    for n, (old, new) in enumerate(zip_longest(file.read_text().splitlines(), run.stdout.splitlines(), fillvalue="(nothing)"), 1):
        if not agree(old, new):
            return f"line {n} changed\n    saved: {old}\n    now:   {new}"


if __name__ == "__main__":
    if doctest.testmod().failed:
        sys.exit("The comparison itself is broken.")
    folders = [HERE / name for name in sys.argv[1:]] or sorted(HERE.iterdir())
    files = [f for folder in folders for f in sorted([*folder.glob("*.out"), *folder.glob("Makefile")])]
    if not files:
        sys.exit("Nothing to check there: no .out file and no Makefile.")
    with ThreadPoolExecutor() as pool:
        problems = list(pool.map(problem, files))
    for file, wrong in zip(files, problems):
        name = file.parent.name + (": make test" if file.name == "Makefile" else f"/{file.stem}.py")
        print(f"{'WRONG' if wrong else 'fine':7}{name}{', ' + wrong if wrong else ''}")
    sys.exit(any(problems))
