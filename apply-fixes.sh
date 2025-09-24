#!/bin/bash

echo "🔧 Applying PowerShell script execution fixes to snap-happy MCP server..."

# Backup original file
cp src/screenshot.ts src/screenshot.ts.backup
echo "✅ Created backup: src/screenshot.ts.backup"

# Apply the fixed version
cp src/screenshot-fixed.ts src/screenshot.ts
echo "✅ Applied fixes to: src/screenshot.ts"

# Rebuild the TypeScript
echo "🔨 Rebuilding TypeScript..."
npm run build

if [ $? -eq 0 ]; then
    echo "✅ Build completed successfully!"
    echo ""
    echo "🎉 Fixes applied! The following issues have been resolved:"
    echo "   • Fixed platform detection for WSL2/Windows scenarios"
    echo "   • Fixed file extension handling (no more 'undefined' extensions)"
    echo "   • Improved PowerShell script execution with -File instead of -Command"
    echo "   • Added comprehensive error logging and debugging"
    echo "   • Enhanced error handling and cleanup"
    echo ""
    echo "📝 Test the fixes by running:"
    echo "   • TakeScreenshot - should now work properly"
    echo "   • ListWindows - should now work with improved script handling"
    echo ""
    echo "🔍 Check logs in Claude Desktop console for debug information"
else
    echo "❌ Build failed. Restoring backup..."
    cp src/screenshot.ts.backup src/screenshot.ts
    echo "🔄 Backup restored. Please check TypeScript errors."
fi