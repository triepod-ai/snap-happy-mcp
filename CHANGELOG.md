# Changelog

All notable changes to the Snap Happy MCP server will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.8] - 2024-12-24

### Added
- **Enhanced Platform Detection**: Added `getCurrentPlatform()` function with robust Windows/WSL2 detection
- **Automatic WSL Path Conversion**: Seamless conversion from WSL paths (`/mnt/c/`) to Windows paths (`C:\`)
- **Debug Logging System**: Comprehensive debug logging with `[DEBUG]` and `[ERROR]` prefixes for troubleshooting
- **Windows PowerShell Integration**: Full PowerShell script execution with .NET Framework APIs
- **Windows Window Listing**: `ListWindows()` functionality now supported on Windows platforms
- **Enhanced Error Reporting**: Detailed error messages with script paths and PowerShell executable locations

### Fixed
- **WSL2 Platform Detection**: Now properly detects Windows even in WSL2 environments using `WSL_DISTRO_NAME` environment variable
- **PowerShell Script Execution**: Changed from `-Command` to `-File` parameter for better reliability and error handling
- **File Extension Handling**: Fixed "undefined" extension errors by using robust `substring()` methods instead of regex
- **Path Conversion Logic**: Enhanced WSL to Windows path conversion with proper drive letter handling
- **Temporary Script Management**: Improved creation and cleanup of temporary PowerShell script files
- **Screenshot Optimization**: Fixed file extension replacement logic in optimization functions

### Enhanced
- **Error Handling**: Added comprehensive error reporting with context for debugging failures
- **Resource Cleanup**: Improved temporary file cleanup with proper error handling
- **PowerShell Path Resolution**: Intelligent PowerShell executable path detection for WSL2 environments
- **Console Logging**: Added detailed logging for script paths, command execution, and file operations

### Technical Changes
- **Platform Detection Algorithm**: Forces Windows platform detection when `WSL_DISTRO_NAME` is present
- **File Path Handling**: Robust substring-based extension replacement preventing "undefined" errors
- **PowerShell Execution**: Switched to `-File` parameter with temporary script files for better reliability
- **Debug Instrumentation**: Added comprehensive logging throughout the screenshot and window listing workflows

### Working Features (Windows/WSL2)
- ✅ **ListWindows**: Successfully enumerates Windows applications with IDs, titles, and positions
- ✅ **TakeScreenshot**: Captures full desktop screenshots with .NET Framework integration
- ✅ **GetLastScreenshot**: Retrieves most recent screenshot as base64-encoded PNG data
- ✅ **Path Conversion**: Automatic WSL to Windows path translation
- ✅ **Error Reporting**: Detailed error messages for troubleshooting

### Known Limitations
- Window-specific screenshots (`windowId` parameter) only supported on macOS
- All Windows screenshots are full desktop captures
- Linux window listing not yet implemented

## [1.0.7] - 2024-11-15

### Added
- Cross-platform screenshot functionality
- macOS window-specific capture support
- Base MCP server implementation

### Fixed
- Initial platform compatibility issues
- Basic screenshot capture functionality

## [1.0.6] - 2024-10-30

### Added
- Initial MCP server implementation
- Basic screenshot tools (GetLastScreenshot, TakeScreenshot, ListWindows)
- macOS native utilities for window capture

---

## Upgrade Notes

### From 1.0.7 to 1.0.8

This update significantly improves Windows and WSL2 compatibility:

1. **Automatic WSL Detection**: No configuration changes needed - WSL2 environments are automatically detected
2. **Path Conversion**: WSL paths like `/mnt/c/Screenshots` are automatically converted to Windows format
3. **Debug Logging**: Console output now includes detailed debug information for troubleshooting
4. **Enhanced Error Reporting**: More detailed error messages help identify configuration issues

### Recommended Environment Variables

```bash
# WSL2 users
export SNAP_HAPPY_SCREENSHOT_PATH="/mnt/c/Users/username/Screenshots"

# Windows users
export SNAP_HAPPY_SCREENSHOT_PATH="C:\Users\username\Screenshots"

# macOS/Linux users
export SNAP_HAPPY_SCREENSHOT_PATH="/Users/username/Desktop/Screenshots"
```

### Testing Your Setup

After upgrading, test the functionality:

```bash
# Test window listing (Windows/macOS)
echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "ListWindows", "arguments": {}}}' | node dist/index.js

# Test screenshot capture
echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "TakeScreenshot", "arguments": {}}}' | node dist/index.js
```

Check console output for `[DEBUG]` messages to verify path conversion and PowerShell integration.