#!/bin/bash
set -e

PROJECT_ID="cloudexploration-477701"
REGION="us-central1"
SERVICE_NAME="matches-microservice"
INSTANCE_CONNECTION_NAME="$PROJECT_ID:$REGION:matches-db"

# Note: Secrets should be stored in Secret Manager, not hardcoded
# TODO: Replace DB_PASS with Secret Manager reference
DB_USER="gb2975"
DB_PASS="Ciociaobio26@"  # SECURITY WARNING: Move to Secret Manager
DB_NAME="matches"

echo "🚀 Deploying Nice-2-Meet-U-Match Infrastructure..."
echo ""

# ------------------------------------------------------------------------------
# 1. Build and Deploy Cloud Run Service
# ------------------------------------------------------------------------------
echo "1️⃣ Building container image..."
gcloud builds submit \
  --tag "gcr.io/$PROJECT_ID/$SERVICE_NAME:latest" \
  --project "$PROJECT_ID"

echo ""
echo "2️⃣ Deploying to Cloud Run..."

gcloud run deploy "$SERVICE_NAME" \
  --image "gcr.io/$PROJECT_ID/$SERVICE_NAME:latest" \
  --platform managed \
  --region "$REGION" \
  --allow-unauthenticated \
  --set-env-vars "INSTANCE_CONNECTION_NAME=$INSTANCE_CONNECTION_NAME,DB_USER=$DB_USER,DB_PASS=$DB_PASS,DB_NAME=$DB_NAME" \
  --add-cloudsql-instances "$INSTANCE_CONNECTION_NAME" \
  --timeout=300 \
  --max-instances=10 \
  --memory=512Mi \
  --cpu=1 \
  --project "$PROJECT_ID"

# ------------------------------------------------------------------------------
# 3. Get Service Information
# ------------------------------------------------------------------------------
SERVICE_URL=$(gcloud run services describe "$SERVICE_NAME" \
  --region "$REGION" \
  --project "$PROJECT_ID" \
  --format="value(status.url)")

echo ""
echo "=========================================="
echo "✅ Deployment Complete!"
echo "=========================================="
echo "🌐 Service URL: $SERVICE_URL"
echo "📚 API Docs: $SERVICE_URL/docs"
echo ""
echo "📋 Infrastructure Summary:"
echo "   • Cloud Run Service: $SERVICE_NAME"
echo "   • Region: $REGION"
echo ""
echo "🔍 Useful Commands:"
echo "   View logs: gcloud run services logs tail $SERVICE_NAME --region=$REGION"
echo ""