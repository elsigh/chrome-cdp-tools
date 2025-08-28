#!/usr/bin/env npx tsx

import { chromium, Browser, Page, BrowserContext, Target } from 'playwright';
import { writeFileSync, appendFileSync } from 'fs';
import { join, dirname } from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);
const BROWSER_LOG_FILE = join(process.env.HOME!, 'chrome-cdp-tools', 'browser.log');
const CDP_PORT = 9222;
const TARGET_HOST = 'localhost:3000';

function logToBrowserFile(message: string): void {
  const timestamp = new Date().toISOString();
  appendFileSync(BROWSER_LOG_FILE, `[${timestamp}] ${message}\n`);
}

async function setupPageMonitoring(page: Page): Promise<void> {
  const url = page.url();
  
  // Only monitor pages on localhost:3000
  if (!url.includes(TARGET_HOST) && url !== 'about:blank') {
    return;
  }

  logToBrowserFile(`📄 New page: ${url}`);
  
  // Monitor console logs
  page.on('console', (msg) => {
    if (page.url().includes(TARGET_HOST)) {
      const level = msg.type().toUpperCase();
      const text = msg.text();
      logToBrowserFile(`[CONSOLE ${level}] ${text}`);
    }
  });
  
  // Monitor page errors
  page.on('pageerror', (error) => {
    if (page.url().includes(TARGET_HOST)) {
      logToBrowserFile(`[PAGE ERROR] ${error.message}`);
      if (error.stack) {
        logToBrowserFile(`[PAGE ERROR STACK] ${error.stack}`);
      }
    }
  });
  
  // Monitor network requests
  page.on('request', (request) => {
    if (page.url().includes(TARGET_HOST)) {
      logToBrowserFile(`[NETWORK REQUEST] ${request.method()} ${request.url()}`);
    }
  });
  
  page.on('response', (response) => {
    if (page.url().includes(TARGET_HOST)) {
      const status = response.status();
      const url = response.url();
      if (status >= 400) {
        logToBrowserFile(`[NETWORK ERROR] ${status} ${url}`);
      }
    }
  });
  
  // Monitor navigation
  page.on('framenavigated', (frame) => {
    if (frame === page.mainFrame() && frame.url().includes(TARGET_HOST)) {
      logToBrowserFile(`[NAVIGATION] ${frame.url()}`);
    }
  });
}

async function connectAndLog(): Promise<void> {
  try {
    console.log('Connecting to Chrome DevTools on port', CDP_PORT);
    const browser: Browser = await chromium.connectOverCDP(`http://localhost:${CDP_PORT}`);
    
    // Clear browser log file
    writeFileSync(BROWSER_LOG_FILE, '');
    logToBrowserFile('🚀 Browser logger started');
    
    // Monitor existing pages
    const contexts: BrowserContext[] = browser.contexts();
    for (const context of contexts) {
      const pages: Page[] = context.pages();
      for (const page of pages) {
        await setupPageMonitoring(page);
      }
    }
    
    // Listen to new targets (tabs)
    browser.on('targetcreated', async (target: Target) => {
      if (target.type() === 'page') {
        try {
          const page: Page = await target.page();
          await setupPageMonitoring(page);
        } catch (err) {
          const error = err as Error;
          logToBrowserFile(`[LOGGER ERROR] Failed to attach to page: ${error.message}`);
        }
      }
    });
    
    console.log(`Browser logger active. Logs written to: ${BROWSER_LOG_FILE}`);
    console.log(`Monitoring pages on: ${TARGET_HOST}`);
    console.log('Press Ctrl+C to stop');
    
    // Keep the process alive
    process.on('SIGINT', () => {
      logToBrowserFile('🛑 Browser logger stopped');
      console.log('\nBrowser logger stopped');
      process.exit(0);
    });
    
  } catch (error) {
    const err = error as Error;
    console.error('Failed to connect to Chrome DevTools:', err.message);
    console.log('\nTo fix this:');
    console.log('1. Close all Chrome instances');
    console.log('2. Start Chrome with: google-chrome --remote-debugging-port=9222');
    console.log('3. Navigate to localhost:3000 in that Chrome instance');
    console.log('4. Run this script again');
    process.exit(1);
  }
}

connectAndLog();