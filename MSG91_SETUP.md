# MSG91 Authentication Setup Guide

This guide will help you set up MSG91 for OTP verification in the ABTA App, replacing Firebase Authentication while keeping Firestore for user data storage.

## Prerequisites

1. A MSG91 account (sign up at https://msg91.com/)
2. Flutter SDK installed
3. Firebase project with Firestore enabled (for user data storage)

## Steps to Set Up MSG91

### 1. Create MSG91 Account and Get Credentials

1. Go to [MSG91 Console](https://control.msg91.com/)
2. Sign up for a new account or login to existing account
3. Navigate to **API** section in the dashboard
4. Note down your **Auth Key** from the API section
5. Create an OTP template:
   - Go to **OTP** section
   - Click **Create Template**
   - Choose SMS channel
   - Create a template like: "Your ABTA verification code is {#var#}. Valid for 5 minutes."
   - Note down the **Template ID**

### 2. Configure MSG91 Service

Update the MSG91 service configuration in `lib/services/msg91_service.dart`:

```dart
class MSG91Service extends GetxService {
  // MSG91 Configuration
  static const String _baseUrl = 'https://control.msg91.com/api/v5';
  static const String _authKey = 'YOUR_ACTUAL_MSG91_AUTH_KEY'; // Replace with your auth key
  static const String _templateId = 'YOUR_ACTUAL_TEMPLATE_ID'; // Replace with your template ID
  
  // Set to false in production
  static const bool _isTestMode = true; // For testing purposes
}
```

**Important:** Replace the placeholder values with your actual MSG91 credentials.

### 3. Production vs Test Mode

#### Test Mode (Development)
- Set `_isTestMode = true` in `msg91_service.dart`
- Uses fixed OTP: `123456` for testing
- No actual SMS sent (saves costs during development)
- Shows test mode notice in UI

#### Production Mode
- Set `_isTestMode = false` in `msg91_service.dart`
- Sends real SMS via MSG91 API
- Uses actual MSG91 credentials

### 4. Update Routes (Optional)

If you want to use the new MSG91 authentication views, update your routes in `lib/routes/app_pages.dart`:

```dart
static final routes = [
  GetPage(
    name: Routes.LOGIN,
    page: () => const LoginViewMSG91(),
    binding: AuthBinding(),
  ),
  GetPage(
    name: Routes.REGISTER,
    page: () => const RegistrationViewMSG91(),
    binding: AuthBinding(),
  ),
  // ... other routes
];
```

## Key Features

### 1. OTP Verification Flow
- User enters phone number
- MSG91 sends OTP via SMS
- User enters OTP for verification
- System validates OTP and authenticates user

### 2. User Management
- New users: Redirected to registration after OTP verification
- Existing users: Logged in automatically after OTP verification
- User data stored in Firestore with enhanced fields

### 3. Session Management
- 7-day session validity
- Automatic session restoration
- Secure logout with data cleanup

### 4. Security Features
- Maximum 3 OTP attempts per session
- 5-minute OTP validity
- Session-based OTP verification
- Encrypted session IDs

## Authentication Flow

### New User Registration
1. User enters phone number
2. MSG91 sends OTP
3. User verifies OTP
4. System checks if user exists in Firestore
5. If new user: Navigate to registration screen
6. User completes profile with name, email, and role-specific details
7. User data saved to Firestore
8. User logged in and navigated to home

### Existing User Login
1. User enters phone number
2. MSG91 sends OTP
3. User verifies OTP
4. System finds existing user in Firestore
5. User logged in automatically and navigated to home

## Firestore Data Structure

### Users Collection
```
users/{userId}
├── id: string
├── name: string
├── email: string
├── phoneNumber: string
├── userType: string (UserType enum)
├── specificFields: map (role-specific data)
├── emailVerified: boolean
├── phoneVerified: boolean
├── isActive: boolean
├── createdAt: timestamp
├── lastLogin: timestamp
└── updatedAt: timestamp (when updated)
```

### User Types and Specific Fields
- **Truck Owner**: Vehicle Registration Number, License Number, Vehicle Type
- **Fleet Owner**: Company Name, Fleet Size, Business Registration Number
- **Broker**: Broker License Number, Areas of Operation, Years of Experience
- **Transporter**: Company Name, Transport License Number, Service Areas

## API Reference

### MSG91Service Methods

#### `sendOTP(String phoneNumber)`
- Sends OTP to the given phone number
- Returns session ID for verification
- Handles both test and production modes

#### `verifyOTP(String sessionId, String otp)`
- Verifies the OTP against the session
- Returns verification result with phone number
- Manages attempt limits and expiry

#### `resendOTP(String sessionId)`
- Resends OTP for the same session
- Generates new session ID
- Resets attempt counter

### AuthServiceMSG91 Methods

#### `sendOTP(String phoneNumber)`
- Wrapper around MSG91Service.sendOTP
- Manages authentication session state

#### `verifyOTP(String otp)`
- Verifies OTP and checks user existence
- Returns authentication result with user status

#### `registerUser(...)`
- Registers new user in Firestore
- Validates email uniqueness
- Creates complete user profile

## Error Handling

### Common Errors and Solutions

1. **"Invalid phone number format"**
   - Ensure 10-digit Indian mobile number
   - Remove country code if provided

2. **"OTP has expired"**
   - OTP valid for 5 minutes only
   - Request new OTP

3. **"Maximum OTP attempts exceeded"**
   - User exceeded 3 attempts
   - Must request new OTP

4. **"Email already exists"**
   - Email is already registered
   - Use different email for registration

5. **"Failed to send OTP"**
   - Check MSG91 credentials
   - Verify account balance (production)
   - Check network connectivity

## Testing

### Test Phone Numbers (Development)
- Use any valid 10-digit Indian mobile number
- Fixed OTP: `123456` in test mode
- No actual SMS sent in test mode

### Production Testing
- Use real phone numbers
- Actual SMS will be sent
- Check MSG91 dashboard for delivery status

## Security Considerations

1. **Credentials Security**
   - Never commit real MSG91 credentials to version control
   - Use environment variables for production
   - Rotate credentials periodically

2. **Rate Limiting**
   - MSG91 has built-in rate limiting
   - App implements session-based attempt limiting
   - Consider additional rate limiting for production

3. **Data Protection**
   - Phone numbers stored securely in Firestore
   - Session data cleared after use
   - User data encrypted in transit

## Migration from Firebase Auth

### Steps to Migrate Existing Users
1. Export existing user data from Firebase Auth
2. Create corresponding documents in Firestore
3. Map Firebase UIDs to phone numbers
4. Update user records with phone verification status

### Gradual Migration Strategy
1. Keep both authentication systems running
2. Migrate users on next login
3. Gradually phase out Firebase Auth
4. Clean up unused Firebase Auth users

## Troubleshooting

### Development Issues
- Check console logs for detailed error messages
- Verify MSG91 service initialization
- Ensure Firestore rules allow read/write access

### Production Issues
- Monitor MSG91 dashboard for delivery status
- Check Firestore usage and quotas
- Verify network connectivity and DNS resolution

### Performance Optimization
- Implement connection pooling for HTTP requests
- Cache user data locally with proper invalidation
- Use Firestore offline persistence

## Support

For MSG91-related issues:
- MSG91 Documentation: https://docs.msg91.com/
- MSG91 Support: support@msg91.com

For implementation issues:
- Check application logs
- Review Firestore security rules
- Verify network permissions

## Cost Considerations

### MSG91 Pricing
- SMS costs vary by country and volume
- OTP messages typically cost ₹0.15-0.25 per SMS
- Consider bulk pricing for high volume

### Firestore Pricing
- Pay per read/write operation
- Optimize queries to reduce costs
- Use Firestore local cache where possible

## Monitoring and Analytics

### Key Metrics to Track
- OTP success/failure rates
- Authentication completion rates
- User registration conversion
- Session duration and retention

### Recommended Tools
- Firebase Analytics (for user behavior)
- MSG91 Dashboard (for SMS delivery)
- Custom logging for debugging

---

## Quick Start Checklist

- [ ] Create MSG91 account and get credentials
- [ ] Update `msg91_service.dart` with your credentials
- [ ] Set up Firestore with proper security rules
- [ ] Test with `_isTestMode = true`
- [ ] Verify OTP flow works end-to-end
- [ ] Test user registration and login
- [ ] Switch to production mode and test with real SMS
- [ ] Deploy and monitor performance

For any questions or issues, refer to the troubleshooting section or check the application logs for detailed error information. 