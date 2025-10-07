# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Snap Happy is a Model Context Protocol (MCP) server that provides cross-platform screenshot functionality for AI assistants. It enables programmatic screenshot capture and retrieval across macOS, Linux, Windows, and WSL2 environments.

## Development Commands

```bash
# Watch mode for active development (auto-recompiles TypeScript)
npm run dev

# Build TypeScript only
npm run build

# Build for development (current architecture only, faster)
npm run build:dev

# Build native utilities (universal binaries for distribution)
npm run build:native

# Build native utilities (development, current architecture)
npm run build:native:dev

# Run all tests
npm test

# Start the MCP server
npm start
```

## Testing

```bash
# Run test suite
npm test

# Add to Claude Code for local testing (after building)
claude mcp add snap-happy node /path/to/snap-happy/dist/index.js

# Test with Claude Code
echo "Take a screenshot" | claude -p
echo "Show me the last screenshot" | claude -p

# Test with JSON-RPC directly
echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "ListWindows", "arguments": {}}}' | node dist/index.js
echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "TakeScreenshot", "arguments": {"windowId": 2}}}' | node dist/index.js
```

## Architecture

### Core Components

**src/index.ts** - MCP server entry point
- Sets up StdioServerTransport for JSON-RPC communication
- Registers tool handlers (GetLastScreenshot, TakeScreenshot, ListWindows)
- Handles tool call routing and error responses

**src/screenshot.ts** - Screenshot implementation
- Cross-platform screenshot logic with WSL2/Windows detection
- Platform-specific implementations:
  - **macOS**: Uses `screencapture` command + native Swift utilities for window capture
  - **Linux**: Uses `gnome-screenshot` or `scrot`
  - **Windows/WSL2**: PowerShell with .NET Framework integration, automatic path conversion
- Window listing and capture functionality
- Screenshot optimization (resize, format conversion, quality adjustment)

**src/tools.ts** - MCP tool definitions
- Tool schemas for GetLastScreenshot, TakeScreenshot, ListWindows
- Input validation schemas with parameter descriptions

### Platform Detection and WSL2 Handling

The codebase uses `getCurrentPlatform()` in src/screenshot.ts:11-17 to detect Windows/WSL2 environments:
- Checks `WSL_DISTRO_NAME` environment variable for WSL2 detection
- Forces platform to 'win32' when in WSL or native Windows
- Automatically converts WSL paths (`/mnt/c/`) to Windows paths (`C:\`)

### Native Utilities (macOS)

Located in `native/` directory with Swift implementations:
- **list-windows.swift**: Uses Core Graphics APIs to enumerate visible windows
- **capture-window.swift**: Captures specific windows by cgWindowID (ignores overlapping windows)
- **Makefile**: Builds universal binaries (Intel + Apple Silicon)

Native binaries are located at runtime in `dist/native/` (or `src/native/` for tsx development mode). Path resolution in src/screenshot.ts:115-122 handles both locations.

### Windows Implementation Details

Windows screenshot capture (src/screenshot.ts:139-280):
1. Generates PowerShell script with .NET Framework calls
2. Writes script to temporary file (handles WSL path conversion)
3. Executes via PowerShell with `-ExecutionPolicy Bypass`
4. Cleans up temporary script files

For window-specific capture on Windows:
- Uses `PrintWindow` Win32 API via P/Invoke
- Handles minimized windows (restores before capture)
- Window handles (cgWindowID) obtained from ListWindows

## Key Patterns

### Error Handling
- All functions throw descriptive errors with context
- Main handler in src/index.ts:156-168 catches and formats errors as MCP responses
- Debug logging on stderr for Windows/WSL2 troubleshooting

### Configuration
- Uses `SNAP_HAPPY_SCREENSHOT_PATH` environment variable
- Defaults to `~/Desktop/snaphappy` if not set (src/screenshot.ts:349-359)
- Creates directories automatically with validation

### Screenshot Optimization
- Optional resize (maxWidth/maxHeight with aspect ratio preservation)
- Format conversion (PNG/JPEG)
- JPEG quality control (1-100)
- `returnPath` option to avoid base64 encoding large images

## Important Implementation Notes

1. **Path Handling**: When working with Windows/WSL2 code, always use the path conversion logic for WSL paths starting with `/mnt/`

2. **Native Utility Discovery**: The code checks multiple paths for native utilities to support both `tsx` (development) and `node` (distribution) execution

3. **Temporary Files**: PowerShell scripts are written to temp files and cleaned up in finally blocks to prevent file accumulation

4. **Base64 Encoding**: Screenshots are returned as base64-encoded PNG/JPEG data in MCP responses unless `returnPath: true`

5. **Window IDs**:
   - ListWindows assigns sequential IDs (not window handles)
   - TakeScreenshot uses these IDs to find the actual window handle/cgWindowID
   - Always call ListWindows before capturing specific windows

## Publishing

The package is published to npm as `@mariozechner/snap-happy`. Before publishing:
1. Build TypeScript: `npm run build`
2. Native binaries are pre-built and checked into the repo (not built during `prepublishOnly`)
3. The `files` field in package.json controls what gets published

## Environment Configuration

Set screenshot directory:
```bash
export SNAP_HAPPY_SCREENSHOT_PATH="/path/to/screenshots"
```

For WSL2, paths are automatically converted:
```bash
# WSL path (automatically converted)
export SNAP_HAPPY_SCREENSHOT_PATH="/mnt/c/Users/username/Screenshots"

# Windows path also works
export SNAP_HAPPY_SCREENSHOT_PATH="C:\Users\username\Screenshots"
```

## Troubleshooting

- **macOS permissions**: Screen Recording permission required in System Preferences
- **Linux**: Install `gnome-screenshot` or `scrot` package
- **Windows/WSL2**: Debug logging appears on stderr (console.error calls in src/screenshot.ts)
- **Native utility errors**: Check that binaries exist in `dist/native/` after building
