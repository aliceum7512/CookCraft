import firebase_admin
from firebase_admin import credentials, firestore, analytics

# Firebase configuration using the Admin SDK
firebase_config = {
    "type": "service_account",
    "project_id": "cookcraft-lnp35-atu2",
    "private_key_id": "your-private-key-id",
    "private_key": "your-private-key",
    "client_email": "your-client-email@cookcraft-lnp35-atu2.iam.gserviceaccount.com",
    "client_id": "your-client-id",
    "auth_uri": "https://accounts.google.com/o/oauth2/auth",
    "token_uri": "https://oauth2.googleapis.com/token",
    "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
    "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/your-client-email@cookcraft-lnp35-atu2.iam.gserviceaccount.com"
}

# Initialize Firebase
cred = credentials.Certificate(firebase_config)
firebase_admin.initialize_app(cred)

# Initialize Firestore
db = firestore.client()

# Optional: Get analytics (if analytics is configured in your Firebase project)
analytics_instance = analytics.get_client()

print("Firebase app initialized successfully.")
