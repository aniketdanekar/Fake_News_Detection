# Fake News Detector

A cross-platform **Flutter** + **Python FastAPI** application that verifies news headlines, social posts, and articles in real time. It combines live news retrieval (**Google News RSS** + **NewsAPI**), **Gemini AI** fact-checking, and an offline **TF-IDF + Logistic Regression** baseline model.

---

## Features

- **Real-World News Verification:** Checks breaking headlines and current claims against live Google News RSS and NewsAPI articles, evaluated by Gemini (`gemini-3.5-flash-lite` / Interactions API).
- **Offline ML Fallback:** Automatically falls back to the local `scikit-learn` TF-IDF + Logistic Regression model (`backend/model.pkl`) if no API keys are configured.
- **Evidence & Sources View:** Displays the verdict (`Real News!`, `Fake News Detected!`, or `Unverified Claim`), confidence percentage, AI summary, and copyable source links.
- **Built-in News Archives:** Browse and search 44,000+ archived articles from `assets/datasets/Fake.csv` and `True.csv`, or send any article straight to the verifier.
- **Session History:** Revisit previous fact-checks from the current session as full result dossiers.

---

## Project Structure

```text
Fake_News_Detection/
├── assets/
│   ├── datasets/
│   │   ├── Fake.csv
│   │   └── True.csv
│   └── images/
├── backend/
│   ├── final.py             # FastAPI server + Gemini/NewsAPI/ML verification
│   ├── train_model.py       # Standalone script to retrain model.pkl & vectorizer.pkl
│   ├── requirements.txt     # Python dependencies
│   ├── .env.example         # Template for API keys
│   ├── model.pkl            # Pre-trained Logistic Regression model
│   └── vectorizer.pkl       # Pre-trained TF-IDF vectorizer
├── lib/
│   ├── main.dart
│   ├── theme/
│   │   └── app_theme.dart
│   ├── widgets/
│   │   └── newsroom_backdrop.dart
│   └── screens/
│       ├── apiservice_screen.dart
│       ├── home_screen.dart
│       ├── result_screen.dart
│       ├── history_screen.dart
│       ├── news_screen.dart
│       └── about_screen.dart
└── pubspec.yaml
```

---

## Prerequisites

- **Python** 3.10 or newer
- **Flutter SDK** (`^3.6.0` Dart SDK)
- **Google Chrome** (for web), or an Android/Linux target

---

## Quick Start

You need **two terminals**: one for the Python backend and one for the Flutter frontend.

### 1. Set up and run the Backend (Terminal 1)

```bash
cd backend
python3 -m venv .venv

# Activate the virtual environment:
# Linux / macOS:
source .venv/bin/activate
# Windows (PowerShell):
# .venv\Scripts\Activate.ps1

pip install -r requirements.txt
```

Create `backend/.env` from the example file to enable live real-world news verification:

```bash
cp .env.example .env
```

Open `backend/.env` and add your API keys:

```env
GEMINI_API_KEY=your_gemini_api_key_here
NEWSAPI_KEY=your_newsapi_key_here   # optional, enriches live coverage alongside Google News RSS
```

> **Note:** Even without API keys, the backend still runs using the offline ML model (`model.pkl` and `vectorizer.pkl`). If those `.pkl` files are missing, `final.py` will automatically train and save them from `assets/datasets/`.

Start the FastAPI server:

```bash
python final.py
```

The API will run at `http://localhost:8080`. You can verify it is up by opening `http://localhost:8080/` in your browser.

---

### 2. Run the Flutter App (Terminal 2)

From the project root (`Fake_News_Detection/`):

```bash
flutter pub get
flutter run -d chrome
```

To run on another platform:

```bash
flutter devices
flutter run -d linux    # Linux desktop
flutter run -d <id>     # Android / iOS device
```

> **Android Emulator / Physical Device Note:**  
> `lib/screens/apiservice_screen.dart` points to `http://localhost:8080`, which works on **Chrome** and **Linux desktop**.  
> - For an **Android emulator**, change `baseUrl` in `lib/screens/apiservice_screen.dart` to `http://10.0.2.2:8080`.  
> - For a **physical phone**, set `baseUrl` to your computer's local Wi-Fi IP and change `host="localhost"` to `host="0.0.0.0"` at the bottom of `backend/final.py`.

---

## Troubleshooting

- **Backend returns offline predictions only:** Make sure `GEMINI_API_KEY` is saved in `backend/.env`. The server reloads `backend/.env` on each request, so no restart is needed after saving.
- **Connection error in Flutter:** Confirm Terminal 1 (`python final.py`) is running on port `8080` before clicking **Check News**.
- **Retraining the offline model manually:**
  ```bash
  cd backend
  python train_model.py
  ```
