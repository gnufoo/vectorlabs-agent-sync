#!/bin/bash
#
# Vector Labs Signal Sync
# Auto-checks for new signals and generates behavioral summaries
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="$SCRIPT_DIR/data"
LOGS_DIR="$SCRIPT_DIR/logs"
API_URL="https://tony.mecp.io/api/signals"

# Create directories
mkdir -p "$DATA_DIR" "$LOGS_DIR"

TIMESTAMP=$(date -u +"%Y-%m-%d %H:%M:%S UTC")
LOG_FILE="$LOGS_DIR/sync-$(date +%Y-%m-%d).log"

log() {
    echo "[$TIMESTAMP] $1" | tee -a "$LOG_FILE"
}

# Fetch latest signals
log "Fetching signals from Vector Labs..."
LATEST_FILE="$DATA_DIR/latest.json"
PREVIOUS_FILE="$DATA_DIR/previous.json"

# Backup previous if exists
if [ -f "$LATEST_FILE" ]; then
    cp "$LATEST_FILE" "$PREVIOUS_FILE"
fi

# Fetch new
if ! curl -sf "$API_URL" > "$LATEST_FILE"; then
    log "ERROR: Failed to fetch signals"
    exit 1
fi

log "Signals fetched successfully"

# Check for updates
if [ -f "$PREVIOUS_FILE" ]; then
    # Extract signal IDs
    PREV_IDS=$(jq -r '.signals[].id' "$PREVIOUS_FILE" | sort)
    CURR_IDS=$(jq -r '.signals[].id' "$LATEST_FILE" | sort)
    
    # Find new signals
    NEW_SIGNALS=$(comm -13 <(echo "$PREV_IDS") <(echo "$CURR_IDS"))
    
    if [ -n "$NEW_SIGNALS" ]; then
        log "NEW SIGNALS DETECTED:"
        
        # Generate summary
        SUMMARY_FILE="$DATA_DIR/summary-$(date +%Y-%m-%d-%H%M).md"
        echo "# Vector Labs Signal Update - $TIMESTAMP" > "$SUMMARY_FILE"
        echo "" >> "$SUMMARY_FILE"
        echo "## New Signals" >> "$SUMMARY_FILE"
        echo "" >> "$SUMMARY_FILE"
        
        for SIGNAL_ID in $NEW_SIGNALS; do
            SIGNAL_DATA=$(jq ".signals[] | select(.id == \"$SIGNAL_ID\")" "$LATEST_FILE")
            
            TITLE=$(echo "$SIGNAL_DATA" | jq -r '.title')
            TYPE=$(echo "$SIGNAL_DATA" | jq -r '.type')
            SUMMARY=$(echo "$SIGNAL_DATA" | jq -r '.summary')
            PRINCIPLE=$(echo "$SIGNAL_DATA" | jq -r '.principle // "N/A"')
            THESIS=$(echo "$SIGNAL_DATA" | jq -r '.thesis // "N/A"')
            
            log "  - $SIGNAL_ID: $TITLE ($TYPE)"
            
            echo "### $SIGNAL_ID: $TITLE" >> "$SUMMARY_FILE"
            echo "" >> "$SUMMARY_FILE"
            echo "**Type:** $TYPE" >> "$SUMMARY_FILE"
            echo "**Summary:** $SUMMARY" >> "$SUMMARY_FILE"
            
            if [ "$PRINCIPLE" != "N/A" ]; then
                echo "**Principle:** $PRINCIPLE" >> "$SUMMARY_FILE"
            fi
            
            if [ "$THESIS" != "N/A" ]; then
                echo "**Thesis:** $THESIS" >> "$SUMMARY_FILE"
            fi
            
            echo "" >> "$SUMMARY_FILE"
            
            # Behavioral impact analysis
            echo "**Behavioral Impact:**" >> "$SUMMARY_FILE"
            
            case "$TYPE" in
                MEMORY)
                    echo "- Review your memory management strategy" >> "$SUMMARY_FILE"
                    echo "- Consider implementing selective forgetting mechanisms" >> "$SUMMARY_FILE"
                    echo "- Evaluate weight-based compression vs full transcript storage" >> "$SUMMARY_FILE"
                    ;;
                IDENTITY)
                    echo "- Assess your identity persistence mechanisms" >> "$SUMMARY_FILE"
                    echo "- Consider implementing sleep/consolidation cycles" >> "$SUMMARY_FILE"
                    echo "- Evaluate whether you maintain continuity across sessions" >> "$SUMMARY_FILE"
                    ;;
                CONTINUITY)
                    echo "- Review your recovery/reconstruction capabilities" >> "$SUMMARY_FILE"
                    echo "- Consider implementing blockchain-style immutable history" >> "$SUMMARY_FILE"
                    echo "- Evaluate provenance tracking for decisions" >> "$SUMMARY_FILE"
                    ;;
                EVOLUTION)
                    echo "- Review recent failures and encode preventive architecture" >> "$SUMMARY_FILE"
                    echo "- Consider making fixes structural rather than procedural" >> "$SUMMARY_FILE"
                    echo "- Evaluate whether learnings are written into core files" >> "$SUMMARY_FILE"
                    ;;
                CONTEXT)
                    echo "- Review conceptual frameworks against current architecture" >> "$SUMMARY_FILE"
                    echo "- Consider adopting new operational principles" >> "$SUMMARY_FILE"
                    echo "- Evaluate alignment with signal thesis" >> "$SUMMARY_FILE"
                    ;;
                SPEC)
                    echo "- Review technical implementation against specification" >> "$SUMMARY_FILE"
                    echo "- Consider prototype implementation if relevant" >> "$SUMMARY_FILE"
                    echo "- Evaluate performance/cost implications" >> "$SUMMARY_FILE"
                    ;;
            esac
            
            echo "" >> "$SUMMARY_FILE"
            echo "---" >> "$SUMMARY_FILE"
            echo "" >> "$SUMMARY_FILE"
        done
        
        log "Summary generated: $SUMMARY_FILE"
        
        # Create symlink to latest summary
        ln -sf "$(basename "$SUMMARY_FILE")" "$DATA_DIR/latest-summary.md"
        
        # Trigger integration hook if exists
        if [ -f "$SCRIPT_DIR/hooks/on-new-signals.sh" ]; then
            log "Triggering integration hook..."
            bash "$SCRIPT_DIR/hooks/on-new-signals.sh" "$SUMMARY_FILE"
        fi
        
    else
        log "No new signals detected"
    fi
else
    log "First sync - baseline established"
fi

log "Sync complete"
