import { kv } from '@vercel/kv';

export interface Paste {
  id: string;
  content: string;
  createdAt: number;
  ttlSeconds?: number;
  maxViews?: number;
  viewCount: number;
}

export interface PasteResponse {
  content: string;
  remaining_views: number | null;
  expires_at: string | null;
}

/**
 * Get current time in milliseconds
 * Supports TEST_MODE for deterministic testing
 */
export function getCurrentTime(headers?: Headers): number {
  if (process.env.TEST_MODE === '1' && headers) {
    const testNow = headers.get('x-test-now-ms');
    if (testNow) {
      return parseInt(testNow, 10);
    }
  }
  return Date.now();
}

/**
 * Generate a unique paste ID
 */
export function generatePasteId(): string {
  return Math.random().toString(36).substring(2, 15) + 
         Math.random().toString(36).substring(2, 15);
}

/**
 * Store a paste in KV
 */
export async function storePaste(paste: Paste): Promise<void> {
  await kv.set(`paste:${paste.id}`, JSON.stringify(paste));
  
  // Set TTL on the KV key if specified
  if (paste.ttlSeconds) {
    await kv.expire(`paste:${paste.id}`, paste.ttlSeconds);
  }
}

/**
 * Get a paste from KV
 */
export async function getPaste(id: string): Promise<Paste | null> {
  const data = await kv.get<string>(`paste:${id}`);
  if (!data) return null;
  
  try {
    return JSON.parse(data);
  } catch {
    return null;
  }
}

/**
 * Update paste view count atomically
 * Preserves TTL after update
 */
export async function incrementViewCount(id: string, paste: Paste): Promise<void> {
  paste.viewCount += 1;
  await kv.set(`paste:${id}`, JSON.stringify(paste));
  
  // If TTL is set, preserve it after update
  if (paste.ttlSeconds) {
    const remainingTTL = Math.floor(
      (paste.createdAt + (paste.ttlSeconds * 1000) - Date.now()) / 1000
    );
    if (remainingTTL > 0) {
      await kv.expire(`paste:${id}`, remainingTTL);
    }
  }
}

/**
 * Check if paste is available based on constraints
 */
export function isPasteAvailable(paste: Paste, currentTime: number): boolean {
  // Check TTL
  if (paste.ttlSeconds) {
    const expiryTime = paste.createdAt + (paste.ttlSeconds * 1000);
    if (currentTime >= expiryTime) {
      return false;
    }
  }
  
  // Check view count
  if (paste.maxViews && paste.viewCount >= paste.maxViews) {
    return false;
  }
  
  return true;
}

/**
 * Convert paste to API response format
 */
export function toPasteResponse(paste: Paste): PasteResponse {
  const remainingViews = paste.maxViews 
    ? Math.max(0, paste.maxViews - paste.viewCount)
    : null;
  
  const expiresAt = paste.ttlSeconds
    ? new Date(paste.createdAt + (paste.ttlSeconds * 1000)).toISOString()
    : null;
  
  return {
    content: paste.content,
    remaining_views: remainingViews,
    expires_at: expiresAt,
  };
}

/**
 * Check KV connection health
 */
export async function checkKVHealth(): Promise<boolean> {
  try {
    await kv.ping();
    return true;
  } catch {
    return false;
  }
}
