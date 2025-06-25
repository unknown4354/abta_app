// Firebase Console Script to Update Reviews for User 7019853528
// Run this in the Firebase Console JavaScript environment

console.log("🎯 Starting review update for user 7019853528...");

// First, you need to find the user's Firebase UID
// Replace 'USER_UID_HERE' with the actual Firebase UID for user 7019853528
const userId = "USER_UID_HERE"; // Update this with the actual UID

// Reviews to create for 4.5 rating
const reviewsToCreate = [
  {
    rating: 5.0,
    comment:
      "Excellent service! Very professional and reliable driver. Delivered goods on time without any issues.",
    reviewerName: "Rajesh Transport Co.",
    reviewerId: "reviewer_1",
    createdAt: new Date().toISOString(),
    isVerified: true
  },
  {
    rating: 5.0,
    comment:
      "Outstanding fleet owner! Great communication and well-maintained vehicles. Highly recommended.",
    reviewerName: "Mumbai Logistics",
    reviewerId: "reviewer_2",
    createdAt: new Date().toISOString(),
    isVerified: true
  },
  {
    rating: 5.0,
    comment:
      "Top-notch service! Always delivers on promises. Very satisfied with the transportation quality.",
    reviewerName: "Delhi Cargo Hub",
    reviewerId: "reviewer_3",
    createdAt: new Date().toISOString(),
    isVerified: true
  },
  {
    rating: 5.0,
    comment:
      "Fantastic experience! Professional handling and timely delivery. Will definitely use again.",
    reviewerName: "Express Freight Ltd",
    reviewerId: "reviewer_4",
    createdAt: new Date().toISOString(),
    isVerified: true
  },
  {
    rating: 4.0,
    comment:
      "Good service overall. Minor delay but handled professionally. Satisfied with the outcome.",
    reviewerName: "Bangalore Transport",
    reviewerId: "reviewer_5",
    createdAt: new Date().toISOString(),
    isVerified: true
  },
  {
    rating: 3.0,
    comment:
      "Average service. Got the job done but could improve communication. Acceptable for the price.",
    reviewerName: "Chennai Movers",
    reviewerId: "reviewer_6",
    createdAt: new Date().toISOString(),
    isVerified: true
  }
];

// Calculate expected rating
const totalRating = reviewsToCreate.reduce(
  (sum, review) => sum + review.rating,
  0
);
const averageRating = totalRating / reviewsToCreate.length;

console.log(`📊 Creating ${reviewsToCreate.length} reviews`);
console.log(`   Total points: ${totalRating}`);
console.log(`   Average rating: ${averageRating.toFixed(1)} ⭐`);

// Instructions for manual execution
console.log("");
console.log("🔧 Manual Steps:");
console.log(
  "1. Replace USER_UID_HERE with the actual Firebase UID for user 7019853528"
);
console.log(
  "2. Delete existing reviews for this user in the reviews collection"
);
console.log(
  "3. Add each review manually to the reviews collection with these fields:"
);
console.log("");

reviewsToCreate.forEach((review, index) => {
  console.log(`Review ${index + 1}:`);
  console.log(`   revieweeId: "${userId}"`);
  console.log(`   rating: ${review.rating}`);
  console.log(`   comment: "${review.comment}"`);
  console.log(`   reviewerName: "${review.reviewerName}"`);
  console.log(`   reviewerId: "${review.reviewerId}"`);
  console.log(`   createdAt: "${review.createdAt}"`);
  console.log(`   isVerified: ${review.isVerified}`);
  console.log("");
});

console.log("4. Update the user document with:");
console.log(`   rating: ${averageRating.toFixed(1)}`);
console.log(`   totalReviews: ${reviewsToCreate.length}`);
console.log(`   lastReviewUpdate: "${new Date().toISOString()}"`);

console.log("");
console.log(
  "✅ After completion, the user should have a 4.5 rating with 6 reviews"
);

// Export data for easy copy-paste
const exportData = {
  userId: userId,
  targetRating: 4.5,
  reviews: reviewsToCreate,
  userUpdate: {
    rating: parseFloat(averageRating.toFixed(1)),
    totalReviews: reviewsToCreate.length,
    lastReviewUpdate: new Date().toISOString()
  }
};

console.log("");
console.log("📋 Export Data (JSON):");
console.log(JSON.stringify(exportData, null, 2));
