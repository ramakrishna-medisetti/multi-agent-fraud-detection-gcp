from pathlib import Path
import json
import re
import joblib
from scipy import sparse
from sklearn.feature_extraction.text import TfidfVectorizer


REPO_ROOT = Path(__file__).resolve().parents[1]
KNOWLEDGE_BASE_DIR = REPO_ROOT / "knowledge_base"
INDEX_DIR = Path(__file__).resolve().parent / "vector_store" / "local_index"

CHUNKS_FILE = INDEX_DIR / "chunks.json"
VECTORIZER_FILE = INDEX_DIR / "tfidf_vectorizer.joblib"
MATRIX_FILE = INDEX_DIR / "tfidf_matrix.npz"


def extract_title(text: str, fallback: str) -> str:
    for line in text.splitlines():
        if line.startswith("# "):
            return line.replace("# ", "").strip()
    return fallback


def extract_document_id(text: str, fallback: str) -> str:
    match = re.search(r"## Document ID\s*\n([^\n]+)", text)
    if match:
        return match.group(1).strip()
    return fallback


def chunk_text(text: str, max_chars: int = 1200, overlap_chars: int = 150):
    sections = re.split(r"\n(?=## )", text)
    chunks = []

    for section in sections:
        section = section.strip()
        if not section:
            continue

        if len(section) <= max_chars:
            chunks.append(section)
        else:
            start = 0
            while start < len(section):
                end = start + max_chars
                chunks.append(section[start:end].strip())
                start = end - overlap_chars

    return chunks


def build_chunks():
    markdown_files = sorted(KNOWLEDGE_BASE_DIR.rglob("*.md"))

    if not markdown_files:
        raise RuntimeError(f"No markdown files found under {KNOWLEDGE_BASE_DIR}")

    all_chunks = []

    for file_path in markdown_files:
        text = file_path.read_text(encoding="utf-8")
        relative_path = str(file_path.relative_to(REPO_ROOT))
        title = extract_title(text, file_path.stem)
        document_id = extract_document_id(text, file_path.stem)

        doc_chunks = chunk_text(text)

        for idx, chunk in enumerate(doc_chunks):
            all_chunks.append(
                {
                    "chunk_id": f"{document_id}_chunk_{idx + 1}",
                    "document_id": document_id,
                    "title": title,
                    "source_path": relative_path,
                    "chunk_index": idx + 1,
                    "text": chunk,
                }
            )

    return all_chunks


def main():
    INDEX_DIR.mkdir(parents=True, exist_ok=True)

    chunks = build_chunks()

    texts = [
        f"{chunk['title']}\n{chunk['document_id']}\n{chunk['text']}"
        for chunk in chunks
    ]

    vectorizer = TfidfVectorizer(
        stop_words="english",
        ngram_range=(1, 2),
        max_features=5000
    )

    matrix = vectorizer.fit_transform(texts)

    CHUNKS_FILE.write_text(json.dumps(chunks, indent=2), encoding="utf-8")
    joblib.dump(vectorizer, VECTORIZER_FILE)
    sparse.save_npz(MATRIX_FILE, matrix)

    print("Knowledge ingestion completed.")
    print(f"Documents directory : {KNOWLEDGE_BASE_DIR}")
    print(f"Chunks created      : {len(chunks)}")
    print(f"Index directory     : {INDEX_DIR}")
    print(f"Chunks file         : {CHUNKS_FILE}")
    print(f"Vectorizer file     : {VECTORIZER_FILE}")
    print(f"Matrix file         : {MATRIX_FILE}")


if __name__ == "__main__":
    main()