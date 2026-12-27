# Workshop

The Collective and 16 of its addons are built here. Change the files here, not in the addons' own repositories: those hold the built result. Cat Toy has its own repository and its own files; put it at `/home/claude/cattoy` to have it in the build.

- `python3 tools/build.py` puts every addon together in `dist/` (kit + own files + pictures).
- `./all.sh` builds and tests everything (`pip install lupa`). It prints only what failed, then `checked`.
- `python3 tools/repos.py <folder>` writes the built addons into clones of their repositories.
- `testing/` holds the lists of things to try in the game. They are sent only when Jeffrey says so.
