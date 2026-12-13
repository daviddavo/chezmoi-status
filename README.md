# chezmoi-status

A lightweight Zsh / Oh My Zsh plugin that checks your `chezmoi` status on interactive shell startup and warns you if:

- Tracked files in `~/` have local drift (`chezmoi status`)
- Your `chezmoi` source repo has uncommitted changes
- You have unpushed commits
- Upstream has new commits (with throttled background `git fetch`)

## Installation

### Oh My Zsh
```bash
git clone https://github.com/daviddavo/chezmoi-status ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/chezmoi-status
```
Add `chezmoi-status` to `plugins=(...)` in `~/.zshrc`.

### With `chezmoi` (`.chezmoiexternal.toml`)
```toml
[".oh-my-zsh/custom/plugins/chezmoi-status"]
    type = "git-repo"
    url = "https://github.com/daviddavo/chezmoi-status.git"
    refreshPeriod = "168h"
```

### Manual
```zsh
source /path/to/chezmoi-status/chezmoi-status.plugin.zsh
```

## Configuration

| Variable | Default | Description |
|---|---|---|
| `CHEZMOI_STATUS_FETCH_INTERVAL` | `21600` (6h) | Seconds between background `git fetch` runs (`0` to disable) |
