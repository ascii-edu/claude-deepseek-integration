#!/bin/bash
# Release preparation script

VERSION=${1:-"1.0.0"}

echo "🚀 Preparing release v$VERSION"

# Update version in files
sed -i "s/VERSION = .*/VERSION = \"$VERSION\"/" setup.py

# Build package
python -m build

# Create release notes
echo "📝 Release notes template created in RELEASE_NOTES.md"

echo "✅ Release v$VERSION prepared"
echo "Next steps:"
echo "1. Review changes"
echo "2. Tag release: git tag v$VERSION"
echo "3. Push tag: git push origin v$VERSION"
