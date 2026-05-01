# Integrating Rerun with Needle Engine

**Date:** December 5, 2025  
**Rerun:** https://github.com/rerun-io/rerun  
**Needle Engine:** https://needle.tools

---

## 🎯 What is Rerun?

**Rerun** is a time-aware multimodal data visualization tool for:
- Robotics & Spatial AI
- Computer Vision
- 3D data streams
- Sensor fusion
- Debugging complex spatial systems

**Key Features:**
- Log 3D points, meshes, images, tensors, text
- Time-series visualization
- Multi-modal data streams
- Python/C++/Rust SDKs
- Web-based viewer

---

## 🤝 Why Integrate Rerun + Needle Engine?

### **Needle Engine Strengths:**
- ✅ Interactive 3D web experiences
- ✅ Unity → WebGL pipeline
- ✅ Real-time rendering (Three.js)
- ✅ User interaction & controls
- ✅ Production-ready web apps

### **Rerun Strengths:**
- ✅ Data logging & visualization
- ✅ Time-series analysis
- ✅ Multi-modal sensor data
- ✅ Debugging & analysis tools
- ✅ Robotics/AI workflows

### **Combined Use Cases:**
1. **Spatial AI Visualization** - Needle for interactive 3D, Rerun for data analysis
2. **Robotics Debugging** - Needle for real-time control, Rerun for logging
3. **Computer Vision** - Needle for web UI, Rerun for data streams
4. **Digital Twins** - Needle for live view, Rerun for historical data
5. **XR Development** - Needle for runtime, Rerun for telemetry

---

## 🏗️ Integration Architecture

### **Option 1: Side-by-Side (Recommended)**

```
┌─────────────────────────────────────────┐
│  Web Application                        │
├─────────────────────────────────────────┤
│                                         │
│  ┌──────────────┐   ┌───────────────┐  │
│  │ Needle Engine│   │ Rerun Viewer  │  │
│  │ (Three.js)   │   │ (WASM)        │  │
│  │              │   │               │  │
│  │ Interactive  │◄──┤ Data Analysis │  │
│  │ 3D Scene     │   │ & Logging     │  │
│  └──────────────┘   └───────────────┘  │
│         ▲                    ▲          │
│         │                    │          │
│         └────────┬───────────┘          │
│                  │                      │
│         ┌────────▼────────┐             │
│         │  WebSocket /    │             │
│         │  Shared State   │             │
│         └─────────────────┘             │
└─────────────────────────────────────────┘
```

**Use Case:** Separate panels for interaction (Needle) and analysis (Rerun)

---

### **Option 2: Data Bridge**

```
┌────────────────────────────────────────────┐
│  Needle Engine Scene (Unity + Three.js)   │
│  ┌──────────────────────────────────────┐ │
│  │  TypeScript Components               │ │
│  │  ┌────────────────────────────────┐  │ │
│  │  │ Custom Logging Component       │  │ │
│  │  │ - Capture transforms           │  │ │
│  │  │ - Log sensor data              │  │ │
│  │  │ - Send to Rerun backend        │  │ │
│  │  └────────────────────────────────┘  │ │
│  └──────────────────────────────────────┘ │
└────────────────────────────────────────────┘
                    │
                    ▼
         ┌──────────────────────┐
         │  Python Backend      │
         │  ┌────────────────┐  │
         │  │ Rerun SDK      │  │
         │  │ rr.log()       │  │
         │  └────────────────┘  │
         └──────────────────────┘
                    │
                    ▼
         ┌──────────────────────┐
         │  Rerun Viewer        │
         │  (Separate Window)   │
         └──────────────────────┘
```

**Use Case:** Log Needle Engine data to Rerun for analysis

---

### **Option 3: Embedded Viewer**

```
┌─────────────────────────────────────────┐
│  Needle Engine Web App                  │
│  ┌────────────────────────────────────┐ │
│  │  Main 3D Scene (Needle)            │ │
│  │  ┌──────────────────────────────┐  │ │
│  │  │  <needle-engine>             │  │ │
│  │  │  Interactive 3D Content      │  │ │
│  │  └──────────────────────────────┘  │ │
│  │                                    │ │
│  │  ┌──────────────────────────────┐  │ │
│  │  │  <iframe> Rerun Viewer       │  │ │
│  │  │  Data Visualization Panel    │  │ │
│  │  └──────────────────────────────┘  │ │
│  └────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

**Use Case:** Unified interface with both tools

---

## 🚀 Implementation Guide

### **Step 1: Setup Rerun**

```bash
# Install Rerun SDK
pip install rerun-sdk

# Or use the web viewer
# https://www.rerun.io/viewer
```

### **Step 2: Create Needle Engine Logging Component**

Create `src/scripts/RerunLogger.ts` in your Needle project:

```typescript
import { Behaviour, serializable } from "@needle-tools/engine";
import { Vector3, Quaternion } from "three";

export class RerunLogger extends Behaviour {
    
    @serializable()
    logInterval: number = 0.1; // Log every 100ms
    
    @serializable()
    serverUrl: string = "ws://localhost:9876";
    
    private socket?: WebSocket;
    private lastLogTime: number = 0;
    
    start() {
        // Connect to Rerun backend
        this.connectToRerun();
    }
    
    connectToRerun() {
        try {
            this.socket = new WebSocket(this.serverUrl);
            
            this.socket.onopen = () => {
                console.log("Connected to Rerun backend");
            };
            
            this.socket.onerror = (error) => {
                console.error("Rerun connection error:", error);
            };
        } catch (error) {
            console.error("Failed to connect to Rerun:", error);
        }
    }
    
    update() {
        const time = this.context.time.time;
        
        if (time - this.lastLogTime < this.logInterval) {
            return;
        }
        
        this.lastLogTime = time;
        this.logTransform();
    }
    
    logTransform() {
        if (!this.socket || this.socket.readyState !== WebSocket.OPEN) {
            return;
        }
        
        const pos = this.gameObject.position;
        const rot = this.gameObject.quaternion;
        
        const data = {
            type: "transform",
            entity_path: `world/${this.gameObject.name}`,
            timestamp: this.context.time.time,
            position: [pos.x, pos.y, pos.z],
            rotation: [rot.x, rot.y, rot.z, rot.w]
        };
        
        this.socket.send(JSON.stringify(data));
    }
    
    // Log custom 3D points
    logPoints(points: Vector3[], colors?: number[][]) {
        if (!this.socket || this.socket.readyState !== WebSocket.OPEN) {
            return;
        }
        
        const data = {
            type: "points3d",
            entity_path: `world/points`,
            timestamp: this.context.time.time,
            positions: points.map(p => [p.x, p.y, p.z]),
            colors: colors
        };
        
        this.socket.send(JSON.stringify(data));
    }
    
    onDestroy() {
        if (this.socket) {
            this.socket.close();
        }
    }
}
```

### **Step 3: Create Python Backend**

Create `rerun_server.py`:

```python
import rerun as rr
import asyncio
import websockets
import json

# Initialize Rerun
rr.init("needle_engine_integration")
rr.spawn()  # Opens Rerun viewer

async def handle_client(websocket, path):
    """Handle incoming data from Needle Engine"""
    print("Client connected")
    
    try:
        async for message in websocket:
            data = json.loads(message)
            
            # Set timestamp
            rr.set_time("timestamp", data["timestamp"])
            
            # Log based on type
            if data["type"] == "transform":
                # Log position
                rr.log(
                    f"{data['entity_path']}/position",
                    rr.Points3D([data["position"]], radii=0.05)
                )
                
                # Log rotation (as transform)
                rr.log(
                    f"{data['entity_path']}/rotation",
                    rr.Transform3D(
                        translation=data["position"],
                        rotation=rr.Quaternion(xyzw=data["rotation"])
                    )
                )
                
            elif data["type"] == "points3d":
                rr.log(
                    data["entity_path"],
                    rr.Points3D(
                        positions=data["positions"],
                        colors=data.get("colors")
                    )
                )
                
    except websockets.exceptions.ConnectionClosed:
        print("Client disconnected")

async def main():
    """Start WebSocket server"""
    print("Starting Rerun WebSocket server on ws://localhost:9876")
    async with websockets.serve(handle_client, "localhost", 9876):
        await asyncio.Future()  # Run forever

if __name__ == "__main__":
    asyncio.run(main())
```

### **Step 4: Run the Integration**

```bash
# Terminal 1: Start Rerun backend
pip install websockets
python rerun_server.py

# Terminal 2: Start Needle Engine dev server
cd your-needle-project
npm run dev

# Rerun viewer will open automatically
# Navigate to http://localhost:3000 for Needle Engine
```

### **Step 5: Use in Unity**

1. Add `RerunLogger` component to any GameObject
2. Configure `serverUrl` (default: `ws://localhost:9876`)
3. Click Play in Unity
4. Watch data stream to Rerun viewer!

---

## 📊 Advanced Use Cases

### **1. Log Camera Frustum**

```typescript
export class CameraLogger extends Behaviour {
    logCameraFrustum(camera: Camera) {
        const frustum = new Frustum();
        frustum.setFromProjectionMatrix(
            camera.projectionMatrix.clone().multiply(camera.matrixWorldInverse)
        );
        
        // Send frustum planes to Rerun
        this.socket.send(JSON.stringify({
            type: "frustum",
            entity_path: "world/camera/frustum",
            planes: frustum.planes.map(p => ({
                normal: [p.normal.x, p.normal.y, p.normal.z],
                constant: p.constant
            }))
        }));
    }
}
```

### **2. Log Raycasts**

```typescript
export class RaycastLogger extends Behaviour {
    logRaycast(origin: Vector3, direction: Vector3, hit?: Vector3) {
        this.socket.send(JSON.stringify({
            type: "arrows3d",
            entity_path: "world/raycasts",
            origins: [[origin.x, origin.y, origin.z]],
            vectors: [[direction.x, direction.y, direction.z]],
            colors: hit ? [[0, 255, 0]] : [[255, 0, 0]]
        }));
    }
}
```

### **3. Log Performance Metrics**

```typescript
export class PerformanceLogger extends Behaviour {
    update() {
        this.socket.send(JSON.stringify({
            type: "scalar",
            entity_path: "metrics/fps",
            value: 1.0 / this.context.time.deltaTime
        }));
    }
}
```

---

## 🎨 UI Integration Options

### **Option A: Split Screen**

```html
<!-- index.html -->
<div style="display: flex; height: 100vh;">
    <!-- Needle Engine -->
    <div style="flex: 1;">
        <needle-engine src="scene.glb"></needle-engine>
    </div>
    
    <!-- Rerun Viewer -->
    <div style="flex: 1;">
        <iframe src="https://app.rerun.io/viewer" 
                style="width: 100%; height: 100%; border: none;">
        </iframe>
    </div>
</div>
```

### **Option B: Tabbed Interface**

```html
<div class="tabs">
    <button onclick="showTab('needle')">3D View</button>
    <button onclick="showTab('rerun')">Data Analysis</button>
</div>

<div id="needle-tab">
    <needle-engine src="scene.glb"></needle-engine>
</div>

<div id="rerun-tab" style="display: none;">
    <iframe src="https://app.rerun.io/viewer"></iframe>
</div>
```

### **Option C: Overlay Panel**

```html
<div style="position: relative;">
    <needle-engine src="scene.glb"></needle-engine>
    
    <div style="position: absolute; top: 10px; right: 10px; 
                width: 400px; height: 300px; 
                background: rgba(0,0,0,0.8);">
        <iframe src="https://app.rerun.io/viewer"></iframe>
    </div>
</div>
```

---

## 🔧 Production Deployment

### **Option 1: Separate Services**

```
┌──────────────────┐     ┌──────────────────┐
│ Needle Engine    │     │ Rerun Backend    │
│ (Vercel/Netlify) │────▶│ (AWS/GCP)        │
│ Static Site      │     │ Python Service   │
└──────────────────┘     └──────────────────┘
```

### **Option 2: Unified Deployment**

```
┌─────────────────────────────────────┐
│ Docker Container                    │
│ ┌─────────────┐  ┌───────────────┐ │
│ │ Nginx       │  │ Python        │ │
│ │ (Needle)    │  │ (Rerun)       │ │
│ └─────────────┘  └───────────────┘ │
└─────────────────────────────────────┘
```

---

## 📚 Example Projects

### **1. Robot Telemetry Dashboard**
- Needle: Real-time 3D robot visualization
- Rerun: Sensor data logging & playback

### **2. Spatial AI Debugger**
- Needle: Interactive scene exploration
- Rerun: Point cloud & tensor visualization

### **3. XR Training Simulator**
- Needle: WebXR experience
- Rerun: Performance metrics & user tracking

### **4. Computer Vision Pipeline**
- Needle: Result visualization
- Rerun: Image processing stages

---

## 🎯 Quick Start Template

```bash
# 1. Create Needle project
# In Unity: File → New Scene → "Minimal (Needle)"

# 2. Add RerunLogger.ts to src/scripts/

# 3. Create rerun_server.py

# 4. Install dependencies
pip install rerun-sdk websockets

# 5. Run both
python rerun_server.py  # Terminal 1
npm run dev             # Terminal 2 (in Needle project)

# 6. Add RerunLogger component in Unity
# 7. Click Play!
```

---

## 🔗 Resources

### **Rerun**
- [Rerun Docs](https://www.rerun.io/docs)
- [Python API](https://ref.rerun.io/docs/python)
- [Examples](https://www.rerun.io/examples)
- [Web Viewer](https://www.rerun.io/viewer)

### **Needle Engine**
- [Needle Docs](https://engine.needle.tools/docs/)
- [Scripting Guide](https://engine.needle.tools/docs/scripting)
- [Samples](https://engine.needle.tools/samples/)

### **Integration Examples**
- [Three.js + Data Viz](https://threejs.org/examples/#webgl_geometry_colors)
- [WebSocket Communication](https://developer.mozilla.org/en-US/docs/Web/API/WebSocket)

---

## 💡 Best Practices

1. **Performance**
   - Log at reasonable intervals (100ms+)
   - Batch data when possible
   - Use WebSocket compression

2. **Data Organization**
   - Use clear entity paths: `world/robot/sensor_01`
   - Consistent naming conventions
   - Hierarchical structure

3. **Development**
   - Test locally first
   - Use environment variables for URLs
   - Handle connection failures gracefully

4. **Production**
   - Secure WebSocket connections (WSS)
   - Rate limiting
   - Authentication if needed

---

## 🚀 Next Steps

1. ✅ Get Needle Engine running (you're here!)
2. Install Rerun SDK
3. Create RerunLogger component
4. Set up Python backend
5. Test integration locally
6. Build your use case!

---

**Your Needle Engine project is ready to integrate with Rerun!**

Start with the simple logging example and expand from there. 🎉
