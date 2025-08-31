# Supabase Auth Security Configuration

## 1. Enable Leaked Password Protection

### Via Dashboard:
1. Go to Supabase Dashboard → Authentication → Settings
2. Find "Security" section
3. Enable "Leaked Password Protection"
4. Save changes

## 2. Enable Multi-Factor Authentication (MFA) Options

### Via Dashboard:
1. Go to Supabase Dashboard → Authentication → Settings
2. Find "Multi-Factor Authentication" section
3. Enable the following MFA methods:

#### Required MFA Options to Enable:
- **TOTP (Time-based One-Time Password)** - Apps like Google Authenticator, Authy
- **Phone/SMS** - SMS-based verification codes
- **WebAuthn** - Hardware security keys, biometric authentication

#### Steps for Each Method:

##### TOTP (Recommended - Enable First):
1. Toggle ON "Time-based One-Time Password (TOTP)"
2. Configure issuer name (your app name)
3. Set QR code size and digits (default: 6 digits, 30-second window)

##### Phone/SMS:
1. Toggle ON "Phone authentication"
2. Configure SMS provider (Twilio recommended)
3. Add your Twilio credentials or other SMS provider
4. Test with a phone number

##### WebAuthn (Advanced):
1. Toggle ON "WebAuthn"
2. Configure allowed authenticator types
3. Set attestation requirements
4. Enable for both registration and authentication

### Minimum Recommended Configuration:
- Enable at least 2 MFA methods
- TOTP is essential (works offline)
- Phone/SMS as backup option
- WebAuthn for advanced security (optional but recommended)

### Via CLI (if using Supabase CLI):
```toml
# In supabase/config.toml
[auth]
enable_signup = true
enable_confirmations = true
enable_password_signup = true

# Security settings
enable_hibp_protection = true  # This enables leaked password protection
password_min_length = 8
password_requirements = ["lower", "upper", "number"]

# MFA settings
enable_mfa = true
mfa_max_enrolled_factors = 10

# MFA providers
[auth.mfa]
totp = { enabled = true, issuer = "YourAppName" }
phone = { enabled = true, template = "Your code is {{ .Code }}" }
webauthn = { enabled = true, debug = false }

# Session settings
jwt_expiry = 3600
refresh_token_rotation_enabled = true
security_update_password_require_reauthentication = true
```

## 3. Flutter App Integration for MFA

After enabling MFA in Supabase, you'll need to update your Flutter app to support MFA flows:

### Required Dependencies:
Add to your `pubspec.yaml`:
```yaml
dependencies:
  supabase_flutter: ^2.0.0
  qr_flutter: ^4.1.0  # For TOTP QR codes
  mobile_scanner: ^3.5.6  # For QR code scanning
```

### Basic MFA Implementation:
```dart
// Enable MFA for a user
Future<void> enableMFA() async {
  try {
    final factors = await Supabase.instance.client.auth.mfa.enroll(
      factorType: FactorType.totp,
      friendlyName: 'My Authenticator App',
    );
    
    // Show QR code to user for TOTP setup
    showQRCode(factors.qrCode);
  } catch (e) {
    print('MFA enrollment error: $e');
  }
}

// Verify MFA challenge
Future<void> verifyMFA(String code) async {
  try {
    await Supabase.instance.client.auth.mfa.challengeAndVerify(
      factorId: 'factor_id_here',
      code: code,
    );
  } catch (e) {
    print('MFA verification error: $e');
  }
}
```

## Additional Security Recommendations:

### 1. Enable Email Confirmations
- Prevents fake email registrations
- Ensures users have access to their email

### 2. Enable Secure Email Change
- Requires confirmation when users change email
- Prevents account takeovers

### 3. Set Strong Password Requirements
- Minimum 8 characters
- Require uppercase, lowercase, and numbers
- Consider requiring special characters

### 4. Configure Session Management
- Set appropriate JWT expiry times
- Enable refresh token rotation
- Require re-authentication for sensitive operations

### 5. MFA Best Practices
- Require MFA for admin accounts
- Allow users to enroll multiple factors
- Provide backup codes for account recovery
- Test MFA flows thoroughly

### 6. Additional Security Features
- Enable login rate limiting
- Configure suspicious activity detection
- Set up security event logging
- Implement account lockout policies

## Testing MFA Configuration

After enabling MFA options:

1. **Test TOTP Setup:**
   - Register a new user
   - Enable TOTP in their profile
   - Scan QR code with authenticator app
   - Test login with TOTP code

2. **Test Phone/SMS:**
   - Configure SMS provider
   - Test SMS delivery
   - Verify codes work correctly

3. **Test WebAuthn (if enabled):**
   - Test with hardware security keys
   - Test with biometric authentication
   - Verify cross-platform compatibility

## Security Compliance Checklist

✅ **Authentication Security:**
- [ ] Leaked password protection enabled
- [ ] At least 2 MFA methods enabled
- [ ] Strong password requirements set
- [ ] Email confirmations enabled

✅ **Session Security:**
- [ ] JWT expiry configured (≤ 1 hour recommended)
- [ ] Refresh token rotation enabled
- [ ] Re-authentication for sensitive operations

✅ **Account Security:**
- [ ] Rate limiting enabled
- [ ] Account lockout policies set
- [ ] Security event logging configured
- [ ] Backup recovery methods available

## Testing the Configuration

After enabling leaked password protection:

1. Try registering with a known compromised password (like "password123")
2. The system should reject it with an appropriate error message
3. Verify that strong passwords are accepted normally

## Impact on Your Flutter App

No code changes needed in your Flutter app - this is handled automatically by Supabase Auth. Users will simply see error messages when they try to use compromised passwords during:

- Account registration
- Password changes
- Password resets

The error will be returned through your existing Supabase auth methods.
