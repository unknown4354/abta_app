# ABTA Production Build Script - Complete Setup
# This script handles the complete production build process

param(
    [switch]$GenerateKeystore,
    [switch]$GetSHA256,
    [switch]$BuildRelease,
    [switch]$BuildAppBundle,
    [switch]$All
)

Write-Host "🚀 ABTA Production Build Script" -ForegroundColor Green
Write-Host "=================================" -ForegroundColor Green

# Check if Flutter is installed
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    Write-Host "❌ Flutter is not installed or not in PATH" -ForegroundColor Red
    exit 1
}

# Set project root
$ProjectRoot = Split-Path $PSScriptRoot -Parent
Set-Location $ProjectRoot

Write-Host "📁 Project root: $ProjectRoot" -ForegroundColor Cyan

# Function to generate production keystore
function Generate-ProductionKeystore {
    Write-Host "🔐 Generating production keystore..." -ForegroundColor Yellow
    
    $keystorePath = "android/app/upload-keystore.jks"
    
    if (Test-Path $keystorePath) {
        Write-Host "⚠️  Keystore already exists at $keystorePath" -ForegroundColor Yellow
        $overwrite = Read-Host "Do you want to overwrite it? (y/N)"
        if ($overwrite -ne "y" -and $overwrite -ne "Y") {
            Write-Host "📋 Skipping keystore generation" -ForegroundColor Cyan
            return
        }
        Remove-Item $keystorePath -Force
    }
    
    Write-Host "📝 Please provide the following information for your keystore:" -ForegroundColor Cyan
    $storePassword = Read-Host "Store Password (minimum 6 characters)" -AsSecureString
    $keyPassword = Read-Host "Key Password (minimum 6 characters)" -AsSecureString
    $firstName = Read-Host "First and Last Name (e.g., ABTA India)"
    $orgUnit = Read-Host "Organizational Unit (e.g., Mobile Development)"
    $org = Read-Host "Organization (e.g., All Bengal Truck Association)"
    $city = Read-Host "City (e.g., Kolkata)"
    $state = Read-Host "State (e.g., West Bengal)"
    $country = Read-Host "Country Code (e.g., IN)"
    
    # Convert secure strings to plain text for keytool
    $storePasswordPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($storePassword))
    $keyPasswordPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($keyPassword))
    
    # Generate keystore
    $keytoolCmd = "keytool -genkey -v -keystore `"$keystorePath`" -keyalg RSA -keysize 2048 -validity 10000 -alias upload -storepass `"$storePasswordPlain`" -keypass `"$keyPasswordPlain`" -dname `"CN=$firstName,OU=$orgUnit,O=$org,L=$city,ST=$state,C=$country`""
    
    try {
        Invoke-Expression $keytoolCmd
        Write-Host "✅ Production keystore generated successfully!" -ForegroundColor Green
        
        # Create key.properties file
        $keyPropertiesContent = @"
storePassword=$storePasswordPlain
keyPassword=$keyPasswordPlain
keyAlias=upload
storeFile=upload-keystore.jks
"@
        
        $keyPropertiesPath = "android/key.properties"
        Set-Content -Path $keyPropertiesPath -Value $keyPropertiesContent
        Write-Host "✅ key.properties file created at $keyPropertiesPath" -ForegroundColor Green
        
        Write-Host "🔒 IMPORTANT: Keep your keystore and passwords secure!" -ForegroundColor Red
        Write-Host "📋 Keystore location: $keystorePath" -ForegroundColor Cyan
        Write-Host "📋 Key properties: $keyPropertiesPath" -ForegroundColor Cyan
        
    }
    catch {
        Write-Host "❌ Failed to generate keystore: $_" -ForegroundColor Red
        return $false
    }
    
    return $true
}

# Function to get SHA-256 fingerprints
function Get-SHA256Fingerprints {
    Write-Host "🔍 Getting SHA-256 fingerprints..." -ForegroundColor Yellow
    
    # Debug keystore
    Write-Host "📱 Debug SHA-256:" -ForegroundColor Cyan
    $debugKeystorePath = "$env:USERPROFILE\.android\debug.keystore"
    if (Test-Path $debugKeystorePath) {
        try {
            $debugOutput = keytool -list -v -keystore "$debugKeystorePath" -alias androiddebugkey -storepass android -keypass android 2>$null
            $debugSHA256 = ($debugOutput | Select-String "SHA256:").ToString().Split(":")[1].Trim()
            Write-Host "   $debugSHA256" -ForegroundColor Green
        }
        catch {
            Write-Host "   ❌ Could not get debug SHA-256" -ForegroundColor Red
        }
    }
    else {
        Write-Host "   ⚠️  Debug keystore not found" -ForegroundColor Yellow
    }
    
    # Production keystore
    Write-Host "🏭 Production SHA-256:" -ForegroundColor Cyan
    $prodKeystorePath = "android/app/upload-keystore.jks"
    if (Test-Path $prodKeystorePath) {
        try {
            $storePassword = Read-Host "Enter keystore password" -AsSecureString
            $storePasswordPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($storePassword))
            
            $prodOutput = keytool -list -v -keystore "$prodKeystorePath" -alias upload -storepass "$storePasswordPlain" 2>$null
            $prodSHA256 = ($prodOutput | Select-String "SHA256:").ToString().Split(":")[1].Trim()
            Write-Host "   $prodSHA256" -ForegroundColor Green
            
            Write-Host "📋 Add these SHA-256 fingerprints to:" -ForegroundColor Cyan
            Write-Host "   • Firebase Console → Project Settings → App Check" -ForegroundColor White
            Write-Host "   • Google Cloud Console → reCAPTCHA Enterprise" -ForegroundColor White
            
        }
        catch {
            Write-Host "   ❌ Could not get production SHA-256" -ForegroundColor Red
        }
    }
    else {
        Write-Host "   ⚠️  Production keystore not found. Generate it first with -GenerateKeystore" -ForegroundColor Yellow
    }
}

# Function to build release APK
function Build-ReleaseAPK {
    Write-Host "📦 Building release APK..." -ForegroundColor Yellow
    
    try {
        # Clean first
        Write-Host "🧹 Cleaning project..." -ForegroundColor Cyan
        flutter clean
        flutter pub get
        
        # Build release APK
        Write-Host "🔨 Building release APK..." -ForegroundColor Cyan
        flutter build apk --release
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Release APK built successfully!" -ForegroundColor Green
            Write-Host "📱 APK location: build/app/outputs/flutter-apk/app-release.apk" -ForegroundColor Cyan
        }
        else {
            Write-Host "❌ Release APK build failed" -ForegroundColor Red
            return $false
        }
        
    }
    catch {
        Write-Host "❌ Error building release APK: $_" -ForegroundColor Red
        return $false
    }
    
    return $true
}

# Function to build App Bundle
function Build-AppBundle {
    Write-Host "📦 Building App Bundle for Play Store..." -ForegroundColor Yellow
    
    try {
        # Clean first
        Write-Host "🧹 Cleaning project..." -ForegroundColor Cyan
        flutter clean
        flutter pub get
        
        # Build App Bundle
        Write-Host "🔨 Building App Bundle..." -ForegroundColor Cyan
        flutter build appbundle --release
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ App Bundle built successfully!" -ForegroundColor Green
            Write-Host "📱 AAB location: build/app/outputs/bundle/release/app-release.aab" -ForegroundColor Cyan
            Write-Host "🚀 Ready for Google Play Store upload!" -ForegroundColor Green
        }
        else {
            Write-Host "❌ App Bundle build failed" -ForegroundColor Red
            return $false
        }
        
    }
    catch {
        Write-Host "❌ Error building App Bundle: $_" -ForegroundColor Red
        return $false
    }
    
    return $true
}

# Function to run all steps
function Run-AllSteps {
    Write-Host "🚀 Running complete production setup..." -ForegroundColor Green
    
    $keystoreGenerated = Generate-ProductionKeystore
    if (-not $keystoreGenerated) {
        Write-Host "❌ Keystore generation failed. Aborting." -ForegroundColor Red
        return
    }
    
    Get-SHA256Fingerprints
    
    Write-Host "📋 NEXT STEPS:" -ForegroundColor Yellow
    Write-Host "1. Add the SHA-256 fingerprints to Firebase Console and Google Cloud Console" -ForegroundColor White
    Write-Host "2. Configure reCAPTCHA Enterprise in Google Cloud Console" -ForegroundColor White
    Write-Host "3. Enable App Check enforcement in Firebase Console" -ForegroundColor White
    Write-Host "4. Run this script with -BuildAppBundle to create production build" -ForegroundColor White
    
    $continue = Read-Host "Do you want to continue with building the App Bundle now? (y/N)"
    if ($continue -eq "y" -or $continue -eq "Y") {
        Build-AppBundle
    }
}

# Main execution logic
if ($All) {
    Run-AllSteps
}
elseif ($GenerateKeystore) {
    Generate-ProductionKeystore
}
elseif ($GetSHA256) {
    Get-SHA256Fingerprints
}
elseif ($BuildRelease) {
    Build-ReleaseAPK
}
elseif ($BuildAppBundle) {
    Build-AppBundle
}
else {
    Write-Host "📋 Usage:" -ForegroundColor Cyan
    Write-Host "  .\build_production_complete.ps1 -GenerateKeystore    # Generate production keystore" -ForegroundColor White
    Write-Host "  .\build_production_complete.ps1 -GetSHA256          # Get SHA-256 fingerprints" -ForegroundColor White
    Write-Host "  .\build_production_complete.ps1 -BuildRelease       # Build release APK" -ForegroundColor White
    Write-Host "  .\build_production_complete.ps1 -BuildAppBundle     # Build App Bundle for Play Store" -ForegroundColor White
    Write-Host "  .\build_production_complete.ps1 -All                # Run complete setup" -ForegroundColor White
    Write-Host ""
    Write-Host "🎯 For first-time setup, use: -All" -ForegroundColor Green
}

Write-Host "✅ Script completed!" -ForegroundColor Green 