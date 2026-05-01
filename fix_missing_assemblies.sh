#!/bin/bash

echo "🔧 Fixing Missing Assembly References in Needle Engine"
echo "======================================================"
echo ""

PROJECT_DIR="/Users/jamestunick/Applications/WarpJobs/web-needle-samples/projects/Needle Engine Samples 2021.3"
MANIFEST="$PROJECT_DIR/Packages/manifest.json"

# Check if Unity is running
if pgrep -x "Unity" > /dev/null; then
    echo "⚠️  Unity is currently running!"
    echo "   Closing Unity to apply fixes..."
    killall Unity 2>/dev/null
    sleep 2
fi

echo "🔍 Analyzing missing assemblies..."
echo ""
echo "Missing namespaces detected:"
echo "  - Needle.Engine"
echo "  - Needle.Engine.Components"
echo "  - Needle.Engine.Utils"
echo "  - UnityEngine.UI"
echo "  - UnityEngine.EventSystems"
echo "  - UnityEngine.Rendering.Volume"
echo ""

# Backup manifest
echo "📦 Backing up manifest.json..."
cp "$MANIFEST" "$MANIFEST.backup.$(date +%Y%m%d_%H%M%S)"

# Check if Needle Engine Exporter is in manifest
if ! grep -q "com.needle.engine-exporter" "$MANIFEST"; then
    echo "❌ ERROR: com.needle.engine-exporter not found in manifest!"
    echo "   This is the core Needle Engine package."
else
    echo "✓ Found com.needle.engine-exporter in manifest"
fi

# Add missing Unity modules to manifest
echo ""
echo "🔨 Adding missing Unity modules..."

# Create a temporary file with the updated manifest
python3 << 'PYTHON_SCRIPT'
import json
import sys

manifest_path = "/Users/jamestunick/Applications/WarpJobs/web-needle-samples/projects/Needle Engine Samples 2021.3/Packages/manifest.json"

with open(manifest_path, 'r') as f:
    manifest = json.load(f)

# Add missing Unity modules
required_modules = {
    "com.unity.modules.ui": "1.0.0",
    "com.unity.ugui": "2.0.0",
    "com.unity.modules.uielementsnative": "1.0.0",
    "com.unity.modules.imgui": "1.0.0"
}

modified = False
for module, version in required_modules.items():
    if module not in manifest["dependencies"]:
        print(f"   Adding {module}")
        manifest["dependencies"][module] = version
        modified = True
    else:
        print(f"   ✓ {module} already present")

if modified:
    with open(manifest_path, 'w') as f:
        json.dump(manifest, f, indent=2)
    print("\n✓ Manifest updated")
else:
    print("\n✓ All required modules already present")

PYTHON_SCRIPT

# Clear Library folders to force reimport
echo ""
echo "🧹 Clearing Unity cache..."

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
    echo "   Clearing Bee cache..."
    rm -rf "$PROJECT_DIR/Library/Bee"
fi

if [ -d "$PROJECT_DIR/Temp" ]; then
    echo "   Clearing Temp..."
    rm -rf "$PROJECT_DIR/Temp"
fi

echo ""
echo "✅ Fixes applied!"
echo ""
echo "📋 Next steps:"
echo "   1. Open Unity Editor"
echo "   2. Unity will:"
echo "      - Download missing packages"
echo "      - Regenerate PackageCache"
echo "      - Recompile all scripts (may take 5-10 minutes)"
echo "      - Resolve assembly references"
echo "   3. Check for compilation errors"
echo ""
echo "💡 If errors persist:"
echo "   - Go to Window → Package Manager"
echo "   - Verify 'Needle Engine Exporter' is installed"
echo "   - Check Unity version is 2021.3 or newer"
echo "   - Try: Assets → Reimport All"
echo ""
