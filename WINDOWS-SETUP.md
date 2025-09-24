# Windows & WSL2 Setup Guide

Complete setup guide for using Snap Happy MCP server on Windows and WSL2 environments.

## Quick Start

### Windows (Native)

1. **Install the package:**
   ```cmd
   npm install -g @mariozechner/snap-happy
   ```

2. **Set screenshot directory:**
   ```cmd
   set SNAP_HAPPY_SCREENSHOT_PATH=C:\Users\%USERNAME%\Screenshots
   ```

3. **Test the installation:**
   ```cmd
   echo {"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "TakeScreenshot", "arguments": {}}} | snap-happy
   ```

### WSL2 (Recommended)

1. **Install the package:**
   ```bash
   npm install -g @mariozechner/snap-happy
   ```

2. **Set screenshot directory:**
   ```bash
   export SNAP_HAPPY_SCREENSHOT_PATH="/mnt/c/Users/$(whoami)/Screenshots"
   ```

3. **Test the installation:**
   ```bash
   echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "TakeScreenshot", "arguments": {}}}' | snap-happy
   ```

## Detailed Setup

### Prerequisites

**Windows Requirements:**
- Windows 10/11 with PowerShell 5.1+ (included by default)
- .NET Framework (usually pre-installed)
- Node.js 18+ ([download here](https://nodejs.org/))

**WSL2 Requirements:**
- WSL2 installed and configured
- Ubuntu, Debian, or other supported Linux distribution
- Node.js 18+ installed in WSL2
- Access to Windows PowerShell from WSL2

### Installation Methods

#### Method 1: NPM Global Installation (Recommended)

```bash
# Install globally
npm install -g @mariozechner/snap-happy

# Verify installation
snap-happy --version
```

#### Method 2: Direct from GitHub

```bash
# Clone and build
git clone <repository-url>
cd snap-happy
npm install
npm run build

# Test locally
node dist/index.js
```

#### Method 3: Using npx (No Installation)

```bash
# Run directly without installing
npx @mariozechner/snap-happy
```

## Environment Configuration

### Screenshot Directory Setup

The server needs a writable directory for storing screenshots:

**Windows (Command Prompt):**
```cmd
set SNAP_HAPPY_SCREENSHOT_PATH=C:\Users\%USERNAME%\Screenshots
mkdir "%SNAP_HAPPY_SCREENSHOT_PATH%" 2>nul
```

**Windows (PowerShell):**
```powershell
$env:SNAP_HAPPY_SCREENSHOT_PATH = "C:\Users\$env:USERNAME\Screenshots"
New-Item -ItemType Directory -Path $env:SNAP_HAPPY_SCREENSHOT_PATH -Force
```

**WSL2:**
```bash
export SNAP_HAPPY_SCREENSHOT_PATH="/mnt/c/Users/$(whoami)/Screenshots"
mkdir -p "$SNAP_HAPPY_SCREENSHOT_PATH"
```

### Persistent Environment Variables

**Windows (System-wide):**
1. Open "Environment Variables" in System Properties
2. Add `SNAP_HAPPY_SCREENSHOT_PATH` with your desired path
3. Restart terminal/applications

**WSL2 (Per-user):**
```bash
echo 'export SNAP_HAPPY_SCREENSHOT_PATH="/mnt/c/Users/$(whoami)/Screenshots"' >> ~/.bashrc
source ~/.bashrc
```

## MCP Server Configuration

### Claude Code Integration

**WSL2 Configuration (.claude/settings.local.json):**
```json
{
  "mcpServers": {
    "snap-happy": {
      "command": "npx",
      "args": ["@mariozechner/snap-happy"],
      "env": {
        "SNAP_HAPPY_SCREENSHOT_PATH": "/mnt/c/Users/username/Screenshots"
      }
    }
  }
}
```

**Windows Configuration:**
```json
{
  "mcpServers": {
    "snap-happy": {
      "command": "npx",
      "args": ["@mariozechner/snap-happy"],
      "env": {
        "SNAP_HAPPY_SCREENSHOT_PATH": "C:\\Users\\username\\Screenshots"
      }
    }
  }
}
```

### Alternative Configurations

**Using Node.js directly (WSL2):**
```json
{
  "mcpServers": {
    "snap-happy": {
      "command": "node",
      "args": ["/path/to/snap-happy/dist/index.js"],
      "env": {
        "SNAP_HAPPY_SCREENSHOT_PATH": "/mnt/c/Screenshots"
      }
    }
  }
}
```

**Using Node.js directly (Windows):**
```json
{
  "mcpServers": {
    "snap-happy": {
      "command": "node",
      "args": ["C:\\path\\to\\snap-happy\\dist\\index.js"],
      "env": {
        "SNAP_HAPPY_SCREENSHOT_PATH": "C:\\Screenshots"
      }
    }
  }
}
```

## Usage Examples

### Available Tools

The MCP server provides these tools:

1. **TakeScreenshot**: Captures a new screenshot
2. **GetLastScreenshot**: Returns the most recent screenshot
3. **ListWindows**: Lists all visible windows (Windows & macOS)

### Example Usage

**Take a Screenshot:**
```bash
echo '{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "tools/call",
  "params": {
    "name": "TakeScreenshot",
    "arguments": {}
  }
}' | snap-happy
```

**List All Windows (Windows only):**
```bash
echo '{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "tools/call",
  "params": {
    "name": "ListWindows",
    "arguments": {}
  }
}' | snap-happy
```

**Get Last Screenshot:**
```bash
echo '{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "tools/call",
  "params": {
    "name": "GetLastScreenshot",
    "arguments": {}
  }
}' | snap-happy
```

### With Claude Code

Once configured, you can use natural language:

```bash
claude -p "Take a screenshot of my desktop"
claude -p "Show me the last screenshot you took"
claude -p "List all open windows"
```

## Advanced Configuration

### PowerShell Execution Policy

If you encounter PowerShell execution errors:

```powershell
# Check current policy
Get-ExecutionPolicy

# Set policy for current user (recommended)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Or for all users (requires admin)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope LocalMachine
```

### Custom PowerShell Path

For non-standard PowerShell installations:

**Environment Variable (Windows):**
```cmd
set POWERSHELL_PATH=C:\Program Files\PowerShell\7\pwsh.exe
```

**Environment Variable (WSL2):**
```bash
export POWERSHELL_PATH="/mnt/c/Program Files/PowerShell/7/pwsh.exe"
```

### Network Drive Screenshots

For network drives in Windows:

```bash
# WSL2 access to network drive
export SNAP_HAPPY_SCREENSHOT_PATH="/mnt/z/Screenshots"

# Windows UNC path
set SNAP_HAPPY_SCREENSHOT_PATH=\\server\share\Screenshots
```

## Troubleshooting

### Common Issues

**Issue 1: "PowerShell not found"**
```bash
# Test PowerShell access from WSL2
/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -version

# If not found, check Windows installation
where powershell  # From Windows
```

**Issue 2: "Permission denied"**
```bash
# Check directory permissions
ls -la "$SNAP_HAPPY_SCREENSHOT_PATH"

# Fix permissions
chmod 755 "$SNAP_HAPPY_SCREENSHOT_PATH"
```

**Issue 3: "Path not found"**
```bash
# Verify mount points
mount | grep /mnt/c

# Check Windows drive access
ls -la /mnt/c/Users/
```

### Debug Mode

Enable debug output by monitoring console messages:

```bash
# Run with visible output
echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "TakeScreenshot", "arguments": {}}}' | snap-happy 2>&1
```

Look for these debug messages:
- `[DEBUG] PowerShell script path (WSL): ...`
- `[DEBUG] PowerShell script path (Win): ...`
- `[DEBUG] PowerShell executable: ...`

### Validation Script

Test your complete setup:

```bash
#!/bin/bash
# test-windows-setup.sh

echo "=== Snap Happy Windows Setup Test ==="

# Platform detection
echo "Platform: $(node -e 'console.log(process.platform)')"
echo "WSL Distro: ${WSL_DISTRO_NAME:-'Not WSL'}"

# Path validation
echo "Screenshot path: ${SNAP_HAPPY_SCREENSHOT_PATH}"
if [[ -n "$SNAP_HAPPY_SCREENSHOT_PATH" ]]; then
    echo "Directory exists: $(test -d "$SNAP_HAPPY_SCREENSHOT_PATH" && echo 'Yes' || echo 'No')"
fi

# PowerShell test
if [[ -n "$WSL_DISTRO_NAME" ]]; then
    echo "PowerShell test:"
    /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -Command "Write-Host 'PowerShell accessible'" 2>&1
fi

# MCP server test
echo "MCP server test:"
echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/list", "params": {}}' | timeout 5 snap-happy

echo "=== Test Complete ==="
```

## Performance Notes

### Optimization Tips

1. **Use Local Drives**: Store screenshots on local drives (C:) rather than network drives
2. **SSD Storage**: Use SSD storage for better performance
3. **Antivirus Exclusions**: Add screenshot directory to antivirus exclusions
4. **PowerShell Version**: PowerShell 5.1+ recommended for best compatibility

### Typical Performance

- **Screenshot Capture**: ~500-1000ms on modern hardware
- **Window Listing**: ~200-500ms depending on number of windows
- **Path Conversion**: <1ms overhead for WSL environments

## Security Considerations

### Permissions Required

- **Windows**: No special permissions required
- **WSL2**: Access to Windows filesystem via `/mnt/c/`
- **PowerShell**: Script execution permissions (usually allowed by default)

### Security Best Practices

1. **Limit Screenshot Directory**: Use dedicated directory for screenshots
2. **Regular Cleanup**: Set up automatic cleanup of old screenshots
3. **Network Isolation**: Avoid storing screenshots on network shares if possible
4. **Access Control**: Ensure only authorized users can access screenshot directory

### Sensitive Data Handling

The server:
- Does NOT upload screenshots to external services
- Stores screenshots locally only
- Provides base64 encoding for transport
- Cleans up temporary PowerShell scripts automatically

---

For additional help, see [TROUBLESHOOTING.md](TROUBLESHOOTING.md) or create an issue on GitHub with your platform information and error messages.