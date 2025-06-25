@echo off
echo.
echo ==========================================
echo  Testing Multi-Role User Search Fix
echo ==========================================
echo.

echo [1/3] Building and installing debug app...
flutter build apk --debug
flutter install --debug

echo.
echo [2/3] Starting search debug logging...
start "Search Debug" cmd /k "adb logcat | findstr /i \"searchfilterservice usertype vedant 7019853528 fleetowner\""

echo.
echo [3/3] Testing Instructions:
echo ==========================================
echo.
echo Test the following search scenarios:
echo.
echo 1. Open app and go to "Search Driver"
echo    Expected: Vedant (7019853528) should appear
echo.
echo 2. Go back and then "Search Fleet Owner" 
echo    Expected: Vedant (7019853528) should NOW appear (FIXED!)
echo.
echo 3. Check debug logs for:
echo    ✅ "Found X users with role \"fleetOwner\""
echo    ✅ "Found X users with role \"UserType.fleetOwner\""
echo    ✅ "SearchFilterService: Filtering for Fleet Owner"
echo.
echo The fix searches for BOTH formats:
echo - "fleetOwner" (enum.name)
echo - "UserType.fleetOwner" (enum.toString)
echo.
echo Debug window is open - watch the logs!
echo.
pause 