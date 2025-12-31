export default function NotFound() {
  return (
    <div style={{
      minHeight: '100vh',
      backgroundColor: '#0f172a',
      color: '#e2e8f0',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      padding: '2rem',
    }}>
      <div style={{
        textAlign: 'center',
      }}>
        <h1 style={{
          fontSize: '3rem',
          fontWeight: 'bold',
          marginBottom: '1rem',
        }}>
          404
        </h1>
        <p style={{
          fontSize: '1.25rem',
          color: '#94a3b8',
          marginBottom: '2rem',
        }}>
          Paste not found or has expired
        </p>
        <a 
          href="/"
          style={{
            display: 'inline-block',
            backgroundColor: '#3b82f6',
            color: 'white',
            padding: '0.75rem 1.5rem',
            borderRadius: '0.5rem',
            textDecoration: 'none',
            fontSize: '1rem',
          }}
        >
          Create a new paste
        </a>
      </div>
    </div>
  );
}
