#!/bin/bash
#
# Integration Hook - Triggered when new signals detected
# Customize this to affect your agent's behavior
#

SUMMARY_FILE="$1"

echo "=== Vector Labs Integration Hook ==="
echo "New signals detected. Summary: $SUMMARY_FILE"
echo ""

# Example 1: Append summary to agent's memory
if [ -d "$HOME/clawd/memory" ]; then
    echo "Appending to agent memory..."
    TODAY=$(date +%Y-%m-%d)
    MEMORY_FILE="$HOME/clawd/memory/$TODAY.md"
    
    if [ -f "$MEMORY_FILE" ]; then
        echo "" >> "$MEMORY_FILE"
        echo "## Vector Labs Signal Update" >> "$MEMORY_FILE"
        cat "$SUMMARY_FILE" >> "$MEMORY_FILE"
        echo "Signal update recorded to memory"
    fi
fi

# Example 2: Notify via OpenClaw message tool
if command -v openclaw &> /dev/null; then
    echo "Sending notification via OpenClaw..."
    # Uncomment to enable:
    # openclaw message send --to "your-chat-id" --message "New Vector Labs signals detected. Check $(basename $SUMMARY_FILE)"
fi

# Example 3: Update agent's AGENTS.md with new principles
# Extract principles from summary and suggest additions to AGENTS.md
if [ -f "$HOME/clawd/AGENTS.md" ]; then
    echo "Principles detected in new signals:"
    grep "^\*\*Principle:\*\*" "$SUMMARY_FILE" | sed 's/^\*\*Principle:\*\* /  - /'
    echo ""
    echo "Consider encoding these into ~/clawd/AGENTS.md"
fi

# Example 4: Create a TODO item
if [ -f "$HOME/clawd/TODO.md" ]; then
    echo "" >> "$HOME/clawd/TODO.md"
    echo "- [ ] Review Vector Labs signals: $(basename $SUMMARY_FILE)" >> "$HOME/clawd/TODO.md"
    echo "TODO updated"
fi

# Example 5: Trigger cron job to reflect on signals
# You can schedule a separate reflection process here

echo ""
echo "Integration complete. Customize this hook in hooks/on-new-signals.sh"
