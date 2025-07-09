# Get Debug SHA-256 Fingerprint for Firebase Console
# Run this script to get your debug certificate SHA-256 fingerprint

Write-Host "🔑 Getting Debug Certificate SHA-256 Fingerprint for Firebase Console" -ForegroundColor Green
Write-Host ""

$keystorePath = "$env:USERPROFILE\.android\debug.keystore"

if (Test-Path $keystorePath) {
    Write-Host "✅ Debug keystore found at: $keystorePath" -ForegroundColor Green
    Write-Host ""
    
    try {
        # Get the certificate details
        $certInfo = keytool -list -v -keystore $keystorePath -alias androiddebugkey -storepass android -keypass android
        
        # Extract SHA-256 fingerprint
        $sha256Line = $certInfo | Select-String "SHA256:"
        if ($sha256Line) {
            $sha256 = $sha256Line.ToString().Split(":")[1].Trim()
            Write-Host "🔑 SHA-256 Fingerprint:" -ForegroundColor Yellow
            Write-Host $sha256 -ForegroundColor White
            Write-Host ""
            Write-Host "📋 Copy this SHA-256 and add it to Firebase Console:" -ForegroundColor Cyan
            Write-Host "1. Go to Firebase Console → Project Settings" -ForegroundColor White
            Write-Host "2. Select your Android app" -ForegroundColor White
            Write-Host "3. Add this SHA-256 certificate fingerprint" -ForegroundColor White
            Write-Host "4. For App Check: Go to App Check → Register debug token" -ForegroundColor White
        } else {
            Write-Host "❌ Could not extract SHA-256 fingerprint" -ForegroundColor Red
        }
        
        Write-Host ""
        Write-Host "Full certificate details:" -ForegroundColor Yellow
        Write-Host $certInfo
        
    } catch {
        Write-Host "❌ Error reading keystore: $_" -ForegroundColor Red
        Write-Host ""
        Write-Host "💡 Try running as administrator or check if Java is installed" -ForegroundColor Yellow
    }
} else {
    Write-Host "❌ Debug keystore not found at: $keystorePath" -ForegroundColor Red
    Write-Host ""
    Write-Host "💡 Solutions:" -ForegroundColor Yellow
    Write-Host "1. Run 'flutter run' once to generate debug keystore" -ForegroundColor White
    Write-Host "2. Or create manually with: keytool -genkey ..." -ForegroundColor White
}

Write-Host ""
Write-Host "🔧 Next Steps after adding SHA-256 to Firebase Console:" -ForegroundColor Green
Write-Host "1. Uncomment App Check activation in lib/main.dart" -ForegroundColor White
Write-Host "2. Add debug token to Firebase Console App Check" -ForegroundColor White
Write-Host "3. Test the app again" -ForegroundColor White 