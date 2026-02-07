# Firebase Storage Setup Guide

## Issue: Profile Image Upload Failing

If you see errors like:
- "Object does not exist at location" (Code 404)
- "No object exists at the desired reference"
- Profile images not showing

## Solution: Enable Firebase Storage

### Step 1: Go to Firebase Console
1. Open [Firebase Console](https://console.firebase.google.com)
2. Select your project: **travel-app**
3. Go to **Storage** in the left sidebar

### Step 2: Create Storage Bucket
1. Click **Get Started** (if you haven't created one yet)
2. Follow the setup wizard:
   - **Location**: Choose your region (e.g., us-central1)
   - **Security Rules**: Select **Start in test mode**
   - Click **Create**

### Step 3: Update Security Rules (Important!)
Once storage is created, update the rules:

1. Click on the **Rules** tab
2. Replace the content with:

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /{allPaths=**} {
      // Allow read/write for authenticated users
      allow read, write: if request.auth != null;
    }
  }
}
```

3. Click **Publish**

### Step 4: Verify Configuration
1. In Firebase Console > Project Settings
2. Scroll down to find your **Storage bucket name** (looks like: `travel-app-xxxxx.appspot.com`)
3. This bucket is automatically used by the Firebase SDK

## How Profile Image Upload Works

1. User selects image from camera/gallery
2. App uploads to: `users/{uid}/profile/{filename}.jpg`
3. Firebase Storage returns download URL
4. URL is saved to Firestore in user document
5. Profile drawer loads and displays the image

## Testing

1. Go to **Edit Profile**
2. Tap **Camera** or **Gallery** to select photo
3. Tap **Update Profile**
4. Check for success message
5. Return to profile drawer - image should display

## Troubleshooting

| Error | Solution |
|-------|----------|
| "Object does not exist" | Create Firebase Storage bucket (see Step 2) |
| "Permission denied" | Update security rules (see Step 3) |
| "No object exists" | Bucket not properly initialized, restart app |

## Firebase Storage Structure
```
users/
  ├── {uid}/
      └── profile/
          ├── profile_1234567890.jpg
          ├── profile_1234567891.jpg
          └── ...
```

## Notes
- Test mode rules (Step 3) allow anyone to read/write for 30 days
- For production, implement proper security rules
- Images are stored with timestamp to avoid overwrites
- Old profile images are kept (you can delete manually in console)
