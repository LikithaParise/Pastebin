import type { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'Pastebin Lite',
  description: 'Share text snippets with optional expiration and view limits',
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body style={{ margin: 0, fontFamily: 'system-ui, sans-serif' }}>
        {children}
      </body>
    </html>
  );
}
