# Firebase Firestore Security Rules - Complete Guide

## Issue: Permission Denied When Adding Hotels
The app is getting `PERMISSION_DENIED` errors when trying to write to the hotels collection.

## Root Causes
1. Security rules are too restrictive (default "deny all")
2. User is not logged in with the admin email
3. Security rules haven't been published yet
4. Email verification might be required

## Solution

### Step 1: Update Firestore Security Rules
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project
3. Navigate to **Firestore Database** → **Rules** tab
4. Clear the current rules and replace with:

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

### Step 2: Publish the Rules
1. Click the **Publish** button
2. Wait for the message "Rules updated successfully"
3. Wait 5-10 seconds for propagation
4. You should see a **green checkmark** ✅ next to the rules

### Step 3: Verify Admin User Setup
**Critical:** Make sure you are logged in with the **exact email**: `dinmohammadalamin123@gmail.com`

Steps to verify:
1. In Firebase Console, go to **Authentication** → **Users**
2. Check if `dinmohammadalamin123@gmail.com` exists
3. Click the user and verify:
   - Email is verified (green checkmark)
   - Email matches exactly `dinmohammadalamin123@gmail.com`
4. In the app:
   - Log out completely
   - Log in again with this email
   - Wait for verification

### Step 4: Rebuild the App
After updating security rules:
```bash
# Stop the app (Ctrl+C)
flutter clean
flutter pub get
flutter run
```

## Testing the Changes

### To Test Hotel Addition:
1. **Log in** with email: `dinmohammadalamin123@gmail.com`
2. Open **Drawer** → **Hotels**
3. Click the **"+" button** (appears only for admin)
4. Fill in hotel details
5. Click **"Add Hotel"**

### Expected Success:
- ✅ Snackbar shows "Hotel added successfully"
- ✅ Hotel appears in the hotels list
- ✅ Hotel shows in Firestore console under "hotels" collection

### If Still Getting Permission Denied:
Debug checklist:
- [ ] Rules are **published** (green checkmark in Firestore)
- [ ] Rules contain `allow create, update, delete: if isAdmin();` for hotels
- [ ] You're logged in with `dinmohammadalamin123@gmail.com`
- [ ] User email is **verified** in Firebase Authentication
- [ ] **10+ seconds** have passed since publishing rules
- [ ] You've **rebuilt the app** (`flutter clean` → `flutter run`)
- [ ] Check network - might be offline
- [ ] Firebase quota not exceeded

## Troubleshooting

### Problem: "Still getting permission denied after updating rules"
**Solution:**
1. Go to Firestore Rules editor
2. Verify the `isAdmin()` function contains:
   ```javascript
   function isAdmin() {
     return isAuthenticated() && request.auth.token.email == 'dinmohammadalamin123@gmail.com';
   }
   ```
3. Verify hotels rule contains:
   ```javascript
   allow create, update, delete: if isAdmin();
   ```
4. Click **Publish** again
5. Wait 10 seconds
6. Rebuild app with `flutter clean` → `flutter run`

### Problem: "Admin button doesn't show (no + button in Hotels view)"
**Solution:**
The app checks the current user's email. Verify:
1. Current logged-in user's email in Firebase Console
2. If your admin email is different, you need to:
   - Update Firebase security rules with the correct email
   - Update the Dart code to check for the correct email
   - Email check is in `details_view.dart` line ~120 and `hotels_view.dart`

### Problem: "Rules look correct but still denied"
**Solution:**
- Firestore rules can take **5-10 seconds** to propagate
- Hard refresh browser (Ctrl+Shift+R) in Firebase Console
- Wait another 10 seconds
- Rebuild app: `flutter clean` then `flutter run`
- Check if Firebase quotas are exceeded (unlikely but possible)

### Problem: "Email verification required"
**Solution:**
In Firebase Console:
1. Go to **Authentication** → **Users**
2. Click on `dinmohammadalamin123@gmail.com`
3. Check if email has ✅ next to it
4. If not verified, click the user, then **More options** → **Send verification email** (if available)
5. Or delete and recreate the user

## Important Notes
- ⚠️ The admin email MUST match in THREE places:
  1. Firestore security rules: `request.auth.token.email == 'dinmohammadalamin123@gmail.com'`
  2. Firebase authenticated user's email
  3. (Optional) Dart code email checks if customized
- ✅ All users can read hotels
- 🔒 Only the admin can create/update/delete hotels
- ✅ Rules apply to both destinations and hotels collections

## Quick Reference Commands
```bash
# If stuck, try:
flutter clean              # Clear build cache
flutter pub get            # Get dependencies
flutter run                # Rebuild and run

# Check logs:
flutter logs               # View app logs

# Or kill and restart:
pkill -f flutter           # Kill all flutter processes
flutter run                # Start fresh
```
