# My Branch Workflow

This repository keeps two long-lived local branches:

- `main`: mirror of `origin/main`. Do not develop here.
- `my/main`: personal branch for local features and selected upstream changes.

## Update Official Main

```bash
git switch main
git fetch origin --prune
git pull --ff-only origin main
```

## Bring Upstream Changes Into Personal Branch

Use a full merge when you want everything from upstream:

```bash
git switch my/main
git merge main
```

Use cherry-pick when you only want specific commits:

```bash
git switch my/main
git cherry-pick <commit-sha>
```

Use file checkout when you only want specific files:

```bash
git switch my/main
git checkout main -- path/to/file
git commit -m "chore: take selected upstream file"
```

## Develop Personal Features

```bash
git switch my/main
git switch -c my/feature-name

# edit, test, commit
git add <files>
git commit -m "feat: describe the feature"

git switch my/main
git merge my/feature-name
```

## Build The macOS App

```bash
./build_macos_app.sh
```

The script writes the desktop app and DMG to `dist/`.
