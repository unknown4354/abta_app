@echo off
echo.
echo 🗑️ ABTA Test Data Cleanup Tool (Firebase CLI)
echo ========================================
echo.
echo ⚠️  WARNING: This will delete ALL data from Firestore collections!
echo 📋 This will clear the following collections:
echo    • users
echo    • drivers
echo    • brokers
echo    • transporters
echo    • fleet_owners
echo    • fleetOwners
echo    • reviews
echo    • userSessions
echo    • analytics
echo    • search_indices
echo    • sample_queries
echo.

set /p confirm="🤔 Are you sure you want to continue? (y/N): "
if /i "%confirm%" neq "y" if /i "%confirm%" neq "yes" (
    echo.
    echo ❌ Operation cancelled by user
    pause
    exit /b 0
)

echo.
echo 🚀 Starting cleanup using Firebase CLI...
echo.

echo 🗑️ Clearing users collection...
firebase firestore:delete --project abta-4ccf9 --recursive users --yes

echo 🗑️ Clearing drivers collection...
firebase firestore:delete --project abta-4ccf9 --recursive drivers --yes

echo 🗑️ Clearing brokers collection...
firebase firestore:delete --project abta-4ccf9 --recursive brokers --yes

echo 🗑️ Clearing transporters collection...
firebase firestore:delete --project abta-4ccf9 --recursive transporters --yes

echo 🗑️ Clearing fleet_owners collection...
firebase firestore:delete --project abta-4ccf9 --recursive fleet_owners --yes

echo 🗑️ Clearing fleetOwners collection (legacy)...
firebase firestore:delete --project abta-4ccf9 --recursive fleetOwners --yes

echo 🗑️ Clearing reviews collection...
firebase firestore:delete --project abta-4ccf9 --recursive reviews --yes

echo 🗑️ Clearing userSessions collection...
firebase firestore:delete --project abta-4ccf9 --recursive userSessions --yes

echo 🗑️ Clearing analytics collection...
firebase firestore:delete --project abta-4ccf9 --recursive analytics --yes

echo 🗑️ Clearing search_indices collection...
firebase firestore:delete --project abta-4ccf9 --recursive search_indices --yes

echo 🗑️ Clearing sample_queries collection...
firebase firestore:delete --project abta-4ccf9 --recursive sample_queries --yes

echo.
echo ✅ All test data cleared successfully!
echo 📊 Database collections are now empty
echo.
pause 