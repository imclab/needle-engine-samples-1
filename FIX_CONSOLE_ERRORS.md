# Needle Engine Console Errors - Fix Guide

## Errors Found (Dec 5, 2025)

### 1. ❌ GUID Conflict Error
```
GUID [6fe8b0f45c4ef4f359341ca686313dd2] for asset 
'Packages/com.unity.cloud.ktx/Runtime/Scripts/ErrorCode.cs.meta' conflicts with:
'Packages/com.atteneder.ktx/Runtime/Scripts/ErrorCode.cs.meta'
```

**Cause:** Duplicate KTX packages installed (com.unity.cloud.ktx and com.atteneder.ktx)

**Fix:**
1. Open Unity Package Manager (Window → Package Manager)
2. Remove ONE of the conflicting packages:
   - Either remove `com.unity.cloud.ktx` (Unity's version)
   - Or remove `com.atteneder.ktx` (Atteneder's version)
3. Recommended: Keep `com.unity.cloud.ktx` (newer Unity official package)

### 2. ❌ WebSocket Connection Refused
```
System.Net.Sockets.SocketException: Connection refused
```

**Cause:** Needle Engine dev server not running or wrong port

**Fix Options:**

**Option A: Start Dev Server**
```bash
cd "projects/Needle Engine Samples 2021.3"
# Find the web project folder (usually in Assets/)
cd path/to/webproject
npm install
npm run dev
```

**Option B: Check Needle Engine Settings**
1. In Unity, select the ExportInfo component in your scene
2. Verify the "Local Server URL" matches your dev server
3. Default is usually `http://localhost:3000`

**Option C: Disable Auto-Connect (if not needed)**
1. In Unity, go to Needle Engine settings
2. Disable "Auto Connect to Local Server" if you're not actively developing

---

## Quick Fix Commands

Run these from the project root:

```bash
# Navigate to project
cd "/Users/jamestunick/Applications/WarpJobs/web-needle-samples"

# Fix 1: Remove duplicate KTX package (manual in Unity)
# Open Unity → Package Manager → Remove com.atteneder.ktx

# Fix 2: Check if any dev servers are running
ps aux | grep -E "vite|webpack|npm.*dev" | grep -v grep

# If no server running and you need one:
# Find the web project directory first
find . -name "vite.config.*" -o -name "webpack.config.*" | head -5
```

---

## Prevention

1. **Package Management:**
   - Always check for duplicate packages before installing
   - Use Unity's official packages when available

2. **Dev Server:**
   - Only run dev server when actively developing
   - Close Unity gracefully to stop auto-connect attempts

---

## Status After Fix

- [ ] GUID conflict resolved
- [ ] WebSocket error resolved  
- [ ] Unity console clean
- [ ] Project builds without errors

---

**Next Steps:**
1. Open Unity Editor
2. Apply fixes above
3. Restart Unity Editor
4. Verify console is clean
