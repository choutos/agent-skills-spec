#!/usr/bin/env bash
# Validate an AgentSkills SKILL.md file
# Usage: ./validate.sh path/to/SKILL.md
set -euo pipefail

FILE="${1:?Usage: validate.sh <path/to/SKILL.md>}"
ERRORS=0

if [ ! -f "$FILE" ]; then
  echo "❌ File not found: $FILE"
  exit 1
fi

echo "Validating: $FILE"
echo ""

# Check YAML frontmatter exists
if ! head -1 "$FILE" | grep -q "^---$"; then
  echo "❌ Missing YAML frontmatter (file must start with ---)"
  ERRORS=$((ERRORS + 1))
else
  # Extract frontmatter
  FRONTMATTER=$(sed -n '/^---$/,/^---$/p' "$FILE")

  # Check name field
  if ! echo "$FRONTMATTER" | grep -q "^name:"; then
    echo "❌ Missing required field: name"
    ERRORS=$((ERRORS + 1))
  else
    NAME=$(echo "$FRONTMATTER" | grep "^name:" | sed 's/^name: *//')
    echo "✅ name: $NAME"
  fi

  # Check description field
  if ! echo "$FRONTMATTER" | grep -q "^description:"; then
    echo "❌ Missing required field: description"
    ERRORS=$((ERRORS + 1))
  else
    echo "✅ description: present"
  fi
fi

# Check content after frontmatter
BODY=$(sed '1,/^---$/d' "$FILE" | sed '1,/^---$/d')
if [ -z "$BODY" ]; then
  echo "❌ No content after frontmatter"
  ERRORS=$((ERRORS + 1))
else
  LINES=$(echo "$BODY" | wc -l)
  TOKENS_EST=$(($(echo "$BODY" | wc -w) * 4 / 3))  # rough token estimate
  echo "✅ Content: $LINES lines (~$TOKENS_EST tokens est.)"

  if [ "$TOKENS_EST" -gt 2000 ]; then
    echo "⚠️  Content exceeds 2,000 token guideline. Consider using references/ for large sections."
  fi
fi

# Check for heading
if ! echo "$BODY" | grep -q "^#"; then
  echo "⚠️  No Markdown heading found. Consider adding a title."
fi

# Check directory structure
DIR=$(dirname "$FILE")
for subdir in scripts references assets; do
  if [ -d "$DIR/$subdir" ]; then
    COUNT=$(ls "$DIR/$subdir" 2>/dev/null | wc -l)
    echo "📁 $subdir/: $COUNT files"
  fi
done

echo ""
if [ "$ERRORS" -gt 0 ]; then
  echo "❌ Validation failed with $ERRORS error(s)"
  exit 1
else
  echo "✅ Validation passed"
fi
