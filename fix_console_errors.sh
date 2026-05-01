#!/bin/bash
set -euo pipefail

echo "🔧 Fixing Needle Engine Console Errors..."
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

resolve_project_dir() {
    if [ -n "${UNITY_PROJECT_DIR:-}" ] && [ -f "${UNITY_PROJECT_DIR}/Packages/manifest.json" ]; then
        echo "$UNITY_PROJECT_DIR"
        return
    fi

    if [ -f "${SCRIPT_DIR}/projects/Needle Engine Samples 2021.3/Packages/manifest.json" ]; then
        echo "${SCRIPT_DIR}/projects/Needle Engine Samples 2021.3"
        return
    fi

    if [ -f "${SCRIPT_DIR}/Packages/manifest.json" ]; then
        echo "${SCRIPT_DIR}"
        return
    fi

    local discovered
    discovered="$(find "${SCRIPT_DIR}" -maxdepth 4 -type f -path '*/Packages/manifest.json' | head -n 1 || true)"
    if [ -n "${discovered}" ]; then
        dirname "$(dirname "${discovered}")"
        return
    fi

    echo ""
}

PROJECT_DIR="$(resolve_project_dir)"
MANIFEST="${PROJECT_DIR}/Packages/manifest.json"

if [ -z "${PROJECT_DIR}" ] || [ ! -f "${MANIFEST}" ]; then
    echo "❌ Could not find Unity project manifest."
    echo "Set UNITY_PROJECT_DIR to your project root (the folder containing Packages/manifest.json)."
    exit 1
fi

echo "📁 Using Unity project: ${PROJECT_DIR}"

# Backup manifest
echo "📦 Backing up manifest.json..."
cp "$MANIFEST" "$MANIFEST.backup.$(date +%Y%m%d_%H%M%S)"

# Fix 1: Remove com.unity.cloud.ktx if it exists (it's causing GUID conflict)
echo ""
echo "🔍 Checking for KTX package conflicts..."

if grep -q "com.unity.cloud.ktx" "$MANIFEST"; then
    echo "   Found com.unity.cloud.ktx - removing to resolve GUID conflict..."
    # Remove the line with com.unity.cloud.ktx
    sed -i '' '/com.unity.cloud.ktx/d' "$MANIFEST"
    echo "   ✓ Removed com.unity.cloud.ktx"
else
    echo "   ✓ No com.unity.cloud.ktx found in manifest"
fi

# Keep com.atteneder.ktx as it's the one Needle Engine expects
if grep -q "com.atteneder.ktx" "$MANIFEST"; then
    echo "   ✓ Keeping com.atteneder.ktx (required by Needle Engine)"
fi

# Fix 2: Check for running dev servers
echo ""
echo "🌐 Checking for dev servers..."
DEV_SERVERS=$(ps aux | grep -E "vite|webpack|npm.*dev" | grep -v grep | wc -l)

if [ "$DEV_SERVERS" -gt 0 ]; then
    echo "   ✓ Found $DEV_SERVERS dev server(s) running"
    ps aux | grep -E "vite|webpack|npm.*dev" | grep -v grep | awk '{print "     - PID", $2, $11, $12, $13}'
else
    echo "   ⚠️  No dev servers running"
    echo "   If you need to run samples, start a dev server:"
    echo "     cd '$PROJECT_DIR/Assets/[YourWebProject]'"
    echo "     npm install && npm run dev"
fi

# Clean up Unity Library cache to force reimport
echo ""
echo "🧹 Cleaning Unity cache..."
LIBRARY_DIR="$PROJECT_DIR/Library"
if [ -d "$LIBRARY_DIR/ArtifactDB" ]; then
    echo "   Clearing ArtifactDB..."
    rm -rf "$LIBRARY_DIR/ArtifactDB"
fi
if [ -d "$LIBRARY_DIR/SourceAssetDB" ]; then
    echo "   Clearing SourceAssetDB..."
    rm -rf "$LIBRARY_DIR/SourceAssetDB"
fi

echo ""
echo "✅ Fixes applied!"
echo ""
echo "📋 Next steps:"
echo "   1. Close Unity Editor if it's open"
echo "   2. Reopen the project"
echo "   3. Unity will reimport assets (may take a few minutes)"
echo "   4. Check console - errors should be gone"
echo ""
echo "💾 Backup saved at: $MANIFEST.backup.*"
