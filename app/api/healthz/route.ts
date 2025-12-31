import { NextResponse } from 'next/server';
import { checkKVHealth } from '@/lib/storage';

export async function GET() {
  try {
    const isHealthy = await checkKVHealth();
    
    return NextResponse.json(
      { ok: isHealthy },
      { 
        status: 200,
        headers: {
          'Content-Type': 'application/json',
        },
      }
    );
  } catch (error) {
    return NextResponse.json(
      { ok: false },
      { 
        status: 200,
        headers: {
          'Content-Type': 'application/json',
        },
      }
    );
  }
}
