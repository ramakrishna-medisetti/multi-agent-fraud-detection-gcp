from pathlib import Path
import argparse
import json
import joblib
from scipy import sparse
from sklearn.metrics.pairwise import cosine_similarity


INDEX_DIR = Path(__file__).resolve().parent / "vector_store" / "local_index"

CHUNKS_FILE = INDEX_DIR / "chunks.json"
VECTORIZER_FILE = INDEX_DIR / "tfidf_vectorizer.joblib"
MATRIX_FILE = INDEX_DIR / "tfidf_matrix.npz"


def load_index():
    if not CHUNKS_FILE.exists() or not VECTORIZER_FILE.exists() or not MATRIX_FILE.exists():
        raise RuntimeError(
            "Local RAG index not found. Run: python rag/ingest_knowledge_base.py"
        )

    chunks = json.loads(CHUNKS_FILE.read_text(encoding="utf-8"))
    vectorizer = joblib.load(VECTORIZER_FILE)
    matrix = sparse.load_npz(MATRIX_FILE)

    return chunks, vectorizer, matrix


def retrieve(query: str, top_k: int = 3):
    chunks, vectorizer, matrix = load_index()

    query_vector = vectorizer.transform([query])
    scores = cosine_similarity(query_vector, matrix).flatten()

    ranked_indices = scores.argsort()[::-1][:top_k]

    results = []
    for rank, idx in enumerate(ranked_indices, start=1):
        chunk = chunks[int(idx)]
        results.append(
            {
                "rank": rank,
                "score": float(scores[int(idx)]),
                "document_id": chunk["document_id"],
                "title": chunk["title"],
                "source_path": chunk["source_path"],
                "chunk_id": chunk["chunk_id"],
                "text": chunk["text"],
            }
        )

    return results


def main():
    parser = argparse.ArgumentParser(description="Retrieve relevant fraud policy context.")
    parser.add_argument("--query", required=True, help="Search query")
    parser.add_argument("--top-k", type=int, default=3, help="Number of chunks to retrieve")
    args = parser.parse_args()

    results = retrieve(args.query, args.top_k)

    print("\nTop Retrieved Context\n" + "=" * 80)

    for result in results:
        print(f"\nRank: {result['rank']}")
        print(f"Score: {result['score']:.4f}")
        print(f"Document ID: {result['document_id']}")
        print(f"Title: {result['title']}")
        print(f"Source: {result['source_path']}")
        print("-" * 80)
        print(result["text"][:900])
        print("-" * 80)


if __name__ == "__main__":
    main()