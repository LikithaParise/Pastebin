import { notFound } from 'next/navigation';
import { getPaste, getCurrentTime, isPasteAvailable } from '@/lib/storage';
import { headers } from 'next/headers';

export const dynamic = 'force-dynamic';

interface PageProps {
  params: {
    id: string;
  };
}

export default async function PastePage({ params }: PageProps) {
  const { id } = params;
  
  // Get paste from storage
  const paste = await getPaste(id);
  
  if (!paste) {
    notFound();
  }
  
  // Check if paste is available
  const headersList = headers();
  const currentTime = getCurrentTime(headersList);
  
  if (!isPasteAvailable(paste, currentTime)) {
    notFound();
  }
  
  // Calculate metadata
  const remainingViews = paste.maxViews 
    ? Math.max(0, paste.maxViews - paste.viewCount)
    : null;
  
  const expiresAt = paste.ttlSeconds
    ? new Date(paste.createdAt + (paste.ttlSeconds * 1000))
    : null;
  
  return (
    <div style={{
      minHeight: '100vh',
      backgroundColor: '#0f172a',
      color: '#e2e8f0',
      padding: '2rem',
    }}>
      <div style={{
        maxWidth: '800px',
        margin: '0 auto',
      }}>
        <div style={{
          marginBottom: '2rem',
        }}>
          <h1 style={{
            fontSize: '1.875rem',
            fontWeight: 'bold',
            marginBottom: '0.5rem',
          }}>
            Paste
          </h1>
          
          {(remainingViews !== null || expiresAt) && (
            <div style={{
              fontSize: '0.875rem',
              color: '#94a3b8',
              display: 'flex',
              gap: '1rem',
              flexWrap: 'wrap',
            }}>
              {remainingViews !== null && (
                <span>📊 Views remaining: {remainingViews}</span>
              )}
              {expiresAt && (
                <span>⏰ Expires: {expiresAt.toLocaleString()}</span>
              )}
            </div>
          )}
        </div>
        
        <div style={{
          backgroundColor: '#1e293b',
          border: '1px solid #334155',
          borderRadius: '0.5rem',
          padding: '1.5rem',
        }}>
          <pre style={{
            margin: 0,
            whiteSpace: 'pre-wrap',
            wordBreak: 'break-word',
            fontFamily: 'monospace',
            fontSize: '0.875rem',
            lineHeight: '1.5',
          }}>
            {paste.content}
          </pre>
        </div>
        
        <div style={{
          marginTop: '2rem',
          textAlign: 'center',
        }}>
          <a 
            href="/"
            style={{
              color: '#60a5fa',
              textDecoration: 'none',
              fontSize: '0.875rem',
            }}
          >
            ← Create a new paste
          </a>
        </div>
      </div>
    </div>
  );
}
