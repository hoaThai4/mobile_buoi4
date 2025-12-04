const admin = require('firebase-admin');
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: serviceAccount.project_id,
});

const firestore = admin.firestore();

async function createIndexes() {
  console.log('Creating Firestore indexes...');
  
  const indexes = [
    {
      collectionId: 'notifications',
      fields: [
        { fieldPath: 'senderId', order: 'ASCENDING' },
        { fieldPath: 'createdAt', order: 'DESCENDING' },
        { fieldPath: '__name__', order: 'DESCENDING' },
      ],
    },
    {
      collectionId: 'notifications',
      fields: [
        { fieldPath: 'targetUserId', order: 'ASCENDING' },
        { fieldPath: 'createdAt', order: 'DESCENDING' },
        { fieldPath: '__name__', order: 'DESCENDING' },
      ],
    },
    {
      collectionId: 'schedules',
      fields: [
        { fieldPath: 'studentId', order: 'ASCENDING' },
        { fieldPath: 'date', order: 'ASCENDING' },
        { fieldPath: '__name__', order: 'ASCENDING' },
      ],
    },
    {
      collectionId: 'grades',
      fields: [
        { fieldPath: 'studentCode', order: 'ASCENDING' },
        { fieldPath: 'subject', order: 'ASCENDING' },
        { fieldPath: '__name__', order: 'ASCENDING' },
      ],
    },
  ];

  try {
    for (const index of indexes) {
      console.log(`Creating index for ${index.collectionId} with fields: ${index.fields.map((f) => f.fieldPath).join(', ')}`);
      // Note: Firestore admin SDK doesn't have direct API to create indexes from Node.js
      // This would need to be done via gcloud CLI or Firebase Console
      // For now, just log what indexes should be created
    }
    console.log('Please create indexes manually via Firebase Console or gcloud CLI');
    console.log('Commands to run (requires gcloud CLI):');
    console.log('gcloud firestore indexes create --collection-id=notifications --database-id=(default) --field-config=senderId=ascending,createdAt=descending,__name__=descending');
  } catch (error) {
    console.error('Error:', error);
    process.exit(1);
  }

  await admin.app().delete();
}

createIndexes();
