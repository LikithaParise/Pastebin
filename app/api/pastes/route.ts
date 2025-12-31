import { NextRequest, NextResponse } from 'next/server';
import { 
  generatePasteId, 
  storePaste, 
  getCurrentTime 
} from '@/lib/storage';

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    
    // Validate content
    if (!body.content || typeof body.content !== 'string' || body.content.trim() === '') {
      return NextResponse.json(
        { error: 'Content is required and must be a non-empty string' },
        { 
          status: 400,
          headers: { 'Content-Type': 'application/json' },
        }
      );
    }
    
    // Validate ttl_seconds
    if (body.ttl_seconds !== undefined) {
      if (!Number.isInteger(body.ttl_seconds) || body.ttl_seconds < 1) {
        return NextResponse.json(
          { error: 'ttl_seconds must be an integer >= 1' },
          { 
            status: 400,
            headers: { 'Content-Type': 'application/json' },
          }
        );
      }
    }
    
    // Validate max_views
    if (body.max_views !== undefined) {
      if (!Number.isInteger(body.max_views) || body.max_views < 1) {
        return NextResponse.json(
          { error: 'max_views must be an integer >= 1' },
          { 
            status: 400,
            headers: { 'Content-Type': 'application/json' },
          }
        );
      }
    }
    
    // Generate paste ID
    const id = generatePasteId();
    const currentTime = getCurrentTime(request.headers);
    
    // Create paste object
    const paste = {
      id,
      content: body.content,
      createdAt: currentTime,
      ttlSeconds: body.ttl_seconds,
      maxViews: body.max_views,
      viewCount: 0,
    };
    
    // Store paste
    await storePaste(paste);
    
    // Get base URL
    const baseUrl = process.env.VERCEL_URL 
      ? `https://${process.env.VERCEL_URL}`
      : request.headers.get('origin') || 'http://localhost:3000';
    
    return NextResponse.json(
      {
        id,
        url: `${baseUrl}/p/${id}`,
      },
      { 
        status: 201,
        headers: { 'Content-Type': 'application/json' },
      }
    );
    
  } catch (error) {
    return NextResponse.json(
      { error: 'Invalid request body' },
      { 
        status: 400,
        headers: { 'Content-Type': 'application/json' },
      }
    );
  }
}
