# Person 4 — Firebase Rules Additions

**Merge these blocks into the team's existing rules. Do not replace the existing rules file and do not add a broad `allow read, write: if true` rule.** Coordinate the final combined rules with Person 1.

## Firestore rules fragments

Place the following blocks inside the existing `match /databases/{database}/documents { ... }` block:

```javascript
match /users/{uid}/favorites/{favoriteId} {
  allow read, delete: if request.auth != null && request.auth.uid == uid;
  allow create, update: if request.auth != null
    && request.auth.uid == uid
    && request.resource.data.keys().hasOnly([
      'destinationId', 'title', 'description', 'imageUrl', 'pageUrl', 'savedAt'
    ])
    && request.resource.data.title is string
    && request.resource.data.title.size() > 0
    && request.resource.data.title.size() <= 160
    && request.resource.data.description is string
    && request.resource.data.imageUrl is string
    && request.resource.data.pageUrl is string
    && request.resource.data.savedAt == request.time;
}

match /users/{uid}/tripPhotos/{photoId} {
  allow read, delete: if request.auth != null && request.auth.uid == uid;
  allow create: if request.auth != null
    && request.auth.uid == uid
    && request.resource.data.keys().hasOnly([
      'downloadUrl', 'storagePath', 'fileName', 'caption', 'createdAt'
    ])
    && request.resource.data.downloadUrl is string
    && request.resource.data.storagePath is string
    && request.resource.data.fileName is string
    && request.resource.data.caption is string
    && request.resource.data.createdAt == request.time;
}

match /users/{uid}/devices/{tokenId} {
  allow read, delete: if request.auth != null && request.auth.uid == uid;
  allow create, update: if request.auth != null
    && request.auth.uid == uid
    && request.resource.data.keys().hasOnly(['token', 'updatedAt'])
    && request.resource.data.token is string
    && request.resource.data.token.size() > 0
    && request.resource.data.updatedAt == request.time;
}
```

### Update Person 3's existing `travelMessages` rule

The Person 3 text-message rule currently allows only `senderId`, `senderName`, `text`, and `sentAt`. Replace that **specific match block only** with the following so text and image messages are both validated:

```javascript
match /travelMessages/{messageId} {
  allow read: if request.auth != null;
  allow create: if request.auth != null
    && request.resource.data.keys().hasOnly([
      'senderId', 'senderName', 'text', 'sentAt', 'imageUrl', 'storagePath'
    ])
    && request.resource.data.keys().hasAll([
      'senderId', 'senderName', 'text', 'sentAt'
    ])
    && request.resource.data.senderId == request.auth.uid
    && request.resource.data.senderName is string
    && request.resource.data.senderName.size() <= 100
    && request.resource.data.text is string
    && request.resource.data.text.size() <= 500
    && request.resource.data.sentAt == request.time
    && (
      (request.resource.data.text.size() > 0
        && !request.resource.data.keys().hasAny(['imageUrl', 'storagePath']))
      ||
      (request.resource.data.text.size() == 0
        && request.resource.data.keys().hasAll(['imageUrl', 'storagePath'])
        && request.resource.data.imageUrl is string
        && request.resource.data.storagePath is string)
    );
}
```

## Firebase Storage rules

Merge the following paths into the team's existing Storage rules:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{uid}/tripPhotos/{fileName} {
      allow read, delete: if request.auth != null && request.auth.uid == uid;
      allow write: if request.auth != null
        && request.auth.uid == uid
        && request.resource != null
        && request.resource.size <= 10 * 1024 * 1024
        && request.resource.contentType.matches('image/.*');
    }

    match /travelChat/{uid}/{fileName} {
      allow read: if request.auth != null;
      allow delete: if request.auth != null && request.auth.uid == uid;
      allow create: if request.auth != null
        && request.auth.uid == uid
        && request.resource.size <= 10 * 1024 * 1024
        && request.resource.contentType.matches('image/.*');
    }
  }
}
```

If the project already has a Storage rules file, add only the two `match` paths inside its existing bucket match. Keep any other team paths and rules intact.
