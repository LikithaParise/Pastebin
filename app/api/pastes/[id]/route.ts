import { NextRequest, NextResponse } from 'next/server';
import { 
  getPaste, 
  getCurrentTime, 
  isPasteAvailable, 
  incrementViewCount,
  toPasteResponse 
} from '@/lib/storage';

export async function GET(
  request: NextRequest,
  { params }: { params: { id: string } }
) {
  try {
    const { id } = params;
    
    // Get paste from storage
    const paste = await getPaste(id);
    
    if (!paste) {
      return NextResponse.json(
        { error: 'Paste not found' },
        { 
          status: 404,
          headers: { 'Content-Type': 'application/json' },
        }
      );
    }
    
    // Check if paste is available
    const currentTime = getCurrentTime(request.headers);
    
    if (!isPasteAvailable(paste, currentTime)) {
      return NextResponse.json(
        { error: 'Paste not available' },
        { 
          status: 404,
          headers: { 'Content-Type': 'application/json' },
        }
      );
    }
    
    // Increment view count before responding
    await incrementViewCount(id, paste);
    
    // Return paste response
    const response = toPasteResponse(paste);
    
    return NextResponse.json(
      response,
      { 
        status: 200,
        headers: { 'Content-Type': 'application/json' },
      }
    );
    
  } catch (error) {
    return NextResponse.json(
      { error: 'Internal server error' },
      { 
        status: 500,
        headers: { 'Content-Type': 'application/json' },
      }
    );
  }
}
