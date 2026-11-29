import os
from datetime import datetime, timezone
from typing import Any

import firebase_admin
from firebase_admin import credentials, firestore

# Firestore allows at most 500 writes in a single batch / transaction.
MAX_BATCH_WRITES = 500

# FS client
def get_client() -> firestore.firestore.Client:
    """Initialise firebase_admin once and return a Firestore client.

    Credentials are resolved in this order:
      1. FIREBASE_SERVICE_ACCOUNT  -> path to a service account JSON file
      2. Application Default Credentials (GOOGLE_APPLICATION_CREDENTIALS,
         gcloud auth application-default login, or the runtime's service account)
    """
    if not firebase_admin._apps:
        key_path = os.getenv("FIREBASE_SERVICE_ACCOUNT")
        if key_path:
            cred = credentials.Certificate(key_path)
        else:
            cred = credentials.ApplicationDefault()
        firebase_admin.initialize_app(cred)
    return firestore.client()

# create doc id
def _utc(iso: str) -> datetime:
    """Parse an ISO-8601 string (with 'Z' or an offset) and normalise to UTC."""
    dt = datetime.fromisoformat(iso.replace("Z", "+00:00"))
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(timezone.utc)

def event_doc_id(event: dict[str, Any], run_at: datetime) -> str:
    """
    <created YYYYMMDDTHHMMZ>-<start YYYYMMDDTHHMMZ>-<spot>, all UTC.
    """
    created = run_at.strftime("%Y%m%dT%H%MZ")
    start = _utc(event["start"]).strftime("%Y%m%dT%H%MZ")
    spot = event["spot"].replace("/", "-")  # "/" is illegal in Firestore doc IDs
    return f"{created}-{start}-{spot}"

# atomic write to surf_events
def write_surf_events(events: list[dict[str, Any]]) -> int:
    """Write every surf event to the `surf_events` collection in ONE atomic batch.
    Either all documents are written or none are. Returns the number of docs written.
    """
    if not events:
        return 0

    if len(events) > MAX_BATCH_WRITES:
        raise ValueError(
            f"{len(events)} events exceeds Firestore's {MAX_BATCH_WRITES}-write limit "
            "for a single atomic batch."
        )

    db = get_client()
    col = db.collection("surf_events")
    batch = db.batch()
    run_at = datetime.now(timezone.utc) 

    for event in events:
        doc_ref = col.document(event_doc_id(event=event, run_at=run_at))
        # batch.set(doc_ref, {**event, "run_at": firestore.SERVER_TIMESTAMP})
        batch.set(doc_ref, {**event, "run_at": run_at})

    batch.commit()
    return len(events)