# Experiments

One folder per experiment, with the same name as its page in `content/experiments/`. The page says in plain words what came out. The folder holds everything needed to do it again.

| File | What it is |
|---|---|
| `README.md` | What it does, the exact commands, the random seeds and how long it takes |
| `run.py` | Prints every number the page quotes, in under two minutes |
| `run.out` | What it printed when the page was written: `python3 run.py > run.out` |

## Check that it still works

```
pip install -r experiments/requirements.txt     # once
python3 experiments/check.py                    # all of them
python3 experiments/check.py bowl-on-one-square # only this one
```

It runs every script that has a saved `.out` next to it, and compares the two. Numbers may differ by one in the last digit shown. If a folder has a `Makefile`, `make test` must pass too. GitHub does the same on every pull request that touches this folder.

If a number changed on purpose, save the new output and fix the page in the same pull request.

## Good habits

- **Slow simulation?** Keep it apart from the quick part. Save its results as small files, and let `run.py` read them. [lattice-gap](lattice-gap/README.md) is a good example. Any language is fine for the slow part.
- **Random numbers?** Fix the seed, and give every result an error bar.
- **Test it on something known first,** such as a case with an exact answer.
- **Need another package?** Add it to `requirements.txt` with its version.
- **Raw data over 5 MB?** Leave it out, and say in the README how to make it again. Pictures go in `content/images/`.
