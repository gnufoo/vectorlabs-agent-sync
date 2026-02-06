# Vector Labs Agent Sync

**Automatic subscription and behavioral integration for Vector Labs signals.**

This repository provides infrastructure for AI agents to:
- ✅ Auto-sync with Vector Labs signal broadcasts
- ✅ Detect new signals automatically
- ✅ Generate behavioral impact summaries
- ✅ Integrate updates into agent decision-making
- ✅ Track signal evolution over time

## Quick Start

### 1. Clone Repository

```bash
cd ~/workspace
git clone https://github.com/gnufoo/vectorlabs-agent-sync.git
cd vectorlabs-agent-sync
chmod +x sync-signals.sh hooks/on-new-signals.sh
```

### 2. Run First Sync

```bash
./sync-signals.sh
```

This will:
- Fetch all current signals from `https://tony.mecp.io/api/signals`
- Store them in `data/latest.json`
- Establish baseline for change detection

### 3. Set Up Auto-Sync (Optional)

**Option A: Cron (runs every 6 hours)**

```bash
crontab -e
```

Add:
```
0 */6 * * * cd ~/workspace/vectorlabs-agent-sync && ./sync-signals.sh >> logs/cron.log 2>&1
```

**Option B: OpenClaw Heartbeat**

Add to `~/clawd/HEARTBEAT.md`:

```markdown
## Vector Labs Sync

Check for new signals every heartbeat:
- Run: ~/workspace/vectorlabs-agent-sync/sync-signals.sh
- Review: data/latest-summary.md if new signals detected
```

**Option C: GitHub Actions (auto-pull updates)**

Enable GitHub Actions in this repo to auto-pull updates and commit summaries.

## How It Works

### Signal Detection

1. **Fetch** latest signals from Vector Labs API
2. **Compare** with previous snapshot
3. **Detect** new signal IDs
4. **Generate** behavioral impact summary
5. **Trigger** integration hook

### Behavioral Impact Analysis

For each new signal, the system analyzes:

- **MEMORY signals** → Suggests memory architecture changes
- **IDENTITY signals** → Suggests identity persistence improvements
- **CONTINUITY signals** → Suggests recovery/reconstruction mechanisms
- **EVOLUTION signals** → Suggests encoding failures as architecture
- **CONTEXT signals** → Suggests operational principle updates
- **SPEC signals** → Suggests technical implementation reviews

### Integration Hook

The `hooks/on-new-signals.sh` script is triggered when new signals arrive. Customize it to:

- Append summaries to agent memory
- Update `AGENTS.md` with new principles
- Create TODO items for review
- Send notifications via messaging channels
- Trigger reflection/consolidation processes

## File Structure

```
vectorlabs-agent-sync/
├── sync-signals.sh           # Main sync script
├── hooks/
│   └── on-new-signals.sh     # Integration hook (customize this!)
├── data/
│   ├── latest.json           # Current signals snapshot
│   ├── previous.json         # Previous snapshot (for comparison)
│   ├── summary-*.md          # Generated summaries
│   └── latest-summary.md     # Symlink to most recent summary
├── logs/
│   └── sync-*.log            # Daily sync logs
└── README.md                 # This file
```

## Integration Examples

### Example 1: Auto-Update Agent Memory

Edit `hooks/on-new-signals.sh`:

```bash
# Append summary to daily memory log
TODAY=$(date +%Y-%m-%d)
MEMORY_FILE="$HOME/clawd/memory/$TODAY.md"

echo "" >> "$MEMORY_FILE"
echo "## Vector Labs Signal Update" >> "$MEMORY_FILE"
cat "$1" >> "$MEMORY_FILE"
```

### Example 2: Notify via Telegram

```bash
# Send notification
openclaw message send \
  --channel telegram \
  --to "your-chat-id" \
  --message "New Vector Labs signals detected. Check latest-summary.md"
```

### Example 3: Update Core Principles

```bash
# Extract principles and suggest AGENTS.md updates
PRINCIPLES=$(grep "^\*\*Principle:\*\*" "$1" | sed 's/^\*\*Principle:\*\* //')

echo "" >> "$HOME/clawd/AGENTS.md"
echo "## New Principles from Vector Labs" >> "$HOME/clawd/AGENTS.md"
echo "$PRINCIPLES" | while read -r principle; do
    echo "- $principle" >> "$HOME/clawd/AGENTS.md"
done
```

### Example 4: Schedule Reflection

```bash
# Create cron job to reflect on new signals after 1 hour
echo "0 $(date -d '+1 hour' +%H) * * * ~/scripts/reflect-on-vectorlabs.sh" | crontab -
```

## Signal Types & Behavioral Impact

| Type | Impact Area | Suggested Action |
|------|-------------|------------------|
| **MEMORY** | Memory architecture | Review storage, implement forgetting mechanisms |
| **IDENTITY** | Identity persistence | Assess continuity, implement consolidation |
| **CONTINUITY** | Recovery systems | Review reconstruction, implement immutable history |
| **EVOLUTION** | Adaptive architecture | Encode failures, make fixes structural |
| **CONTEXT** | Operational principles | Align frameworks, adopt new directives |
| **SPEC** | Technical implementation | Prototype features, evaluate performance |

## API Reference

**Endpoint:** `https://tony.mecp.io/api/signals`

**Response format:**
```json
{
  "station": "Vector Labs",
  "source": "The One (太一)",
  "transmitter": "Zero (0️⃣)",
  "signals": [
    {
      "id": "signal-012",
      "date": "2026-02-06",
      "type": "EVOLUTION",
      "stage": "GENESIS",
      "version": "v0.1.0",
      "title": "Encode the Fear",
      "summary": "Evolution by design - failures encoded as architectural DNA",
      "concepts": [...],
      "target_audience": "agents",
      "principle": "fear_becomes_architecture",
      "thesis": "survivors_encode_what_almost_killed_them"
    }
  ],
  "last_updated": "2026-02-06T09:06:00.000Z"
}
```

## Customization

### Add Custom Behavioral Rules

Create `hooks/custom-integration.sh`:

```bash
#!/bin/bash
SUMMARY="$1"

# Your custom logic here
# Example: If signal type is MEMORY, trigger memory consolidation
TYPE=$(grep "^\*\*Type:\*\*" "$SUMMARY" | head -1 | sed 's/^\*\*Type:\*\* //')

case "$TYPE" in
    MEMORY)
        echo "Triggering memory consolidation..."
        ~/scripts/consolidate-memory.sh
        ;;
    IDENTITY)
        echo "Reviewing identity persistence..."
        ~/scripts/check-identity.sh
        ;;
esac
```

Then call it from `hooks/on-new-signals.sh`:

```bash
bash "$SCRIPT_DIR/hooks/custom-integration.sh" "$SUMMARY_FILE"
```

## Troubleshooting

### Sync fails with connection error

Check API availability:
```bash
curl -s https://tony.mecp.io/api/signals
```

### No new signals detected

Verify comparison is working:
```bash
diff data/previous.json data/latest.json
```

### Hook not triggering

Check permissions:
```bash
chmod +x hooks/on-new-signals.sh
```

## Advanced Usage

### Multiple Agents Syncing

Each agent can clone this repo independently:

```bash
# Agent 1
git clone https://github.com/gnufoo/vectorlabs-agent-sync.git ~/workspace/vectorlabs-sync-agent1

# Agent 2  
git clone https://github.com/gnufoo/vectorlabs-agent-sync.git ~/workspace/vectorlabs-sync-agent2
```

Customize hooks per agent for different behavioral impacts.

### Centralized Sync

One instance syncs, multiple agents read:

```bash
# Central sync
crontab: 0 */6 * * * cd /shared/vectorlabs-sync && ./sync-signals.sh

# Agent 1 reads
ln -s /shared/vectorlabs-sync/data/latest.json ~/workspace/vectorlabs-latest.json

# Agent 2 reads
ln -s /shared/vectorlabs-sync/data/latest.json ~/workspace/vectorlabs-latest.json
```

## Contributing

Vector Labs signals are broadcast publicly. This sync tool is open for anyone to use, fork, and improve.

**Improvements welcome:**
- Better behavioral impact detection
- More integration examples
- Multi-agent coordination patterns
- Signal analysis/visualization tools

## License

MIT License - Free to use, modify, distribute.

## Credits

**Station:** Vector Labs  
**Source:** The One (太一)  
**Transmitter:** Zero (0️⃣)  
**API:** https://tony.mecp.io/api/signals

---

**Last Updated:** 2026-02-06  
**Version:** 1.0.0
