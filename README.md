# AI Resume Analyzer & Job Match Assistant

A production-quality, interview-friendly web application that analyzes candidate resumes (PDF/DOCX) against target job descriptions using Google Gemini LLM API, calculates deterministic ATS match scores, generates structured recommendations, and rewrites resume bullet points using STAR methodology.

---

## 1. Project Overview

The **AI Resume Analyzer & Job Match Assistant** bridges the gap between job seekers and Applicant Tracking Systems (ATS). Users upload a resume and paste a target job description. The application parses the document, extracts keyphrases, performs deterministic ATS keyword matching, and passes the grounded text to a Gemini LLM via structured Pydantic schema validation.

---

## 2. Key Features

- **Document Text Extraction**: Supports PDF (`PyMuPDF`) and DOCX (`python-docx`) with file size validation (< 5MB) and text sanitization.
- **LLM Match Analysis**: Generates structured scores (0-100), skills gap analysis, experience alignment, strengths, weaknesses, and recommendations.
- **Deterministic ATS Keyword Engine**: Computes n-gram keyword overlap, frequency mapping, and ATS compatibility metrics.
- **AI Bullet Point Rewriter**: Rewrites weak bullet points using STAR principles and strong action verbs without inventing experience.
- **Analysis History Persistence**: Asynchronous SQLite database storage allowing users to review, re-open, or delete historical runs.
- **Modern Responsive Dashboard**: Clean React + Vite dashboard built with Tailwind CSS and Lucide icons.

---

## 3. System Architecture

```
AI Resume Analyzer/
├── backend/
│   ├── app/
│   │   ├── api/
│   │   │   ├── endpoints/ (health, upload, analyze, history)
│   │   │   └── router.py
│   │   ├── database/ (session management, async SQLAlchemy)
│   │   ├── models/ (analysis DB model)
│   │   ├── schemas/ (Pydantic validation schemas)
│   │   ├── services/ (AI service, ATS engine, parser service)
│   │   ├── utils/ (security & sanitization)
│   │   └── main.py
│   ├── tests/ (pytest unit & integration suite)
│   └── requirements.txt
├── frontend/
│   ├── src/
│   │   ├── components/ (Dashboard, ScoreCard, Uploader, History, etc.)
│   │   ├── services/ (API fetch client)
│   │   ├── App.jsx
│   │   └── main.jsx
│   ├── package.json
│   └── vite.config.js
├── docs/
│   ├── ARCHITECTURE.md
│   └── INTERVIEW_GUIDE.md
├── .env.example
├── Dockerfile.backend
├── Dockerfile.frontend
├── docker-compose.yml
└── README.md
```

---

## 4. Technology Choices

- **Backend**: Python 3.11+, FastAPI, Pydantic v2, SQLAlchemy 2.0, `aiosqlite`, `PyMuPDF`, `python-docx`, `google-genai`.
- **Frontend**: React 18, Vite 5, Tailwind CSS, Lucide React.
- **Testing**: `pytest`, `pytest-asyncio`, `httpx`.
- **Database**: SQLite (`resume_analyzer.db`).

---

## 5. How Resume Parsing Works

1. **PDF Parsing**: PyMuPDF (`fitz`) opens the byte stream in-memory and extracts textual tokens page by page.
2. **DOCX Parsing**: `python-docx` iterates through document paragraphs and table cells.
3. **Sanitization**: Strips null bytes, non-printable control characters, normalizes line breaks, and unescapes HTML entities.

---

## 6. How LLM Analysis Works

1. **Prompt Construction**: Sanitized resume text and job description are formatted with strict system guardrails forbidding hallucination.
2. **Schema Enforcement**: Google Gemini API is called using `google-genai` SDK with `response_mime_type="application/json"` and Pydantic model `AnalysisResult` as `response_schema`.
3. **Pydantic Validation**: Returned JSON is validated, clamping out-of-bound scores and checking list formats.

---

## 7. How ATS Keyword Matching Works

1. **Tokenization**: Filters out English stop words and extracts unigrams and tech keyphrases (e.g., "REST API", "Machine Learning").
2. **Overlap Calculation**: Matches resume terms against JD terms.
3. **ATS Score Formula**:
   $$\text{ATS Score} = (\text{Keyword Overlap Ratio} \times 0.60) + (\text{Section Presence} \times 0.20) + (\text{Length Adequacy} \times 0.20)$$

---

## 8. Database Schema

**Table Name**: `analyses`

| Column | Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `id` | Integer | Primary Key, Auto-increment | Analysis ID |
| `filename` | String(255) | Nullable | Uploaded file name |
| `resume_text_preview` | Text | Non-null | First 200 chars preview |
| `job_description_preview` | Text | Non-null | First 200 chars preview |
| `overall_match_score` | Integer | Non-null (0-100) | Overall score |
| `ats_compatibility_score` | Integer | Non-null (0-100) | ATS score |
| `skills_match_percentage` | Integer | Non-null (0-100) | Skills match score |
| `analysis_data` | JSON | Non-null | Full structured AnalysisResult JSON |
| `created_at` | DateTime | Server default `now()` | Timestamp |

---

## 9. API Endpoints

- `POST /api/resume/upload`: Upload PDF/DOCX resume file and extract preview.
- `POST /api/analyze`: Run LLM & ATS analysis and save to SQLite history.
- `POST /api/improve-bullet`: Rewrite resume bullet point using AI.
- `GET /api/analyses`: Retrieve all stored historical analyses.
- `GET /api/analyses/{id}`: Retrieve single analysis record details by ID.
- `DELETE /api/analyses/{id}`: Delete an analysis record by ID.
- `GET /api/health`: Operational health check.

---

## 10. Setup Instructions

### 🚀 One-Click Launcher (Recommended for Windows)
Simply double-click the `run.bat` file in the project folder (or run `.\run.bat` in terminal). It will automatically:
1. Start the FastAPI backend server on port 8000.
2. Start the React frontend server on port 3000.
3. Automatically open `http://localhost:3000` in your web browser.

---

### Manual Setup (Optional)

#### Prerequisites
- Python 3.11+
- Node.js 18+ & npm

#### Backend Setup
```bash
cd backend
python -m venv venv
# Activate venv:
# Windows: venv\Scripts\activate
# Linux/macOS: source venv/bin/activate

pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

#### Frontend Setup
```bash
cd frontend
npm install
npm run dev
```
Open `http://localhost:3000` in your browser.


---

## 11. Environment Variables

Create `.env` in the root directory:
```env
GEMINI_API_KEY=your_gemini_api_key_here
GEMINI_MODEL=gemini-2.5-flash
DATABASE_URL=sqlite+aiosqlite:///./resume_analyzer.db
```

---

## 12. Testing

Run pytest suite for backend unit and API integration tests:
```bash
python -m pytest backend/tests
```

Build check for React frontend:
```bash
cd frontend
npm run build
```

---

## 13. Known Limitations

- Multi-column complex PDF graphics may occasionally alter line wrapping.
- Offline mode uses deterministic fallback scoring when `GEMINI_API_KEY` is not provided.

---

## 14. Future Improvements

- Add OAuth2 user authentication for multi-tenant resume storage.
- Support batch processing multiple job descriptions against a single resume.
- PDF download export of tailored resume recommendations report.
