# Firebase Firestore Security Rules for Hotels

## Issue
The app is getting `PERMISSION_DENIED` errors when trying to read the hotels collection from Firestore.

## Solution

Add the following security rules to your Firestore database in Firebase Console:

### Steps:
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project
3. Navigate to **Firestore Database** → **Rules** tab
4. Replace the existing rules with the following:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // User authentication helper
    function isAuthenticated() {
      return request.auth != null;
    }
    
    // Admin email check
    function isAdmin() {
      return isAuthenticated() && request.auth.token.email == 'dinmohammadalamin123@gmail.com';
    }
    
    // Destinations collection rules
    match /destinations/{document=**} {
      // Anyone can read destinations
      allow read: if true;
      
      // Only admin can create, update, delete
      allow create, update, delete: if isAdmin();
    }
    
    // Hotels collection rules
    match /hotels/{document=**} {
      // Anyone can read hotels
      allow read: if true;
      
      // Only admin can create, update, delete
      allow create, update, delete: if isAdmin();
    }
    
    // Reviews collection rules
    match /reviews/{document=**} {
      // Anyone can read reviews
      allow read: if true;
      
      // Users can create reviews
      allow create: if isAuthenticated();
      
      // Users can update/delete their own reviews
      allow update, delete: if isAuthenticated() && 
        resource.data.userId == request.auth.uid;
    }
    
    // User profiles collection rules
    match /users/{userId} {
      // Users can read their own profile
      allow read: if request.auth.uid == userId;
      
      // Users can write their own profile
      allow write: if request.auth.uid == userId;
    }
    
    // Favorites collection rules
    match /users/{userId}/favorites/{document=**} {
      // Users can read their own favorites
      allow read: if request.auth.uid == userId;
      
      // Users can write their own favorites
      allow write: if request.auth.uid == userId;
    }
  }
}
```

### What these rules do:
- ✅ **Hotels**: Anyone can read, only admin (dinmohammadalamin123@gmail.com) can create/update/delete
- ✅ **Destinations**: Anyone can read, only admin can create/update/delete
- ✅ **Reviews**: Anyone can read, authenticated users can create, users can update/delete their own
- ✅ **User Profiles**: Users can only access their own profile
- ✅ **Favorites**: Users can only access their own favorites

### After updating rules:
1. Click **Publish** to save the new rules
2. Wait a few seconds for rules to propagate
3. Rebuild/restart your app
4. The hotel list should now load successfully

## Notes
- Make sure the admin email (`dinmohammadalamin123@gmail.com`) is properly set up as a Firebase user
- The app will show "No Hotels Available" if the hotels collection is empty
- All users can read hotels, but only the admin can manage them
