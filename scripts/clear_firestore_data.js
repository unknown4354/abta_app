const admin = require("firebase-admin");
const readline = require("readline");

// Initialize Firebase Admin
const serviceAccount = require("../android/app/google-services.json");

admin.initializeApp({
  credential: admin.credential.cert({
    projectId: serviceAccount.project_id,
    clientEmail:
      serviceAccount.client[0].oauth_client[0].client_id +
      "@" +
      serviceAccount.project_id +
      ".iam.gserviceaccount.com",
    privateKey: process.env.FIREBASE_PRIVATE_KEY || "your-private-key-here"
  }),
  projectId: serviceAccount.project_id
});

const db = admin.firestore();

const rl = readline.createInterface({
  input: process.stdin,
  output: process.stdout
});

console.log("🗑️ ABTA Test Data Cleanup Tool (Node.js)");
console.log("========================================");
console.log("");
console.log(
  "⚠️  WARNING: This will delete ALL data from Firestore collections!"
);
console.log("📋 This includes:");
console.log("   • users");
console.log("   • drivers");
console.log("   • brokers");
console.log("   • transporters");
console.log("   • fleet_owners");
console.log("   • fleetOwners");
console.log("   • reviews");
console.log("   • userSessions");
console.log("   • analytics");
console.log("   • search_indices");
console.log("");

rl.question("🤔 Are you sure you want to continue? (y/N): ", async answer => {
  if (answer.toLowerCase() === "y" || answer.toLowerCase() === "yes") {
    console.log("\n🚀 Starting cleanup...");

    try {
      await clearAllCollections();
      console.log("\n✅ All test data cleared successfully!");
      console.log("📊 Database collections are now empty");
    } catch (error) {
      console.error("\n❌ Error during cleanup:", error);
    }
  } else {
    console.log("\n❌ Operation cancelled by user");
  }

  rl.close();
  process.exit(0);
});

async function clearAllCollections() {
  const collections = [
    "users",
    "drivers",
    "brokers",
    "transporters",
    "fleet_owners",
    "fleetOwners", // Legacy collection name
    "reviews",
    "userSessions",
    "analytics",
    "search_indices",
    "sample_queries"
  ];

  for (const collectionName of collections) {
    await clearCollection(collectionName);
  }
}

async function clearCollection(collectionName) {
  try {
    console.log(`🗑️ Clearing collection: ${collectionName}...`);

    const snapshot = await db.collection(collectionName).get();

    if (snapshot.empty) {
      console.log(`   📝 Collection ${collectionName} is already empty`);
      return;
    }

    const batch = db.batch();
    let deleteCount = 0;

    snapshot.docs.forEach(doc => {
      batch.delete(doc.ref);
      deleteCount++;
    });

    // Commit the batch
    await batch.commit();

    console.log(`   ✅ Cleared ${deleteCount} documents from ${collectionName}`);
  } catch (error) {
    console.log(
      `   ⚠️ Error clearing collection ${collectionName}:`,
      error.message
    );
  }
}
