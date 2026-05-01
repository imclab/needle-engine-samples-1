# Needle Engine Setup - Best Practices

**Date:** December 5, 2025  
**Reference:** https://engine.needle.tools/docs/unity/#project-folders-and-files

---

## ✅ Your Current Setup: CORRECT for Samples

Your setup follows Needle's recommended structure for **sample projects**:

```
web-needle-samples/
├── package/                          # ✅ UPM Sample Package (read-only)
│   ├── Runtime/                      # Sample scenes
│   └── package.json
├── projects/
│   └── Needle Engine Samples 2021.3/ # ✅ Unity Project
│       ├── Assets/                   # Your custom assets
│       └── Packages/
│           └── manifest.json         # ✅ NOW includes engine-exporter
```

**Status:** ✅ **CORRECT** - This is the recommended approach for samples

---

## 📚 Needle Engine Setup Options

### Option 1: Sample Package (Your Current Setup) ✅

**Use Case:** Learning, exploring samples, reference projects

**Structure:**
- Samples as UPM packages (read-only)
- Easy to update
- Can't modify directly (must copy to Assets/)

**Your Setup:**
```json
// manifest.json
{
  "dependencies": {
    "com.needle.engine-exporter": "4.11.3",  // ✅ NOW ADDED
    "com.needle.engine-samples": "file:../../../package"
  }
}
```

**Pros:**
- ✅ Easy to update samples
- ✅ Clean separation
- ✅ Read-only prevents accidental changes

**Cons:**
- ❌ Can't edit samples directly
- ❌ Must copy assets to modify

---

### Option 2: Production Project Setup

**Use Case:** Building your own web applications

**Steps:**

1. **Create New Scene**
   ```
   File → New Scene → Select "Minimal (Needle)" template
   ```

2. **Add Needle Engine Component**
   - Create empty GameObject named "Exporter"
   - Add `Needle Engine` component
   - Choose web project template (Vite, Next.js, etc.)

3. **Project Structure:**
   ```
   YourUnityProject/
   ├── Assets/
   │   ├── Scenes/
   │   │   └── YourScene.unity
   │   └── YourWebProject~/        # Web project folder
   │       ├── src/
   │       │   ├── scripts/        # Your TypeScript components
   │       │   └── main.ts
   │       ├── package.json
   │       └── vite.config.js
   └── Packages/
       └── manifest.json
   ```

4. **Click Play** to install and start dev server

**Pros:**
- ✅ Full control over project
- ✅ Can edit everything
- ✅ Production-ready structure

---

### Option 3: NpmDef Packages (Advanced)

**Use Case:** Sharing TypeScript components across multiple projects

**Steps:**

1. **Create NpmDef**
   ```
   Right-click in Project → Create → NPM Definition
   ```

2. **Add to Dependencies**
   - Select `Needle Engine` component
   - Add NpmDef to dependencies list

3. **Structure:**
   ```
   Assets/
   └── MyNpmDef/
       ├── package.json
       ├── src/
       │   └── MyComponent.ts
       └── MyNpmDef.asset
   ```

**Pros:**
- ✅ Share code across projects
- ✅ Automatic C# stub generation
- ✅ Version control friendly

**Cons:**
- ❌ More complex setup
- ❌ Requires understanding of NPM

---

## 🎯 Recommendations for You

### Current Situation: Learning & Exploring ✅

**Keep your current setup!** It's perfect for:
- Exploring 100+ samples
- Learning Needle Engine
- Reference for your own projects

### Next Steps: Building Your Own Project

When ready to create your own project:

1. **Option A: Start Fresh (Recommended)**
   ```bash
   # Create new Unity project
   # Import Needle Engine package
   # Use scene template: File → New Scene → "Minimal (Needle)"
   ```

2. **Option B: Modify Existing Sample**
   ```bash
   # Copy sample scene to Assets/
   # Copy scripts to web project src/
   # Modify as needed
   ```

3. **Option C: Use This Project**
   ```bash
   # Create new scene in Assets/
   # Add Needle Engine component
   # Create web project in Assets/YourProject~/
   ```

---

## 📁 Recommended Project Structure (Production)

```
MyNeedleProject/                    # Unity Project Root
├── Assets/
│   ├── Scenes/
│   │   └── MainScene.unity
│   ├── Models/                     # Your 3D assets
│   ├── Materials/
│   ├── Textures/
│   └── WebProject~/                # ← Web project here
│       ├── assets/                 # Exported glTF files
│       ├── src/
│       │   ├── scripts/            # Your TypeScript components
│       │   │   ├── MyComponent.ts
│       │   │   └── AnotherComponent.ts
│       │   └── main.ts
│       ├── package.json
│       ├── vite.config.js
│       └── needle.config.json
│
├── Packages/
│   └── manifest.json               # Unity packages
│       {
│         "dependencies": {
│           "com.needle.engine-exporter": "4.11.3"
│         }
│       }
│
└── ProjectSettings/
```

---

## 🔧 Web Project Templates

Needle Engine supports multiple frameworks:

### Built-in Templates:
1. **Vite** (Default) - Fast, modern bundler
2. **Next.js** - React framework with SSR
3. **SvelteKit** - Svelte framework
4. **React** - Create React App
5. **Vanilla** - Plain HTML/JS

### Remote Templates (GitHub):
- Enter GitHub URL in Project Folder field
- Needle will clone and setup automatically

Example:
```
https://github.com/needle-engine/vite-template
```

---

## 🚀 Quick Start Commands

### For Your Current Setup (Samples):
```bash
# Just open Unity and explore samples
# No additional setup needed!
```

### For New Production Project:
```bash
# 1. Create new Unity project
# 2. Import Needle Engine package
# 3. In Unity:
File → New Scene → "Minimal (Needle)"
# 4. Click Play
```

### For Web Development:
```bash
cd Assets/YourWebProject~
npm install
npm run dev        # Start dev server
npm run build      # Build for production
```

---

## 📖 Key Concepts

### Temporary Projects
Prefix path with `Library/` for quick tests:
```
Library/TempProject~
```
- Not tracked in source control
- Great for quick experiments

### Scripts Location
Two options:

1. **In Web Project** (Recommended)
   ```
   Assets/WebProject~/src/scripts/MyComponent.ts
   ```

2. **In NpmDef Package** (For sharing)
   ```
   Assets/MyPackage/src/MyComponent.ts
   ```

### C# Stub Generation
TypeScript components automatically generate C# stubs:
```typescript
// MyComponent.ts
export class MyComponent extends Behaviour {
  @serializable()
  myValue: number = 5;
}
```

Generates:
```csharp
// MyComponent.cs (auto-generated)
public class MyComponent : MonoBehaviour {
  public float myValue = 5;
}
```

---

## ✅ Your Setup Checklist

- [x] Needle Engine package installed
- [x] com.needle.engine-exporter in manifest ✅ FIXED
- [x] Sample package structure ✅ CORRECT
- [x] Unity 2021.3+ ✅ CORRECT
- [ ] Ready to create your own project (when needed)

---

## 🎓 Learning Path

1. **Current Phase: Explore Samples** ✅
   - Open samples via `Needle Engine → Explore Samples`
   - Study how components work
   - Test in Play mode

2. **Next Phase: Modify Samples**
   - Copy sample scene to Assets/
   - Copy scripts to web project
   - Make small changes

3. **Final Phase: Build Your Own**
   - Start from scene template
   - Create custom components
   - Deploy to web

---

## 📚 Additional Resources

- [Needle Engine Docs](https://engine.needle.tools/docs/)
- [Samples Gallery](https://engine.needle.tools/samples/)
- [Component Reference](https://engine.needle.tools/docs/component-reference.html)
- [Scripting Guide](https://engine.needle.tools/docs/scripting.html)
- [Discord Community](https://discord.needle.tools)

---

## 🎉 Conclusion

**Your current setup is CORRECT for learning!**

The only issue was the missing `com.needle.engine-exporter` package, which is now fixed.

When you're ready to build your own project, follow Option 2 (Production Project Setup) above.

For now, enjoy exploring the 100+ samples! 🚀
