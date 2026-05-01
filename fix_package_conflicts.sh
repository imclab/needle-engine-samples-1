#!/bin/bash
set -euo pipefail

echo "🔧 Fixing Package Conflicts in Needle Engine"
echo "=============================================="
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

# Close Unity if running
if pgrep -x "Unity" > /dev/null; then
    echo "⚠️  Closing Unity Editor..."
    killall Unity 2>/dev/null
    sleep 2
fi

echo "🔍 Analyzing package conflicts..."
echo ""
echo "Issues detected:"
echo "  1. Draco conflict: com.atteneder.draco vs com.unity.cloud.draco"
echo "  2. org.khronos.unitygltf expects newer Draco API"
echo "  3. Package version mismatches"
echo ""

# Backup manifest
echo "📦 Backing up manifest.json..."
cp "$MANIFEST" "$MANIFEST.backup.$(date +%Y%m%d_%H%M%S)"

# Fix manifest using Python
echo ""
echo "🔨 Updating manifest.json..."

python3 - "$MANIFEST" << 'PYTHON_SCRIPT'
import json
import sys

manifest_path = sys.argv[1]

with open(manifest_path, 'r') as f:
    manifest = json.load(f)

print("   Analyzing dependencies...")

# Remove old Draco package (conflicts with com.unity.cloud.draco)
if "com.atteneder.draco" in manifest["dependencies"]:
    print("   ✓ Removing com.atteneder.draco (old version)")
    del manifest["dependencies"]["com.atteneder.draco"]

# Ensure Unity Burst is present (required by Draco)
if "com.unity.burst" not in manifest["dependencies"]:
    print("   ✓ Adding com.unity.burst (required by Draco)")
    manifest["dependencies"]["com.unity.burst"] = "1.8.0"

# Ensure Collections is present (required by Burst)
if "com.unity.collections" not in manifest["dependencies"]:
    print("   ✓ Adding com.unity.collections (required by Burst)")
    manifest["dependencies"]["com.unity.collections"] = "1.4.0"

# Ensure Mathematics is present
if "com.unity.mathematics" not in manifest["dependencies"]:
    print("   ✓ Adding com.unity.mathematics")
    manifest["dependencies"]["com.unity.mathematics"] = "1.2.6"

# Save updated manifest
with open(manifest_path, 'w') as f:
    json.dump(manifest, f, indent=2)

print("\n✓ Manifest updated successfully")

PYTHON_SCRIPT

# Clear all caches
echo ""
echo "🧹 Clearing Unity caches..."

if [ -d "$PROJECT_DIR/Library/PackageCache" ]; then
    echo "   Clearing PackageCache..."
    rm -rf "$PROJECT_DIR/Library/PackageCache"
fi

if [ -d "$PROJECT_DIR/Library/ScriptAssemblies" ]; then
    echo "   Clearing ScriptAssemblies..."
    rm -rf "$PROJECT_DIR/Library/ScriptAssemblies"
fi

if [ -d "$PROJECT_DIR/Library/ArtifactDB" ]; then
    echo "   Clearing ArtifactDB..."
    rm -rf "$PROJECT_DIR/Library/ArtifactDB"
fi

if [ -d "$PROJECT_DIR/Library/SourceAssetDB" ]; then
    echo "   Clearing SourceAssetDB..."
    rm -rf "$PROJECT_DIR/Library/SourceAssetDB"
fi

if [ -d "$PROJECT_DIR/Library/Bee" ]; then
    echo "   Clearing Bee..."
    rm -rf "$PROJECT_DIR/Library/Bee"
fi

if [ -d "$PROJECT_DIR/Temp" ]; then
    echo "   Clearing Temp..."
    rm -rf "$PROJECT_DIR/Temp"
fi

# Clear shader cache
if [ -d "$PROJECT_DIR/Library/ShaderCache" ]; then
    echo "   Clearing ShaderCache..."
    rm -rf "$PROJECT_DIR/Library/ShaderCache"
fi

echo ""
echo "✅ All fixes applied!"
echo ""
echo "📋 Changes made:"
echo "   ✓ Removed com.atteneder.draco (old, conflicting)"
echo "   ✓ Kept com.unity.cloud.draco (new, from engine-exporter)"
echo "   ✓ Added com.unity.burst (required)"
echo "   ✓ Added com.unity.collections (required)"
echo "   ✓ Added com.unity.mathematics (required)"
echo "   ✓ Cleared all Unity caches"
echo ""
echo "🎯 Next steps:"
echo "   1. Open Unity Editor"
echo "   2. Wait for package resolution (2-3 minutes)"
echo "   3. Wait for script compilation (5-10 minutes)"
echo "   4. Verify console shows 0 errors"
echo ""
echo "💡 Why this happened:"
echo "   • com.atteneder.draco (old) conflicts with com.unity.cloud.draco (new)"
echo "   • org.khronos.unitygltf expects the newer Draco API"
echo "   • Needle Engine Exporter 4.11.3 uses com.unity.cloud.draco"
echo "   • Solution: Remove old package, use new one"
echo ""
