# Needlefull

## Email registration

Registration uses Firebase callable functions and Resend:

1. The user submits an email address and receives a six-digit OTP.
2. The user verifies the OTP, then sets and confirms a password.
3. The backend creates a verified Firebase Authentication account and its
   `users/{uid}` customer profile. The app returns to login; it does not
   automatically sign the new user in.

The OTP is valid for 10 minutes, can be checked up to five times, and can be
resent once per minute. Requests are also rate-limited per IP. Firestore stores
only an HMAC of the OTP and a one-time registration token; clients cannot read
or write those records.

### Configure and deploy

1. Enable Firebase Authentication with the Email/Password provider and create
   the Firestore database.
2. Set up Resend and verify the sender address/domain used for `EMAIL_FROM`.
   Cloud Functions deployment requires a Firebase project on the Blaze plan.
3. Configure the secrets without putting them in source control:

   ```powershell
   firebase functions:secrets:set RESEND_API_KEY
   node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
   firebase functions:secrets:set OTP_PEPPER
   ```

   Use the generated random value as `OTP_PEPPER`. During deployment, provide
   `EMAIL_FROM` in the format `Needlefull <verified-sender@example.com>`.
4. Deploy the callable functions and Firestore rules:

   ```powershell
   firebase deploy --only functions,firestore:rules
   ```

Functions run in `us-central1`, matching the Flutter client configuration.
