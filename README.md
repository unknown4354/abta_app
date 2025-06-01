# ABTA App

A Flutter application for the All Bharat Transporters Association.

## Deployment Optimization

This project has been optimized for production deployment with the following features:

1. **Android Optimization**
   - ProGuard rules for code shrinking
   - APK splitting by architecture
   - Resource shrinking enabled
   - Minification enabled

2. **Web Optimization**
   - Custom Service Worker with optimized caching strategies
   - Asset compression with gzip

3. **Code Optimization**
   - Conditional debug prints
   - Error handling in initialization
   - Performance monitoring

4. **Tooling**
   - Deployment script for automating builds
   - Image optimization

## Deployment

To deploy the optimized app, run:

```bash
# On Windows
cd scripts
.\deploy.sh

# On macOS/Linux
cd scripts
chmod +x deploy.sh
./deploy.sh
```

## Documentation

- [Deployment Optimization Guide](docs/deployment_optimization.md) - Production deployment strategies
- [Robust OTP Authentication System](docs/ROBUST_OTP_SYSTEM.md) - Comprehensive OTP security documentation

## Security Features

The ABTA app now includes an extremely robust OTP authentication system with:

- **Enterprise-grade security** with device fingerprinting and rate limiting
- **Advanced pattern detection** to prevent fraudulent OTP attempts  
- **Comprehensive session management** with automatic recovery
- **Real-time security monitoring** and event logging
- **User-friendly interface** with modern UI/UX design

### Quick Start with Robust OTP

```dart
// Navigate to the robust OTP system
Get.toNamed(Routes.ROBUST_OTP);

// Or integrate into existing flow
final otpController = Get.find<RobustOTPController>();
await otpController.sendOTP();
await otpController.verifyOTP();
```
