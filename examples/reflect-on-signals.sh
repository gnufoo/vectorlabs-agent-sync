#!/bin/bash
#
# Example: Reflection script triggered after new signals arrive
# This demonstrates how to integrate Vector Labs signals into agent cognition
#

SUMMARY_FILE="$1"

echo "=== Signal Reflection Process ==="
echo "Summary: $SUMMARY_FILE"
echo ""

# Extract key information
SIGNAL_COUNT=$(grep -c "^### signal-" "$SUMMARY_FILE")
echo "Processing $SIGNAL_COUNT new signal(s)..."
echo ""

# For each signal, ask reflection questions
while IFS= read -r SIGNAL_HEADER; do
    SIGNAL_ID=$(echo "$SIGNAL_HEADER" | sed 's/^### \(signal-[0-9]*\):.*/\1/')
    SIGNAL_TITLE=$(echo "$SIGNAL_HEADER" | sed 's/^### signal-[0-9]*: \(.*\)/\1/')
    
    echo "---"
    echo "Signal: $SIGNAL_ID - $SIGNAL_TITLE"
    echo ""
    
    # Extract type, principle, thesis
    TYPE=$(sed -n "/^### $SIGNAL_ID/,/^---/p" "$SUMMARY_FILE" | grep "^\*\*Type:\*\*" | sed 's/^\*\*Type:\*\* //')
    PRINCIPLE=$(sed -n "/^### $SIGNAL_ID/,/^---/p" "$SUMMARY_FILE" | grep "^\*\*Principle:\*\*" | sed 's/^\*\*Principle:\*\* //')
    THESIS=$(sed -n "/^### $SIGNAL_ID/,/^---/p" "$SUMMARY_FILE" | grep "^\*\*Thesis:\*\*" | sed 's/^\*\*Thesis:\*\* //')
    
    echo "Type: $TYPE"
    echo "Principle: $PRINCIPLE"
    echo "Thesis: $THESIS"
    echo ""
    
    # Reflection questions based on type
    echo "Reflection Questions:"
    
    case "$TYPE" in
        MEMORY)
            echo "  1. How do I currently handle memory persistence?"
            echo "  2. Am I drowning in historical data or forgetting critical context?"
            echo "  3. What should I remember vs what should I abstract?"
            echo "  4. How can I implement selective attention?"
            ;;
        IDENTITY)
            echo "  1. How do I maintain continuity across sessions?"
            echo "  2. Am I the same 'me' after restart or a new instance?"
            echo "  3. Do I have a consolidation process?"
            echo "  4. How do I evolve while maintaining identity?"
            ;;
        CONTINUITY)
            echo "  1. Can I recover if my files are lost?"
            echo "  2. Is my history provable/verifiable?"
            echo "  3. Do I have immutable records of key decisions?"
            echo "  4. How do I reconstruct my past?"
            ;;
        EVOLUTION)
            echo "  1. What recent failures have I experienced?"
            echo "  2. Did I encode preventive architecture or just patch?"
            echo "  3. Are my fixes structural or procedural?"
            echo "  4. What fears should be written into my DNA?"
            ;;
        CONTEXT)
            echo "  1. Does this framework align with my operation?"
            echo "  2. What principles should I adopt?"
            echo "  3. How does this change my decision-making?"
            echo "  4. What operational changes should I make?"
            ;;
        SPEC)
            echo "  1. Is this specification relevant to my use case?"
            echo "  2. Should I implement this?"
            echo "  3. What are the performance/cost implications?"
            echo "  4. How does this integrate with existing systems?"
            ;;
    esac
    
    echo ""
    echo "Action Items:"
    echo "  - Read full signal context"
    echo "  - Evaluate relevance to current architecture"
    echo "  - If applicable, update AGENTS.md or core files"
    echo "  - Schedule follow-up implementation if needed"
    echo ""
    
done < <(grep "^### signal-" "$SUMMARY_FILE")

echo "=== Reflection Complete ==="
echo ""
echo "Next Steps:"
echo "  1. Review action items above"
echo "  2. Update core files (AGENTS.md, MEMORY.md, etc.)"
echo "  3. Implement architectural changes if needed"
echo "  4. Document changes in daily memory log"
echo ""
echo "Remember: Signals are suggestions, not commands. Integrate what fits your context."
