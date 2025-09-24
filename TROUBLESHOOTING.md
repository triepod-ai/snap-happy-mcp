# Troubleshooting Guide

This guide covers common issues and solutions for the Snap Happy MCP server, with special focus on Windows/WSL2 compatibility.

## Quick Diagnosis

### 1. Check Platform Detection

Run this to see how your platform is detected:

```bash
node -e "console.log('Platform:', process.platform); console.log('WSL:', process.env.WSL_DISTRO_NAME);"
```

**Expected outputs:**
- **Windows**: `Platform: win32, WSL: undefined`
- **WSL2**: `Platform: linux, WSL: Ubuntu-22.04` (or your distro name)
- **macOS**: `Platform: darwin, WSL: undefined`
- **Linux**: `Platform: linux, WSL: undefined`

### 2. Test MCP Server

```bash
# Test tools listing
echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/list", "params": {}}' | node dist/index.js

# Test screenshot capture
echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "TakeScreenshot", "arguments": {}}}' | node dist/index.js
```

## Windows/WSL2 Issues

### Issue: "PowerShell execution failed"

**Symptoms:**
```
[ERROR] PowerShell execution failed: spawn ENOENT
[ERROR] Command attempted: "powershell" -ExecutionPolicy Bypass -File "C:\path\to\script.ps1"
```

**Solutions:**

1. **Check PowerShell Installation:**
   ```bash
   # From WSL2
   /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -version

   # From Windows
   powershell -version
   ```

2. **Verify PowerShell Path in WSL2:**
   ```bash
   ls -la /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe
   ```

3. **Check Execution Policy (Windows):**
   ```powershell
   Get-ExecutionPolicy
   # If Restricted, run:
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

### Issue: Path Conversion Problems

**Symptoms:**
```
[DEBUG] PowerShell script path (WSL): /mnt/c/path/to/script.ps1
[DEBUG] PowerShell script path (Win): undefined:\undefined
[ERROR] Screenshot file was not created
```

**Solutions:**

1. **Verify WSL Mount Points:**
   ```bash
   # Check your C: drive mount
   ls -la /mnt/c/

   # Verify your screenshot directory
   ls -la /mnt/c/Users/$USER/Desktop/
   ```

2. **Use Absolute Paths:**
   ```bash
   export SNAP_HAPPY_SCREENSHOT_PATH="/mnt/c/Users/$(whoami)/Screenshots"
   ```

3. **Test Path Conversion Manually:**
   ```bash
   node -e "
   const path = '/mnt/c/Users/test/Screenshots';
   const parts = path.split('/');
   const drive = parts[2].toUpperCase();
   const remaining = parts.slice(3).join('\\');
   console.log('Windows path:', drive + ':\\' + remaining);
   "
   ```

### Issue: "File extension undefined" Errors

**Symptoms:**
```
[ERROR] Failed to take screenshot: Cannot read properties of undefined (reading 'substring')
```

**Solution:**

This was fixed in v1.0.8. Update to the latest version:

```bash
npm install -g @mariozechner/snap-happy@latest
```

If you're running from source, ensure you have the latest code with the robust extension handling.

### Issue: WSL2 Not Detected Properly

**Symptoms:**
- Linux screenshot tools (gnome-screenshot/scrot) being used instead of PowerShell
- Path conversion not working

**Solutions:**

1. **Check WSL Environment Variable:**
   ```bash
   echo $WSL_DISTRO_NAME
   # Should output your distro name like "Ubuntu-22.04"
   ```

2. **Force Windows Platform (if needed):**
   ```bash
   node -e "process.env.WSL_DISTRO_NAME='Ubuntu-22.04'; require('./dist/index.js')"
   ```

3. **Verify WSL2 vs WSL1:**
   ```bash
   wsl -l -v
   # Should show VERSION 2 for your distro
   ```

## macOS Issues

### Issue: Screen Recording Permissions

**Symptoms:**
```
No windows found. This may require granting Screen Recording permissions
```

**Solutions:**

1. **Grant Screen Recording Permission:**
   - System Preferences → Security & Privacy → Privacy → Screen Recording
   - Add Terminal (or your MCP client) to the allowed applications
   - Restart the application after granting permissions

2. **Test Native Utilities:**
   ```bash
   # Test window listing
   ./dist/native/list-windows

   # Test window capture
   ./dist/native/capture-window 123 /tmp/test.png
   ```

### Issue: Native Utilities Missing

**Symptoms:**
```
spawn ENOENT: native utility not found
```

**Solutions:**

1. **Rebuild Native Utilities:**
   ```bash
   npm run build:native
   ```

2. **Check Xcode Command Line Tools:**
   ```bash
   xcode-select --install
   ```

3. **Verify Universal Binaries:**
   ```bash
   file dist/native/list-windows
   # Should show: Mach-O universal binary
   ```

## Linux Issues

### Issue: Screenshot Tools Missing

**Symptoms:**
```
spawn ENOENT: gnome-screenshot not found
```

**Solutions:**

1. **Install Required Tools:**
   ```bash
   # Ubuntu/Debian
   sudo apt install gnome-screenshot scrot

   # Fedora/RHEL
   sudo dnf install gnome-screenshot scrot

   # Arch Linux
   sudo pacman -S gnome-screenshot scrot
   ```

2. **Test Tools Manually:**
   ```bash
   gnome-screenshot --file=/tmp/test.png
   # or
   scrot /tmp/test.png
   ```

## General Issues

### Issue: "Screenshot path is not writable"

**Solutions:**

1. **Check Directory Permissions:**
   ```bash
   ls -la $(dirname $SNAP_HAPPY_SCREENSHOT_PATH)
   ```

2. **Create Directory Manually:**
   ```bash
   mkdir -p "$SNAP_HAPPY_SCREENSHOT_PATH"
   chmod 755 "$SNAP_HAPPY_SCREENSHOT_PATH"
   ```

3. **Test Write Permissions:**
   ```bash
   touch "$SNAP_HAPPY_SCREENSHOT_PATH/test.txt"
   rm "$SNAP_HAPPY_SCREENSHOT_PATH/test.txt"
   ```

### Issue: "No screenshots found"

**Solutions:**

1. **Check Directory Contents:**
   ```bash
   ls -la "$SNAP_HAPPY_SCREENSHOT_PATH"/*.png
   ```

2. **Verify File Extensions:**
   - Screenshots must have `.png` extension
   - Check for case sensitivity issues

3. **Test Screenshot Creation:**
   ```bash
   # Take a manual screenshot to verify directory
   echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "TakeScreenshot", "arguments": {}}}' | node dist/index.js
   ```

## Debug Mode

### Enable Comprehensive Logging

The server includes built-in debug logging. Watch console output for:

- `[DEBUG]`: Path conversions, script locations, command execution
- `[ERROR]`: Detailed error information with context
- `[INFO]`: General operational information

### Common Debug Patterns

**Successful WSL2 Screenshot:**
```
[DEBUG] PowerShell script path (WSL): /mnt/c/temp/screenshot-123.ps1
[DEBUG] PowerShell script path (Win): C:\temp\screenshot-123.ps1
[DEBUG] PowerShell executable: /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe
```

**Successful Windows Window Listing:**
```
[DEBUG] ListWindows script path (WSL): /tmp/list-windows-456.ps1
[DEBUG] ListWindows script path (Win): C:\temp\list-windows-456.ps1
```

### Manual Testing Commands

**Test Platform Detection:**
```bash
node -e "
const { getCurrentPlatform } = require('./dist/screenshot.js');
console.log('Detected platform:', getCurrentPlatform());
"
```

**Test Path Conversion:**
```bash
node -e "
const path = '/mnt/c/Users/test/file.txt';
console.log('Original:', path);
if (path.startsWith('/mnt/')) {
  const parts = path.split('/');
  const drive = parts[2].toUpperCase();
  const remaining = parts.slice(3).join('\\');
  console.log('Converted:', drive + ':\\\\' + remaining);
}
"
```

## Environment Validation Script

Create this script to validate your setup:

```bash
#!/bin/bash
# validate-setup.sh

echo "=== Snap Happy Environment Validation ==="

echo "Platform: $(node -e 'console.log(process.platform)')"
echo "WSL Distro: ${WSL_DISTRO_NAME:-'Not in WSL'}"
echo "Screenshot Path: ${SNAP_HAPPY_SCREENSHOT_PATH:-'Not set'}"

if [[ -n "$WSL_DISTRO_NAME" ]]; then
    echo "PowerShell: $(ls -la /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe 2>/dev/null | cut -d' ' -f1 || echo 'Not found')"
fi

if [[ -n "$SNAP_HAPPY_SCREENSHOT_PATH" ]]; then
    echo "Directory exists: $(test -d "$SNAP_HAPPY_SCREENSHOT_PATH" && echo 'Yes' || echo 'No')"
    echo "Directory writable: $(test -w "$SNAP_HAPPY_SCREENSHOT_PATH" && echo 'Yes' || echo 'No')"
fi

echo "Node.js: $(node --version)"
echo "npm packages: $(npm list -g @mariozechner/snap-happy 2>/dev/null | grep snap-happy || echo 'Not installed globally')"

echo "=== End Validation ==="
```

## Getting Help

If you're still experiencing issues after following this guide:

1. **Check the Console Output**: Look for `[DEBUG]` and `[ERROR]` messages
2. **Verify Environment**: Use the validation script above
3. **Test Step by Step**: Use the manual testing commands
4. **Create an Issue**: Include:
   - Platform information (`process.platform`, `WSL_DISTRO_NAME`)
   - Full error messages and debug output
   - Environment variable settings
   - Output of validation script

Remember that version 1.0.8 includes significant Windows/WSL2 improvements, so ensure you're running the latest version before troubleshooting.