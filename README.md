# OU Linux APT repository

Flat APT repository for the OU Linux applications, served with GitHub Pages.

```bash
deb [trusted=yes] https://patricknofilter.github.io/ou-apt/ ./
```

Rebuild after packaging a new app version:

```bash
./build-repo.sh
git add -A && git commit -m "repo: <app> <version>" && git push
```
