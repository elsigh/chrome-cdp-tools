#!/bin/bash

# Chrome CDP development tools startup script
# Usage: ./start.sh [--server=dev|build]
#   --server=dev   (default) Start dev server if port 3000 is free
#   --server=build Build and start production server if port 3000 is free

# Parse arguments
SERVER_MODE="dev"
while [[ $# -gt 0 ]]; do
  case $1 in
    --server=*)
      SERVER_MODE="${1#*=}"
      shift
      ;;
    *)
      echo "Unknown option $1"
      echo "Usage: $0 [--server=dev|build]"
      exit 1
      ;;
  esac
done

PROJECT_DIR="$(pwd)"
echo "🚀 Starting Chrome CDP development environment..."
echo "📁 Project directory: $PROJECT_DIR"
echo "🔧 Server mode: $SERVER_MODE"

# Stop any existing processes for clean restart
echo "🧹 Stopping existing processes..."
pkill -f 'browser-logger' 2>/dev/null && echo "   Stopped existing browser logger" || true
pkill -f 'pnpm dev' 2>/dev/null && echo "   Stopped existing dev server" || true
pkill -f 'pnpm start' 2>/dev/null && echo "   Stopped existing production server" || true

# Clear previous log files for fresh session
echo "🧹 Clearing previous logs..."
> ~/chrome-cdp-tools/server.log
> ~/chrome-cdp-tools/browser.log
> ~/chrome-cdp-tools/browser-logger.log

# Check if any server is running on port 3000
if curl -s http://localhost:3000 >/dev/null 2>&1; then
    echo "✅ Server already running on port 3000"
else
    case $SERVER_MODE in
        dev)
            echo "🏃 Starting dev server..."
            pnpm dev > ~/chrome-cdp-tools/server.log 2>&1 &
            SERVER_PID=$!
            echo "✅ Dev server started (PID: $SERVER_PID)"
            ;;
        build)
            echo "🏗️  Building and starting production server..."
            echo "📦 Running pnpm build..."
            if pnpm build; then
                echo "✅ Build successful"
                echo "🚀 Starting production server..."
                pnpm start > ~/chrome-cdp-tools/server.log 2>&1 &
                SERVER_PID=$!
                echo "✅ Production server started (PID: $SERVER_PID)"
            else
                echo "❌ Build failed"
                exit 1
            fi
            ;;
        *)
            echo "❌ Invalid server mode: $SERVER_MODE. Use 'dev' or 'build'"
            exit 1
            ;;
    esac
    
    # Wait for server to be ready
    echo "⏳ Waiting for server to be ready..."
    while ! curl -s http://localhost:3000 >/dev/null 2>&1; do
        sleep 1
    done
    echo "✅ Server ready!"
fi

# Use dedicated Chrome debugging profile in tools directory
CHROME_DEBUG_DIR="$HOME/chrome-cdp-tools/profile"
echo "🔧 Chrome setup: Using dedicated debugging profile at $CHROME_DEBUG_DIR"
echo "📋 Please close ALL Chrome windows first, then Chrome will restart with debugging..."
sleep 2

# Create debugging profile directory if it doesn't exist
mkdir -p "$CHROME_DEBUG_DIR"

echo "🌐 Starting Chrome with debugging enabled..."
/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --user-data-dir="$CHROME_DEBUG_DIR" --remote-debugging-port=9222 http://localhost:3000 > /dev/null 2>&1 &

# Wait for Chrome debugging to be available
echo "⏳ Waiting for Chrome debugging port..."
while ! curl -s http://localhost:9222/json/version >/dev/null 2>&1; do
    sleep 1
done
echo "✅ Chrome debugging active!"

# Start browser logger
echo "📊 Starting browser logger..."
npx tsx ~/chrome-cdp-tools/browser-logger.ts > ~/chrome-cdp-tools/browser-logger.log 2>&1 &
LOGGER_PID=$!

# Wait a moment and check if logger is still running
sleep 2
if ! kill -0 $LOGGER_PID 2>/dev/null; then
    echo "❌ Browser logger failed to start or connect to Chrome"
    echo "📋 Check browser-logger.log for details"
    exit 1
fi
echo "✅ Browser logger started (PID: $LOGGER_PID)"

# Set up cleanup on exit
cleanup() {
    echo ""
    echo "🧹 Cleaning up development environment..."
    echo "🛑 Stopping server..."
    pkill -f 'pnpm dev' 2>/dev/null && echo "   Dev server stopped" || true
    pkill -f 'pnpm start' 2>/dev/null && echo "   Production server stopped" || true
    echo "🛑 Stopping browser logger..."
    pkill -f 'browser-logger' 2>/dev/null || echo "   No browser logger to stop"
    echo "✅ Cleanup complete"
    exit 0
}

# Trap signals for cleanup
trap cleanup SIGINT SIGTERM

echo ""
echo "🎉 Development environment ready!"
echo "📊 Server logs: tail -f ~/chrome-cdp-tools/server.log"
echo "🌐 Browser logs: tail -f ~/chrome-cdp-tools/browser.log"
echo ""
echo "Development processes running in background."
echo "Use Ctrl+C to stop all processes or 'pkill -f \"browser-logger\"' to stop manually."