import CreatePasteForm from './components/CreatePasteForm';

export default function HomePage() {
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
        <header style={{
          marginBottom: '3rem',
          textAlign: 'center',
        }}>
          <h1 style={{
            fontSize: '2.5rem',
            fontWeight: 'bold',
            marginBottom: '0.5rem',
          }}>
            📋 Pastebin Lite
          </h1>
          <p style={{
            color: '#94a3b8',
            fontSize: '1rem',
          }}>
            Share text snippets with optional expiration and view limits
          </p>
        </header>
        
        <CreatePasteForm />
        
        <footer style={{
          marginTop: '3rem',
          textAlign: 'center',
          color: '#64748b',
          fontSize: '0.875rem',
        }}>
          <p>Candidate ID: Naukri0126</p>
        </footer>
      </div>
    </div>
  );
}
