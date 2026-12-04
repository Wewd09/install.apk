# Needlefull

## Email registration

Registration uses Firebase Authentication's email verification link, so it
does not require Cloud Functions or a Firebase billing account:

1. The user submits an email address.
2. The app creates an unverified Firebase Auth account with a random temporary
   password and sends Firebase's verification email.
3. After the email is verified, the user sets and confirms a password.
4. The app saves the customer profile, clears the temporary password from
   secure device storage, signs out, and returns to login.

The temporary password is held only in device secure storage while setup is
pending; it is never shown to the user. Registration can resume after reopening
the app while the Firebase session and secure storage are still available.

### Firebase setup

1. In the Firebase Console for project `needlefull`, enable **Authentication →
   Sign-in method → Email/Password**.
2. Confirm the Firestore database exists. The app stores customer profiles in
   `users/{uid}`.
3. In **Authentication → Templates**, ensure the **Email address verification**
   template is enabled.
4. If the deployed Firestore rules need updating, review `firestore.rules`
   before deploying; deployment replaces the project's existing rules. Then
   run:

   ```powershell
   firebase deploy --project needlefull --only firestore:rules
   ```

No Resend account, Cloud Functions deployment, API key, or billing plan is
needed for this verification-link flow.
