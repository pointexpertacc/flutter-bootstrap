# Flutter-React SPA Integration Implementation

## ✅ Completed Implementation

### 1. Dependencies Added
- Added `webview_flutter: ^4.4.2` to `pubspec.yaml`

### 2. WebView Screen Created
- **File**: `lib/screens/webview_screen.dart`
- **Features**:
  - Fullscreen WebView (no Flutter chrome)
  - Loads `https://pointexpert.in/ds/view-plan`
  - JavaScript channel for React → Flutter communication
  - Error handling with retry functionality
  - Loading indicator
  - Navigation restricted to pointexpert.in domain

### 3. Navigation Buttons Added
Added "Open Point Expert" buttons to all main screens:
- **Home Screen**: `lib/view/home/components/body.dart`
- **Bag Screen**: `lib/view/bag/widget/body.dart` 
- **Profile Screen**: `lib/view/profile/widget/body.dart`

### 4. Network Configuration
- **Android**: Added `android:usesCleartextTraffic="true"` in `AndroidManifest.xml`
- **iOS**: Added NSAppTransportSecurity configuration in `Info.plist`

## 🔧 React SPA Integration Required

### JavaScript Bridge Code
Add this to your React application at `https://pointexpert.in/ds/view-plan`:

```javascript
class FlutterBridge {
  constructor() {
    this.isFlutterWebView = this.detectFlutterWebView();
    this.setupNavigationListener();
  }

  detectFlutterWebView() {
    return window.flutterChannel !== undefined;
  }

  setupNavigationListener() {
    if (!this.isFlutterWebView) return;

    // Listen for navigation changes
    window.addEventListener('popstate', this.handleNavigationChange.bind(this));
    
    // Listen for programmatic navigation
    const originalPushState = window.history.pushState;
    const originalReplaceState = window.history.replaceState;
    
    window.history.pushState = function(...args) {
      originalPushState.apply(window.history, args);
      setTimeout(() => this.checkNavigationStack(), 0);
    }.bind(this);
    
    window.history.replaceState = function(...args) {
      originalReplaceState.apply(window.history, args);
      setTimeout(() => this.checkNavigationStack(), 0);
    }.bind(this);
  }

  handleNavigationChange() {
    this.checkNavigationStack();
  }

  checkNavigationStack() {
    // Check if we're at the root of the SPA
    const isAtRoot = this.isAtRootRoute();
    const hasNoHistory = window.history.length <= 1;
    
    if (isAtRoot && hasNoHistory) {
      this.notifyNavigationStackEmpty();
    }
  }

  isAtRootRoute() {
    // Check if current path is the root
    const currentPath = window.location.pathname;
    const rootPaths = ['/ds/view-plan', '/ds/view-plan/'];
    return rootPaths.includes(currentPath) || currentPath === '/';
  }

  notifyNavigationStackEmpty() {
    if (this.isFlutterWebView) {
      window.flutterChannel.postMessage(JSON.stringify({
        action: 'navigationStackEmpty',
        timestamp: Date.now(),
        path: window.location.pathname
      }));
    }
  }
}

// Initialize the bridge
const flutterBridge = new FlutterBridge();

// Export for use in other components
export default flutterBridge;
```

### Alternative: React Router Hook
If you use React Router, add this hook:

```javascript
import { useEffect } from 'react';
import { useLocation, useNavigationType } from 'react-router-dom';

function useFlutterBridge() {
  const location = useLocation();
  const navigationType = useNavigationType();

  useEffect(() => {
    if (window.flutterChannel) {
      // Check if we're at root and navigation is POP (back button)
      const isAtRoot = location.pathname === '/ds/view-plan' || location.pathname === '/';
      const isBackNavigation = navigationType === 'POP';
      
      if (isAtRoot && isBackNavigation && window.history.length <= 1) {
        window.flutterChannel.postMessage(JSON.stringify({
          action: 'navigationStackEmpty',
          timestamp: Date.now(),
          path: location.pathname
        }));
      }
    }
  }, [location, navigationType]);
}

// Use in your main App component
function App() {
  useFlutterBridge();
  
  // Your existing app code
  return (
    // Your React Router setup
  );
}
```

## 🌐 Server Configuration Required

### CORS and Frame Headers
Add to your server configuration for `pointexpert.in`:

**Nginx**:
```nginx
add_header X-Frame-Options "ALLOWALL";
add_header Access-Control-Allow-Origin "*";
add_header Content-Security-Policy "frame-ancestors *;";
```

**Express.js**:
```javascript
app.use((req, res, next) => {
  res.header('X-Frame-Options', 'ALLOWALL');
  res.header('Access-Control-Allow-Origin', '*');
  res.header('Content-Security-Policy', "frame-ancestors *;");
  next();
});
```

## 🚀 How It Works

### Navigation Flow:
1. **Flutter → React**: User taps "Open Point Expert" button → WebView loads React app
2. **React Internal Navigation**: Users navigate within React app normally
3. **React → Flutter**: When React navigation stack is empty, React calls Flutter
4. **Flutter**: Automatically pops WebView screen and returns to native app

### Communication:
- **Flutter → React**: WebView loads URL
- **React → Flutter**: JavaScript channel messages for navigation stack empty

## 🧪 Testing

1. **Install Dependencies**: Run `flutter pub get`
2. **Run App**: `flutter run`
3. **Test Navigation**:
   - Tap "Open Point Expert" on any screen
   - Navigate within React app
   - Use React's back navigation until root
   - Verify automatic return to Flutter

## 📱 File Structure
```
lib/
├── screens/
│   └── webview_screen.dart              # NEW: Fullscreen WebView
├── view/
│   ├── home/components/body.dart        # MODIFY: Added WebView button
│   ├── bag/widget/body.dart             # MODIFY: Added WebView button  
│   └── profile/widget/body.dart        # MODIFY: Added WebView button
├── main.dart                          # NO CHANGES
└── pubspec.yaml                       # MODIFY: Added webview_flutter
```

## 🎯 Next Steps

1. **Add JavaScript bridge** to your React app at `https://pointexpert.in/ds/view-plan`
2. **Configure server headers** for CORS/frame embedding
3. **Test** the complete integration
4. **Optional**: Add more sophisticated navigation state tracking in React

The implementation provides a clean separation of concerns with minimal Flutter changes and seamless user experience.