#!/bin/bash

echo "🔧 Fixing GUID Conflict in Needle Engine Project"
echo "=================================================="
echo ""

PROJECT_DIR="/Users/jamestunick/Applications/WarpJobs/web-needle-samples/projects/Needle Engine Samples 2021.3"

# The conflicting file
CONFLICT_FILE1="Library/PackageCache/com.unity.cloud.ktx@b7dec3d987f6/Runtime/Scripts/ErrorCode.cs.meta"
CONFLICT_FILE2="Library/PackageCache/com.atteneder.ktx@a9c9ecd3286a/Runtime/Scripts/ErrorCode.cs.meta"

echo "📋 Issue: GUID conflict between two KTX packages"
echo "   - com.unity.cloud.ktx (dependency of Needle Engine Exporter)"
echo "   - com.atteneder.ktx (explicit dependency)"
echo ""

# Check if Unity is running
if pgrep -x "Unity" > /dev/null; then
    echo "⚠️  Unity is currently running!"
    echo "   Please close Unity Editor before running this fix."
    echo ""
    read -p "   Close Unity now and press Enter to continue (or Ctrl+C to cancel)..."
fi

echo "🔍 Checking for conflicting files..."

if [ -f "$PROJECT_DIR/$CONFLICT_FILE1" ]; then
    echo "   ✓ Found: com.unity.cloud.ktx/ErrorCode.cs.meta"
    GUID1=$(grep "guid:" "$PROJECT_DIR/$CONFLICT_FILE1" | awk '{print $2}')
    echo "     GUID: $GUID1"
fi

if [ -f "$PROJECT_DIR/$CONFLICT_FILE2" ]; then
    echo "   ✓ Found: com.atteneder.ktx/ErrorCode.cs.meta"
    GUID2=$(grep "guid:" "$PROJECT_DIR/$CONFLICT_FILE2" | awk '{print $2}')
    echo "     GUID: $GUID2"
fi

echo ""
echo "🔨 Applying fix..."
echo ""

# Solution: Delete the PackageCache to force Unity to regenerate
echo "   1. Clearing PackageCache (Unity will regenerate on next open)..."
if [ -d "$PROJECT_DIR/Library/PackageCache" ]; then
    rm -rf "$PROJECT_DIR/Library/PackageCache"
    echo "      ✓ PackageCache cleared"
fi

# Also clear artifact database
echo "   2. Clearing ArtifactDB..."
if [ -d "$PROJECT_DIR/Library/ArtifactDB" ]; then
    rm -rf "$PROJECT_DIR/Library/ArtifactDB"
    echo "      ✓ ArtifactDB cleared"
fi

# Clear SourceAssetDB
echo "   3. Clearing SourceAssetDB..."
if [ -d "$PROJECT_DIR/Library/SourceAssetDB" ]; then
    rm -rf "$PROJECT_DIR/Library/SourceAssetDB"
    echo "      ✓ SourceAssetDB cleared"
fi

echo ""
echo "✅ Fix applied successfully!"
echo ""
echo "📋 Next Steps:"
echo "   1. Open Unity Editor"
echo "   2. Unity will:"
echo "      - Regenerate PackageCache"
echo "      - Resolve GUID conflicts automatically"
echo "      - Reimport assets (may take 2-5 minutes)"
echo "   3. Check Console window - GUID error should be gone"
echo ""
echo "💡 If the error persists:"
echo "   - The conflict is between two packages with identical files"
echo "   - Consider removing com.atteneder.ktx and using only com.unity.cloud.ktx"
echo "   - Or contact Needle Engine support"
echo ""
