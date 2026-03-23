# Installing AI Handrail for Codex

Enable AI Handrail skills in Codex via native skill discovery.

## Prerequisites

- Git

## Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/ForeverSc/ai-handrail.git ~/.codex/ai-handrail
   ```

2. **Create the skills symlink:**
   ```bash
   mkdir -p ~/.agents/skills
   ln -s ~/.codex/ai-handrail/skills ~/.agents/skills/ai-handrail
   ```

   **Windows (PowerShell):**
   ```powershell
   New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.agents\skills"
   cmd /c mklink /J "$env:USERPROFILE\.agents\skills\ai-handrail" "$env:USERPROFILE\.codex\ai-handrail\skills"
   ```

3. **Restart Codex** to discover the skills.

## Verify

```bash
ls -la ~/.agents/skills/ai-handrail
```

You should see a symlink pointing to the ai-handrail skills directory.

## Updating

```bash
cd ~/.codex/ai-handrail && git pull
```

Skills update instantly through the symlink.

## Uninstalling

```bash
rm ~/.agents/skills/ai-handrail
rm -rf ~/.codex/ai-handrail
```
