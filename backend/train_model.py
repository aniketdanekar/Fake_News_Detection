from pathlib import Path
import pandas as pd
import re
import string
import pickle
from sklearn.model_selection import train_test_split
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression

BASE_DIR = Path(__file__).resolve().parent
DATASETS_DIR = BASE_DIR.parent / "assets" / "datasets"

# Load dataset
data_fake = pd.read_csv(DATASETS_DIR / "Fake.csv")
data_true = pd.read_csv(DATASETS_DIR / "True.csv")

# Assign class labels
data_fake["class"] = 0
data_true["class"] = 1

# Merge datasets and drop unnecessary columns
data = pd.concat([data_fake, data_true], axis=0).drop(["title", "subject", "date"], axis=1)
data = data.sample(frac=1).reset_index(drop=True)

# Preprocess function
def wordopt(text):
    text = text.lower()
    text = re.sub(r'\[.*?\]', '', text)
    text = re.sub(r'\W', ' ', text)
    text = re.sub(r'https?://\S+|www\.\S+', '', text)
    text = re.sub(r'<.*?>+', '', text)
    text = re.sub(r'[%s]' % re.escape(string.punctuation), '', text)
    text = re.sub(r'\w*\d\w*', '', text)
    return text

# Apply preprocessing
data["text"] = data["text"].apply(wordopt)

# Split dataset
x_train, x_test, y_train, y_test = train_test_split(data["text"], data["class"], test_size=0.1, random_state=42)

# Convert text to vectors
vectorizer = TfidfVectorizer()
xv_train = vectorizer.fit_transform(x_train)

# Train model
model = LogisticRegression()
model.fit(xv_train, y_train)

# Save model & vectorizer
with open(BASE_DIR / "model.pkl", "wb") as model_file:
    pickle.dump(model, model_file)
with open(BASE_DIR / "vectorizer.pkl", "wb") as vec_file:
    pickle.dump(vectorizer, vec_file)

print("Model trained and saved!")
