# Tripora — Person 4 Deliverables

This folder/project contribution implements Person 4's core work plus the agreed chat-media and push-notification bonus.

## Core features

1. **Favorites**
   - Save/remove destinations from the destination details screen.
   - Open `My Favorites` from the Home app bar.
   - Favorites are stored per authenticated user in `users/{uid}/favorites/{destinationId}`.
   - The Favorites screen listens to Firestore snapshots, so changes appear in real time.
2. **Trip Photo Gallery**
   - Open the gallery from the photo icon in the Favorites app bar.
   - Pick an image from the device, upload it to Firebase Storage, and store its metadata in `users/{uid}/tripPhotos/{photoId}`.
   - Show uploaded photos and delete a photo from both Storage and Firestore.
   - Image size is limited to 10 MB.

## Bonus features

3. **Chat media sharing**
   - The existing Person 3 group chat now has an attachment icon.
   - Images are uploaded to `travelChat/{uid}/...`; the message document stores `imageUrl` and `storagePath` along with the sender and timestamp.
   - The existing text-message format remains supported.
4. **Firebase Cloud Messaging**
   - On opening the authenticated Home screen, the app asks for notification permission and registers the current device token in `users/{uid}/devices/{token}`.
   - Foreground messages are shown as a SnackBar.
   - `functions/index.js` contains the Cloud Function that sends a push notification to other registered users when a new group-chat message is created.

## New dependencies

```yaml
firebase_storage: ^14.2.0
image_picker: ^1.2.4
firebase_messaging: ^17.2.0
```

## Firebase setup required

1. Enable **Cloud Storage** in the Firebase Console and confirm the project's Storage bucket is created.
2. Add the Firestore and Storage rule fragments from `PERSON4_FIREBASE_RULES.md` to the team's existing rules. Do not replace the team's complete rules file; merge the match blocks and reconcile them with Person 1's rules.
3. For push notifications, enable Firebase Cloud Messaging and deploy the Cloud Function in `functions/`:

```bash
cd functions
npm install
cd ..
firebase deploy --only functions:notifyTravelChatMessage
```

Cloud Functions deployment may require the Firebase project's Blaze billing plan. iOS push notifications also require APNs credentials in Firebase. Android 13+ notification permission is requested by the app.
4. Run package resolution and the app:

```bash
flutter pub get
flutter run
```

## Routes / navigation

- `/favorites` opens Favorites.
- `/trip-media` opens the Trip Photo Gallery.
- Home app bar opens Favorites; Favorites app bar opens the gallery.
- Destination details has a live Firestore favorite toggle.
- Person 3's existing Travel Chat now supports photo attachments.

## Manual test checklist

- Sign in with User A; save a destination; verify it appears in Favorites.
- Remove it; verify it disappears without restarting the app.
- Sign in with User B; verify User A's Favorites are not visible.
- Upload an image under 10 MB; verify it appears in the gallery after navigating away and back.
- Try an image larger than 10 MB; verify it is rejected.
- Delete an uploaded photo; verify it disappears from Firestore and Storage.
- Open group chat with two accounts; send a text and a photo; verify both appear on the second device.
- Allow notifications on two devices; send a chat message from one device and verify the other receives a push notification after the Cloud Function is deployed.
- Deny notification permission; verify the rest of the app still works.

## Validation status

The source files were reviewed and integrated into the supplied Flutter project. This environment does not have the Flutter/Dart SDK or Firebase project credentials, so `flutter pub get`, analyzer/build, live Storage uploads, and deployed FCM delivery could not be executed here. Run the commands and checklist above on the team's development machine before submission.
