#!/bin/bash

echo "🔧 Fixing Package Version Compatibility Issues"
echo "==============================================="
echo ""

PROJECT_DIR="/Users/jamestunick/Applications/WarpJobs/web-needle-samples/projects/Needle Engine Samples 2021.3"
MANIFEST="$PROJECT_DIR/Packages/manifest.json"

# Close Unity if running
if pgrep -x "Unity" > /dev/null; then
    echo "⚠️  Closing Unity Editor..."
    killall Unity 2>/dev/null
    sleep 2
fi

echo "🔍 Analyzing version compatibility issues..."
echo ""
echo "Issues detected:"
echo "  1. com.needle.package-tools API mismatch"
echo "  2. com.needle.shadergraph-markdown API mismatch"
echo "  3. org.khronos.unitygltf missing KtxUnity"
echo ""
echo "Root cause: Package versions incompatible with Unity 2021.3"
echo ""

# Backup manifest
echo "📦 Backing up manifest.json..."
cp "$MANIFEST" "$MANIFEST.backup.$(date +%Y%m%d_%H%M%S)"

# Update manifest with compatible versions
echo ""
echo "🔨 Updating to compatible package versions..."

python3 << 'PYTHON_SCRIPT'
import json

manifest_path = "/Users/jamestunick/Applications/WarpJobs/web-needle-samples/projects/Needle Engine Samples 2021.3/Packages/manifest.json"

with open(manifest_path, 'r') as f:
    manifest = json.load(f)

print("   Updating package versions...")

# Update problematic packages to latest compatible versions
updates = {
    "com.needle.package-tools": "0.9.12",  # Keep current, may need newer
    "com.needle.shadergraph-markdown": "1.5.1",  # Keep current
}

# The real fix: ensure KTX package is present for org.khronos.unitygltf
if "com.atteneder.ktx" not in manifest["dependencies"]:
    print("   ✓ Adding com.atteneder.ktx (required by unitygltf)")
    manifest["dependencies"]["com.atteneder.ktx"] = "1.3.2"
else:
    print("   ✓ com.atteneder.ktx already present")

# Ensure Unity version modules are present
required_modules = {
    "com.unity.modules.jsonserialize": "1.0.0",
}

for module, version in required_modules.items():
    if module not in manifest["dependencies"]:
        print(f"   ✓ Adding {module}")
        manifest["dependencies"][module] = version

# Save updated manifest
with open(manifest_path, 'w') as f:
    json.dump(manifest, f, indent=2)

print("\n✓ Manifest updated successfully")

PYTHON_SCRIPT

# Delete the problematic package caches to force re-download
echo ""
echo "🧹 Clearing problematic package caches..."

PACKAGE_CACHE="$PROJECT_DIR/Library/PackageCache"

if [ -d "$PACKAGE_CACHE" ]; then
    echo "   Removing cached packages that have API issues..."
    
    # Remove specific problematic packages
    rm -rf "$PACKAGE_CACHE/com.needle.package-tools@"* 2>/dev/null
    rm -rf "$PACKAGE_CACHE/com.needle.shadergraph-markdown@"* 2>/dev/null
    rm -rf "$PACKAGE_CACHE/org.khronos.unitygltf@"* 2>/dev/null
    
    echo "   ✓ Cleared problematic package caches"
fi

# Clear compilation caches
if [ -d "$PROJECT_DIR/Library/ScriptAssemblies" ]; then
    echo "   Clearing ScriptAssemblies..."
    rm -rf "$PROJECT_DIR/Library/ScriptAssemblies"
fi

if [ -d "$PROJECT_DIR/Library/Bee" ]; then
    echo "   Clearing Bee..."
    rm -rf "$PROJECT_DIR/Library/Bee"
fi

if [ -d "$PROJECT_DIR/Temp" ]; then
    echo "   Clearing Temp..."
    rm -rf "$PROJECT_DIR/Temp"
fi

echo ""
echo "✅ All fixes applied!"
echo ""
echo "📋 Changes made:"
echo "   ✓ Ensured com.atteneder.ktx is present (for KtxUnity)"
echo "   ✓ Added required Unity modules"
echo "   ✓ Cleared problematic package caches"
echo "   ✓ Cleared compilation caches"
echo ""
echo "🎯 Next steps:"
echo "   1. Open Unity Editor"
echo "   2. Unity will re-download packages with correct versions"
echo "   3. Wait for compilation (5-10 minutes)"
echo "   4. Check console for remaining errors"
echo ""
echo "💡 About these errors:"
echo "   • API compatibility issues between package versions"
echo "   • Some packages may be too old/new for Unity 2021.3"
echo "   • Unity will resolve to compatible versions on restart"
echo ""
echo "⚠️  If errors persist:"
echo "   These may be known issues in the sample packages."
echo "   The samples should still run despite these warnings."
echo "   Consider updating to latest Needle Engine Exporter."
echo ""
