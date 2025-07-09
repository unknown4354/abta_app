# Get Android Debug Certificates for Firebase
# This script extracts SHA-1 and SHA-256 fingerprints from the Android debug keystore

Write-Host "🔐 Getting Android Debug Certificates for Firebase..." -ForegroundColor Green
Write-Host "=================================================" -ForegroundColor Green
Write-Host ""

$debugKeystore = "$env:USERPROFILE\.android\debug.keystore"

if (Test-Path $debugKeystore) {
    Write-Host "✅ Debug keystore found at: $debugKeystore" -ForegroundColor Green
    Write-Host ""
    
    try {
        # Get the certificate information
        $result = keytool -list -v -keystore $debugKeystore -alias androiddebugkey -storepass android -keypass android 2>&1
        
        # Extract SHA fingerprints
        $sha1 = ($result | Select-String "SHA1:").ToString().Split(':')[1].Trim()
        $sha256 = ($result | Select-String "SHA256:").ToString().Split(':')[1].Trim()
        
        Write-Host "🔑 DEBUG CERTIFICATES FOR FIREBASE:" -ForegroundColor Yellow
        Write-Host "===================================" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "SHA-1:   $sha1" -ForegroundColor Cyan
        Write-Host "SHA-256: $sha256" -ForegroundColor Cyan
        Write-Host ""
        
        Write-Host "📋 NEXT STEPS:" -ForegroundColor Yellow
        Write-Host "1. Go to Firebase Console: https://console.firebase.google.com/project/abta-4ccf9/settings/general"
        Write-Host "2. Click on your Android app (com.abtaindia.app)"
        Write-Host "3. Click 'Add fingerprint'"
        Write-Host "4. Add both SHA-1 and SHA-256 values above"
        Write-Host ""
        Write-Host "5. Also add App Check debug token:"
        Write-Host "   Token: fa06e964-dc2f-41d9-a62f-6f5f86fbebb5"
        Write-Host "   Location: Firebase Console -> App Check -> Apps -> Your App"
        
        # Save to file for easy copying
        $output = @"
FIREBASE DEBUG CERTIFICATES
==========================

SHA-1:   $sha1
SHA-256: $sha256

App Check Debug Token: fa06e964-dc2f-41d9-a62f-6f5f86fbebb5

Generated: $(Get-Date)

Add these to Firebase Console:
https://console.firebase.google.com/project/abta-4ccf9/settings/general
"@
        
        $output | Out-File -FilePath "firebase_debug_certificates.txt" -Encoding UTF8
        Write-Host ""
        Write-Host "✅ Certificates saved to: firebase_debug_certificates.txt" -ForegroundColor Green
        
    }
    catch {
        Write-Host "❌ Error extracting certificates: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host ""
        Write-Host "Manual command to run:" -ForegroundColor Yellow
        Write-Host "keytool -list -v -keystore `"$debugKeystore`" -alias androiddebugkey -storepass android -keypass android"
    }
}
else {
    Write-Host "❌ Debug keystore not found at: $debugKeystore" -ForegroundColor Red
    Write-Host ""
    Write-Host "🔧 To create a debug keystore, run:" -ForegroundColor Yellow
    Write-Host "flutter run"
    Write-Host ""
    Write-Host "This will automatically create the debug keystore on first run."
}

Write-Host ""
Write-Host "Press any key to continue..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown") 