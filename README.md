# Chrome CDP Tools

A TypeScript-powered Chrome DevTools Protocol (CDP) logging and debugging toolkit for web development. Automatically captures browser logs, console output, network requests, and JavaScript errors while you develop.

## Features

- 🚀 **One-command startup** - Start dev server, Chrome with debugging, and log capture
- 🔍 **Automatic log capture** - Browser console, network requests, JavaScript errors
- ⚡ **Dev & Production modes** - Debug both development and production builds
- 🧹 **Clean sessions** - Fresh logs for each session
- 🔧 **Self-contained** - Chrome profile and logs in the tools directory
- 📝 **TypeScript** - Fully typed with proper error handling

## Quick Start

```bash
# Clone and setup
git clone https://github.com/elsigh/chrome-cdp-tools.git
cd chrome-cdp-tools
npm install playwright typescript tsx

# From your web project directory
~/chrome-cdp-tools/start.sh
```

## Usage

### Development Mode (Default)
```bash
# Starts dev server (pnpm dev) + Chrome debugging
~/chrome-cdp-tools/start.sh
```

### Production Mode  
```bash
# Builds and starts production server (pnpm build && pnpm start)
~/chrome-cdp-tools/start.sh --server=build
```

### Debug Existing Server
```bash
# If you already have a server on port 3000, just starts Chrome + logging
~/chrome-cdp-tools/start.sh
```

## What It Does

1. **Checks for existing server** on port 3000
2. **Starts server** (dev or build mode) if none running
3. **Launches Chrome** with debugging enabled using dedicated profile
4. **Starts browser logger** to capture all browser activity
5. **Opens localhost:3000** in the debugging Chrome instance

## Log Files

- **`~/chrome-cdp-tools/server.log`** - Server output (Next.js, Express, etc.)
- **`~/chrome-cdp-tools/browser.log`** - Browser activity (console, network, errors)

## Browser Log Format

```
[2025-08-28T20:45:22.263Z] [CONSOLE LOG] App initialized
[2025-08-28T20:45:22.535Z] [CONSOLE ERROR] ❌ Service Worker registration failed
[2025-08-28T20:45:22.257Z] [NETWORK REQUEST] GET http://localhost:3000/api/data
[2025-08-28T20:45:22.993Z] [NAVIGATION] http://localhost:3000/dashboard
```

## Requirements

- **Node.js** 16+ with npm/pnpm
- **Google Chrome** installed at default location
- **Project using port 3000** (configurable in source)

## How It Works

1. **Chrome CDP**: Uses Chrome DevTools Protocol for deep browser inspection
2. **Playwright**: TypeScript library for Chrome automation and CDP connection
3. **Dedicated Profile**: Chrome runs with isolated profile at `~/chrome-cdp-tools/profile`
4. **Real-time Logging**: Captures events as they happen, writes to structured log files

## Development

```bash
# Edit the browser logger
vi ~/chrome-cdp-tools/browser-logger.ts

# Edit the startup script  
vi ~/chrome-cdp-tools/start.sh

# Test changes
~/chrome-cdp-tools/start.sh
```

## Configuration

- **Port**: Change `TARGET_HOST` in `browser-logger.ts`
- **Chrome Profile**: Modify `CHROME_DEBUG_DIR` in `start.sh`
- **Log Location**: Update paths in both scripts

## Troubleshooting

### Chrome Won't Start with Debugging
- Close all Chrome windows before running
- Check if another process is using port 9222: `lsof -i :9222`

### No Browser Logs
- Verify Chrome debugging is active: `curl localhost:9222/json/version`
- Check browser-logger is running: `ps aux | grep browser-logger`

### Server Won't Start
- Check if port 3000 is in use: `lsof -i :3000`
- Verify your project has `pnpm dev` or `pnpm start` scripts

## License

MIT License - see [LICENSE](LICENSE) file.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test with your own web projects
5. Submit a pull request

## Why This Exists

Web development debugging often involves:
- Copy/pasting console errors
- Manually checking network tabs
- Switching between DevTools and code
- Losing browser state on refresh

This tool automates the tedious parts, giving you comprehensive logs while you focus on building.