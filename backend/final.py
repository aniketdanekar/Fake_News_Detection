import json
import os
from pathlib import Path
import pickle
import re
import string
from typing import Literal
import xml.etree.ElementTree as ET

from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware  # Import CORS middleware
from google import genai
import httpx
import pandas as pd
from pydantic import BaseModel, Field
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics.pairwise import cosine_similarity
from sklearn.model_selection import train_test_split

BASE_DIR = Path(__file__).resolve().parent
DATASETS_DIR = BASE_DIR.parent / "assets" / "datasets"
MODEL_PATH = BASE_DIR / "model.pkl"
VECTORIZER_PATH = BASE_DIR / "vectorizer.pkl"

load_dotenv(BASE_DIR / ".env")
load_dotenv(BASE_DIR.parent / ".env")

STOPWORDS = {
    "a", "an", "and", "are", "as", "at", "be", "been", "by", "for", "from",
    "has", "have", "he", "in", "is", "it", "its", "of", "on", "or", "said",
    "says", "she", "that", "the", "their", "they", "this", "to", "was", "were",
    "will", "with", "who", "what", "when", "where", "why", "how",
}

# Preprocessing function
def wordopt(text):
    text = str(text).lower()
    text = re.sub(r'\[.*?\]', '', text)
    text = re.sub(r'\W', ' ', text)
    text = re.sub(r'https?://\S+|www\.\S+', '', text)
    text = re.sub(r'<.*?>+', '', text)
    text = re.sub(r'[%s]' % re.escape(string.punctuation), '', text)
    text = re.sub(r'\w*\d\w*', '', text)
    return text

def train_and_save_model():
    # Load the data
    data_fake = pd.read_csv(DATASETS_DIR / "Fake.csv")
    data_true = pd.read_csv(DATASETS_DIR / "True.csv")

    # Add class labels
    data_fake["class"] = 0
    data_true['class'] = 1

    # Merge datasets
    data_merge = pd.concat([data_fake, data_true], axis=0)
    data = data_merge.drop(['title', 'subject', 'date'], axis=1)

    # Shuffle the data
    data = data.sample(frac=1, random_state=42).reset_index(drop=True)

    # Apply preprocessing
    data['text'] = data['text'].apply(wordopt)

    # Define dependent and independent variables
    x = data['text']
    y = data['class']

    # Split the data
    x_train, x_test, y_train, y_test = train_test_split(x, y, test_size=0.25, random_state=42)

    # Vectorize the text data
    vectorization = TfidfVectorizer()
    xv_train = vectorization.fit_transform(x_train)

    # Train Logistic Regression model
    LR = LogisticRegression()
    LR.fit(xv_train, y_train)

    # Save the model and vectorizer
    with open(MODEL_PATH, "wb") as model_file:
        pickle.dump(LR, model_file)
    with open(VECTORIZER_PATH, "wb") as vec_file:
        pickle.dump(vectorization, vec_file)

    return LR, vectorization

def load_or_train_model():
    if MODEL_PATH.exists() and VECTORIZER_PATH.exists():
        try:
            with open(MODEL_PATH, "rb") as model_file:
                loaded_model = pickle.load(model_file)
            with open(VECTORIZER_PATH, "rb") as vec_file:
                loaded_vectorizer = pickle.load(vec_file)
            return loaded_model, loaded_vectorizer
        except Exception:
            pass
    return train_and_save_model()

# FastAPI app
app = FastAPI()

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Allow all origins (for testing only)
    allow_credentials=True,
    allow_methods=["*"],  # Allow all HTTP methods
    allow_headers=["*"],  # Allow all headers
)

# Load trained model & vectorizer
model, vectorizer = load_or_train_model()

# Define input & verification models
class NewsItem(BaseModel):
    text: str


class FactCheckVerdict(BaseModel):
    verdict: Literal["Not Fake News", "Fake News", "Unverified"] = Field(
        description="Final real-world fact-check verdict."
    )
    confidence: float = Field(
        ge=0.0,
        le=1.0,
        description="Confidence score between 0.0 and 1.0.",
    )
    explanation: str = Field(
        description="Concise 2-3 sentence explanation citing real-world evidence."
    )


def _get_api_keys() -> tuple[str, str]:
    """Return (gemini_key, newsapi_key), loading backend/.env if newly added."""
    load_dotenv(BASE_DIR / ".env", override=True)
    return (
        os.getenv("GEMINI_API_KEY", "").strip(),
        os.getenv("NEWSAPI_KEY", "").strip(),
    )


def extract_search_query(text: str, max_terms: int = 8) -> str:
    """Extract a concise keyword query from an article or headline."""
    first_chunk = re.split(r"[\n.!?]", text.strip(), maxsplit=1)[0]
    tokens = re.findall(r"[A-Za-z0-9]{3,}", first_chunk)
    keywords = [t for t in tokens if t.lower() not in STOPWORDS]
    if not keywords:
        keywords = re.findall(r"[A-Za-z0-9]{2,}", text)[:max_terms]
    return " ".join(keywords[:max_terms])


def fetch_newsapi_articles(news_text: str, api_key: str) -> list[dict]:
    """Query NewsAPI /v2/everything with progressive query fallback."""
    if not api_key:
        return []

    queries = [
        extract_search_query(news_text, max_terms=8),
        extract_search_query(news_text, max_terms=4),
    ]
    seen_queries: set[str] = set()

    with httpx.Client(timeout=8.0) as client:
        for query in queries:
            if not query or query in seen_queries:
                continue
            seen_queries.add(query)
            try:
                resp = client.get(
                    "https://newsapi.org/v2/everything",
                    params={
                        "q": query,
                        "language": "en",
                        "sortBy": "relevancy",
                        "pageSize": 5,
                        "apiKey": api_key,
                    },
                )
                if resp.status_code != 200:
                    continue
                articles = resp.json().get("articles", [])
                if articles:
                    return [
                        {
                            "title": art.get("title") or "Untitled",
                            "source": (art.get("source") or {}).get("name") or "NewsAPI",
                            "url": art.get("url") or "",
                            "published_at": art.get("publishedAt") or "",
                            "description": art.get("description") or "",
                        }
                        for art in articles
                        if art.get("url")
                    ]
            except Exception:
                continue
    return []


def fetch_google_news_rss(news_text: str, limit: int = 5) -> list[dict]:
    """Fetch recent real-world news headlines from Google News RSS (no key needed)."""
    queries = [
        extract_search_query(news_text, max_terms=8),
        extract_search_query(news_text, max_terms=4),
    ]
    seen_queries: set[str] = set()

    with httpx.Client(timeout=8.0, follow_redirects=True) as client:
        for query in queries:
            if not query or query in seen_queries:
                continue
            seen_queries.add(query)
            try:
                resp = client.get(
                    "https://news.google.com/rss/search",
                    params={
                        "q": query,
                        "hl": "en-US",
                        "gl": "US",
                        "ceid": "US:en",
                    },
                )
                if resp.status_code != 200:
                    continue
                root = ET.fromstring(resp.text)
                items = root.findall("./channel/item")[:limit]
                if not items:
                    continue
                articles: list[dict] = []
                for item in items:
                    raw_title = (item.findtext("title") or "Untitled").strip()
                    url = (item.findtext("link") or "").strip()
                    pub_date = (item.findtext("pubDate") or "").strip()
                    source_el = item.find("source")
                    source_name = (
                        source_el.text.strip()
                        if source_el is not None and source_el.text
                        else "Google News"
                    )
                    if url:
                        articles.append(
                            {
                                "title": raw_title,
                                "source": source_name,
                                "url": url,
                                "published_at": pub_date,
                                "description": "",
                            }
                        )
                if articles:
                    return articles
            except Exception:
                continue
    return []


def extract_interaction_citations(interaction) -> list[dict]:
    """Extract citation URLs from an Interactions API response if present."""
    sources: list[dict] = []
    for step in getattr(interaction, "steps", None) or []:
        if getattr(step, "type", None) != "model_output":
            continue
        for block in getattr(step, "content", None) or []:
            for ann in getattr(block, "annotations", None) or []:
                url = getattr(ann, "url", None)
                if url:
                    sources.append(
                        {
                            "title": getattr(ann, "title", None) or "Web Source",
                            "source": "Google Search",
                            "url": url,
                            "published_at": "",
                        }
                    )
    return sources


def parse_verdict_json(raw_text: str) -> dict | None:
    """Parse JSON verdict from raw Gemini output as a fallback."""
    if not raw_text:
        return None
    match = re.search(r"\{.*\}", raw_text, re.DOTALL)
    if not match:
        return None
    try:
        data = json.loads(match.group(0))
    except json.JSONDecodeError:
        return None

    verdict = data.get("verdict")
    if verdict not in {"Not Fake News", "Fake News", "Unverified"}:
        return None
    try:
        confidence = max(0.0, min(1.0, float(data.get("confidence", 0.7))))
    except (TypeError, ValueError):
        confidence = 0.7
    explanation = str(data.get("explanation") or "").strip()
    return {
        "verdict": verdict,
        "confidence": confidence,
        "explanation": explanation,
    }


def verify_with_gemini(
    news_text: str,
    live_articles: list[dict],
    api_key: str,
) -> dict | None:
    """Fact-check news text using Gemini Interactions API and live news context."""
    if not api_key:
        return None

    live_context = ""
    if live_articles:
        lines = [
            f"- [{a['source']}] {a['title']} ({a.get('published_at', '')}) {a.get('description', '')}".strip()
            for a in live_articles
        ]
        live_context = "\n\nLive news coverage retrieved:\n" + "\n".join(lines)

    prompt = (
        "You are a real-time news fact-checker. Verify whether the following news "
        "claim or article is factually accurate according to real-world facts and "
        "the live news coverage retrieved below.\n"
        "Classify strictly as one of:\n"
        '- "Not Fake News": corroborated by credible reporting or established facts.\n'
        '- "Fake News": fabricated, debunked, or contradicted by credible reporting.\n'
        '- "Unverified": insufficient or conflicting real-world evidence.\n\n'
        "Respond strictly as JSON with keys: verdict, confidence (0.0-1.0), explanation (2-3 sentences).\n\n"
        f"News text to verify:\n{news_text[:4000]}"
        f"{live_context}"
    )

    client = genai.Client(api_key=api_key)
    enable_search = os.getenv("GEMINI_ENABLE_SEARCH", "").strip().lower() in {
        "1",
        "true",
        "yes",
    }
    models_to_try = [
        "gemini-3.5-flash-lite",
        "gemini-3.1-flash-lite",
        "gemini-4-hydrogen",
    ]
    schema = FactCheckVerdict.model_json_schema()

    for model_name in models_to_try:
        try:
            kwargs = {
                "model": model_name,
                "input": prompt,
                "response_format": schema,
                "store": False,
            }
            if enable_search:
                kwargs["tools"] = [{"type": "google_search"}]

            interaction = client.interactions.create(**kwargs)
            parsed = parse_verdict_json(getattr(interaction, "output_text", "") or "")
            if parsed:
                parsed["sources"] = extract_interaction_citations(interaction)
                return parsed
        except Exception:
            continue
    return None


def compute_newsapi_similarity(news_text: str, articles: list[dict]) -> float:
    """Return max TF-IDF cosine similarity between input text and NewsAPI snippets."""
    if not articles:
        return 0.0
    corpus = [wordopt(news_text)] + [
        wordopt(f"{a['title']} {a.get('description', '')}") for a in articles
    ]
    matrix = TfidfVectorizer().fit_transform(corpus)
    sims = cosine_similarity(matrix[0:1], matrix[1:]).flatten()
    return float(sims.max()) if len(sims) else 0.0


def deduplicate_sources(sources: list[dict], limit: int = 6) -> list[dict]:
    """Deduplicate source dicts by URL while preserving order."""
    seen: set[str] = set()
    unique: list[dict] = []
    for src in sources:
        url = (src.get("url") or "").strip()
        if not url or url in seen:
            continue
        seen.add(url)
        unique.append(
            {
                "title": src.get("title") or "Source",
                "source": src.get("source") or "Web",
                "url": url,
                "published_at": src.get("published_at") or "",
            }
        )
        if len(unique) >= limit:
            break
    return unique


@app.get("/")
def home():
    gemini_key, newsapi_key = _get_api_keys()
    return {
        "message": "Fake News Detection API is Running",
        "gemini_configured": bool(gemini_key),
        "newsapi_configured": bool(newsapi_key),
    }


@app.post("/predict/")
def predict(news: NewsItem):
    news_text = news.text.strip()
    if not news_text:
        raise HTTPException(status_code=400, detail="News text cannot be empty")

    try:
        # Baseline local ML classification
        processed_text = wordopt(news_text)
        transformed_text = vectorizer.transform([processed_text])
        ml_pred = model.predict(transformed_text)[0]
        ml_probs = model.predict_proba(transformed_text)[0]
        ml_label = "Fake News" if ml_pred == 0 else "Not Fake News"
        ml_confidence = float(ml_probs[int(ml_pred)])

        gemini_key, newsapi_key = _get_api_keys()
        newsapi_articles = fetch_newsapi_articles(news_text, newsapi_key)
        rss_articles = fetch_google_news_rss(news_text)
        live_articles_raw = (newsapi_articles + rss_articles)[:6]
        live_articles = deduplicate_sources(live_articles_raw, limit=6)
        gemini_result = verify_with_gemini(news_text, live_articles_raw, gemini_key)

        if gemini_result:
            if newsapi_articles:
                method = "gemini + newsapi"
            elif rss_articles:
                method = "gemini + live_news"
            else:
                method = "gemini"
            combined_sources = deduplicate_sources(
                gemini_result.get("sources", []) + live_articles
            )
            return {
                "prediction": gemini_result["verdict"],
                "confidence": round(gemini_result["confidence"], 3),
                "explanation": gemini_result["explanation"],
                "method": method,
                "sources": combined_sources,
            }

        if live_articles:
            max_sim = compute_newsapi_similarity(news_text, live_articles)
            if max_sim >= 0.20:
                return {
                    "prediction": "Not Fake News",
                    "confidence": round(min(0.95, 0.55 + max_sim), 3),
                    "explanation": (
                        f"Matched {len(live_articles)} live news article(s) "
                        "covering similar details."
                    ),
                    "method": "newsapi" if newsapi_articles else "live_news",
                    "sources": live_articles,
                }
            return {
                "prediction": "Unverified",
                "confidence": round(max(0.4, 1.0 - max_sim), 3),
                "explanation": (
                    "Found recent live news articles for these keywords, but none "
                    "closely matched the exact claim."
                ),
                "method": "newsapi" if newsapi_articles else "live_news",
                "sources": live_articles,
            }

        note = (
            "Add GEMINI_API_KEY and NEWSAPI_KEY in backend/.env for live "
            "real-world news verification."
            if not (gemini_key or newsapi_key)
            else "Live API lookup returned no results; fell back to the local dataset model."
        )
        return {
            "prediction": ml_label,
            "confidence": round(ml_confidence, 3),
            "explanation": f"Evaluated using the offline dataset model only. {note}",
            "method": "local_ml",
            "sources": [],
        }
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# Run FastAPI
if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="localhost", port=8080)