#!/bin/bash

# Firebase Project ID
PROJECT_ID="shopistr-519cd"
API_KEY="AIzaSyA5Y1rRqiWFl-3QvbntmQLqfBGOXvZldD0"

# Admin credentials
EMAIL="admin@shopistr.com"
PASSWORD="Admin@123"

echo "================================================"
echo "Creating Admin User for Shopistr Admin Panel"
echo "================================================"
echo ""

# Step 1: Create user via Firebase Auth REST API
echo "Step 1: Creating user in Firebase Authentication..."

RESPONSE=$(curl -s -X POST \
  "https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=${API_KEY}" \
  -H "Content-Type: application/json" \
  -d "{
    \"email\": \"${EMAIL}\",
    \"password\": \"${PASSWORD}\",
    \"returnSecureToken\": true
  }")

# Check if user already exists
if echo "$RESPONSE" | grep -q "EMAIL_EXISTS"; then
  echo "User already exists. Signing in..."
  RESPONSE=$(curl -s -X POST \
    "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=${API_KEY}" \
    -H "Content-Type: application/json" \
    -d "{
      \"email\": \"${EMAIL}\",
      \"password\": \"${PASSWORD}\",
      \"returnSecureToken\": true
    }")
fi

# Extract UID and ID token
LOCAL_ID=$(echo "$RESPONSE" | grep -o '"localId":"[^"]*"' | cut -d'"' -f4)
ID_TOKEN=$(echo "$RESPONSE" | grep -o '"idToken":"[^"]*"' | cut -d'"' -f4)

if [ -z "$LOCAL_ID" ]; then
  echo "Error: Could not create/get user"
  echo "Response: $RESPONSE"
  exit 1
fi

echo "User UID: $LOCAL_ID"

# Step 2: Create Firestore document
echo ""
echo "Step 2: Creating Firestore document with admin role..."

FIRESTORE_URL="https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents/users/${LOCAL_ID}"

# Create user document
FIRESTORE_RESPONSE=$(curl -s -X PATCH \
  "${FIRESTORE_URL}?key=${API_KEY}" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ${ID_TOKEN}" \
  -d '{
    "fields": {
      "email": {"stringValue": "'"${EMAIL}"'"},
      "displayName": {"stringValue": "Admin"},
      "role": {
        "mapValue": {
          "fields": {
            "admin": {"booleanValue": true},
            "superAdmin": {"booleanValue": true}
          }
        }
      }
    }
  }')

if echo "$FIRESTORE_RESPONSE" | grep -q "error"; then
  echo "Warning: Firestore document creation had issues"
  echo "You may need to create it manually or check Firestore rules"
else
  echo "Firestore document created successfully!"
fi

echo ""
echo "================================================"
echo "✅ Admin User Setup Complete!"
echo "================================================"
echo ""
echo "Login Credentials:"
echo "  Email:    ${EMAIL}"
echo "  Password: ${PASSWORD}"
echo ""
echo "Use these credentials to login at:"
echo "  http://localhost:8080"
echo "================================================"
