# Pastebin Lite

A lightweight, serverless pastebin application that allows users to create and share text snippets with optional time-based expiration and view limits.

**Candidate ID:** Naukri0126

---

## 🚀 Features

- Create text pastes with shareable URLs
- Optional time-to-live (TTL) expiration
- Optional view count limits
- Clean, modern UI
- RESTful API
- Safe content rendering (XSS protection)
- Serverless architecture

---

## 🛠️ Tech Stack

- **Framework:** Next.js 14 (App Router)
- **Language:** TypeScript
- **Persistence:** Vercel KV (Redis)
- **Deployment:** Vercel
- **Styling:** Native CSS (no external libraries)

---

## 📦 Persistence Layer

This application uses **Vercel KV (Redis)** for data persistence.

### Why Vercel KV?

1. **Serverless Compatible** - Persists data across serverless function invocations
2. **Native TTL Support** - Redis naturally supports time-based expiration
3. **Simple API** - Easy to use with minimal configuration
4. **Vercel Integration** - Seamlessly integrates with Vercel deployments
5. **Auto-Scaling** - Handles traffic spikes automatically

### Data Model

```typescript
interface Paste {
  id: string;           // Unique identifier
  content: string;      // Paste text content
  createdAt: number;    // Creation timestamp (ms)
  ttlSeconds?: number;  // Optional time-to-live in seconds
  maxViews?: number;    // Optional maximum view count
  viewCount: number;    // Current view count
}
```

---

## 🏃‍♂️ Running Locally

### Prerequisites

- Node.js 18.0.0 or higher
- npm or yarn package manager
- Vercel account (for KV database)

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd pastebin-lite
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Set up Vercel KV**
   
   Create a `.env.local` file in the project root:
   ```env
   KV_URL=your_kv_url_here
   KV_REST_API_URL=your_kv_rest_api_url_here
   KV_REST_API_TOKEN=your_kv_rest_api_token_here
   KV_REST_API_READ_ONLY_TOKEN=your_kv_rest_api_read_only_token_here
   ```
   
   Get these credentials from:
   - Create a KV database at https://vercel.com/dashboard
   - Navigate to Storage → Create Database → KV
   - Copy the environment variables

4. **Run the development server**
   ```bash
   npm run dev
   ```

5. **Open your browser**
   
   Navigate to http://localhost:3000

### Build Commands

```bash
# Development
npm run dev

# Build for production
npm run build

# Start production server
npm start
```

---

## 🌐 Deployment to Vercel

### Quick Deployment

1. **Push code to GitHub**

2. **Create KV Database (IMPORTANT - Do this FIRST!)**
   - Go to https://vercel.com/dashboard
   - Navigate to Storage → Create Database
   - Select "KV" (Redis)
   - Name it: `pastebin-kv`

3. **Import to Vercel**
   - Click "Add New..." → "Project"
   - Import your GitHub repository
   - Vercel auto-detects Next.js

4. **Connect KV Database**
   - In KV database page, click "Connect to Project"
   - Select your project
   - Environment variables are automatically configured

5. **Deploy**
   - Click "Deploy"
   - Wait 2-3 minutes
   - Your app will be live at: `https://your-app.vercel.app`

---

## 📚 API Documentation

### Health Check

**GET /api/healthz**

Returns the health status of the application.

**Response:**
```json
{
  "ok": true
}
```

---

### Create Paste

**POST /api/pastes**

Create a new paste with optional constraints.

**Request Body:**
```json
{
  "content": "Your text content here",
  "ttl_seconds": 3600,
  "max_views": 10
}
```

**Parameters:**
- `content` (required): Non-empty string
- `ttl_seconds` (optional): Integer ≥ 1 (time-to-live in seconds)
- `max_views` (optional): Integer ≥ 1 (maximum view count)

**Response (201 Created):**
```json
{
  "id": "abc123xyz",
  "url": "https://your-app.vercel.app/p/abc123xyz"
}
```

**Error (400 Bad Request):**
```json
{
  "error": "Content is required and must be a non-empty string"
}
```

---

### Get Paste (API)

**GET /api/pastes/:id**

Fetch a paste by ID. Each fetch increments the view count.

**Response (200 OK):**
```json
{
  "content": "Your text content here",
  "remaining_views": 4,
  "expires_at": "2025-12-31T23:59:59.000Z"
}
```

**Fields:**
- `content`: The paste text
- `remaining_views`: Views remaining (null if unlimited)
- `expires_at`: ISO 8601 timestamp (null if no TTL)

**Error (404 Not Found):**
```json
{
  "error": "Paste not found"
}
```

---

### View Paste (HTML)

**GET /p/:id**

Returns an HTML page displaying the paste content.

- Returns 200 with HTML if paste is available
- Returns 404 if paste is missing, expired, or view limit exceeded
- Content is safely rendered (prevents XSS)

---

## 🧪 Testing

### TEST_MODE Support

The application supports deterministic testing via the `TEST_MODE` environment variable.

When `TEST_MODE=1`, the `x-test-now-ms` request header is used as the current time for expiry logic.

**Example:**
```bash
curl https://your-app.vercel.app/api/pastes/abc123 \
  -H "x-test-now-ms: 1704067200000"
```

If the header is absent, real system time is used.

---

## 🏗️ Design Decisions

### Architecture Choices

1. **Next.js App Router**
   - Modern React Server Components
   - File-based routing for API endpoints
   - TypeScript support out of the box
   - Easy Vercel deployment

2. **Serverless Functions**
   - Each API route is a separate function
   - Scales automatically
   - No server management

3. **Vercel KV (Redis)**
   - Native TTL support
   - Fast key-value operations
   - Survives serverless cold starts
   - Auto-scaling

4. **No External UI Libraries**
   - Minimal dependencies
   - Faster load times
   - Focus on functionality

### Implementation Details

**View Counting Strategy:**
1. Fetch paste from storage
2. Check availability (TTL and view count)
3. Increment view count atomically
4. Update storage with preserved TTL
5. Return paste data

**TTL Preservation:**
After incrementing view count, the remaining TTL is recalculated and reapplied to prevent premature expiration.

**Combined Constraints:**
When both `ttl_seconds` and `max_views` are set, the paste expires when the FIRST constraint is triggered.

**Error Handling:**
All errors return JSON responses with appropriate HTTP status codes (400, 404, 500).

---

## 🔒 Security

### XSS Prevention
- Content is escaped before rendering
- No `dangerouslySetInnerHTML` usage
- Safe display in `<pre>` tags

### Environment Security
- Sensitive credentials stored in environment variables
- `.env` files are gitignored
- No secrets committed to repository

### Input Validation
- Content must be non-empty string
- TTL must be integer ≥ 1
- Max views must be integer ≥ 1
- Invalid inputs return 400 Bad Request

---

## 📋 Requirements Checklist

### Functional Requirements ✓
- [x] Create paste with arbitrary text
- [x] Receive shareable URL
- [x] View paste via URL
- [x] Time-based expiry (TTL)
- [x] View-count limit
- [x] Combined constraints

### API Requirements ✓
- [x] GET /api/healthz returns 200 + JSON
- [x] POST /api/pastes validates input and returns ID/URL
- [x] GET /api/pastes/:id returns paste data
- [x] GET /p/:id returns HTML page
- [x] View counting increments on fetch
- [x] 404 for missing/expired pastes

### Technical Requirements ✓
- [x] TEST_MODE support with x-test-now-ms header
- [x] Persistent storage (Vercel KV)
- [x] Safe content rendering
- [x] Proper error handling
- [x] Valid JSON responses
- [x] No hardcoded URLs or secrets

---

## 🧩 Project Structure

```
pastebin-lite/
├── app/
│   ├── api/
│   │   ├── healthz/
│   │   │   └── route.ts           # Health check endpoint
│   │   └── pastes/
│   │       ├── route.ts           # Create paste (POST)
│   │       └── [id]/
│   │           └── route.ts       # Get paste (GET)
│   ├── p/
│   │   └── [id]/
│   │       ├── page.tsx           # View paste HTML
│   │       └── not-found.tsx      # 404 page
│   ├── components/
│   │   └── CreatePasteForm.tsx   # Paste creation form
│   ├── layout.tsx                 # Root layout
│   └── page.tsx                   # Home page
├── lib/
│   └── storage.ts                 # KV storage utilities
├── .env.example                   # Environment template
├── .gitignore                     # Git ignore rules
├── package.json                   # Dependencies
├── README.md                      # This file
├── tsconfig.json                  # TypeScript config
└── next.config.js                 # Next.js config

