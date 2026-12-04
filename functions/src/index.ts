import { createHmac, randomBytes, randomInt, timingSafeEqual } from "node:crypto";
import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import {
  FieldValue,
  Timestamp,
  getFirestore,
} from "firebase-admin/firestore";
import { defineSecret, defineString } from "firebase-functions/params";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { Resend } from "resend";

initializeApp();

const db = getFirestore();
const OTP_PEPPER = defineSecret("OTP_PEPPER");
const RESEND_API_KEY = defineSecret("RESEND_API_KEY");
const EMAIL_FROM = defineString("EMAIL_FROM");
const OTP_LIFETIME_MS = 10 * 60 * 1000;
const REGISTRATION_TOKEN_LIFETIME_MS = 10 * 60 * 1000;
const EMAIL_RESEND_INTERVAL_MS = 60 * 1000;
const IP_WINDOW_MS = 60 * 60 * 1000;
const IP_REQUEST_LIMIT = 10;
const OTP_ATTEMPT_LIMIT = 5;

function normalizeEmail(value: unknown): string {
  if (typeof value !== "string") {
    throw new HttpsError("invalid-argument", "Enter a valid email address.");
  }
  const email = value.trim().toLowerCase();
  if (!/^[\w.+-]+@[\w-]+(?:\.[\w-]+)+$/.test(email) || email.length > 254) {
    throw new HttpsError("invalid-argument", "Enter a valid email address.");
  }
  return email;
}

function digest(value: string): string {
  return createHmac("sha256", OTP_PEPPER.value()).update(value).digest("hex");
}

function matchesDigest(value: string, expected: string): boolean {
  const actualBytes = Buffer.from(digest(value), "hex");
  const expectedBytes = Buffer.from(expected, "hex");
  return actualBytes.length === expectedBytes.length
    && timingSafeEqual(actualBytes, expectedBytes);
}

function emailDocumentId(email: string): string {
  return digest(`email:${email}`);
}

function ipDocumentId(ip: string): string {
  return digest(`ip:${ip}`);
}

export const requestEmailOtp = onCall(
  {
    region: "us-central1",
    secrets: [OTP_PEPPER, RESEND_API_KEY],
    maxInstances: 5,
  },
  async (request) => {
    const email = normalizeEmail(request.data?.email);
    const ip = request.rawRequest.ip ?? "unknown";
    const emailRef = db.collection("emailOtpRequests").doc(emailDocumentId(email));
    const ipRef = db.collection("emailOtpRateLimits").doc(ipDocumentId(ip));
    const now = Date.now();
    const code = randomInt(100000, 1000000).toString();
    const codeHash = digest(`otp:${email}:${code}`);

    await db.runTransaction(async (transaction) => {
      const [emailSnapshot, ipSnapshot] = await Promise.all([
        transaction.get(emailRef),
        transaction.get(ipRef),
      ]);
      const lastSentAt = emailSnapshot.get("sentAt") as Timestamp | undefined;
      if (lastSentAt && now - lastSentAt.toMillis() < EMAIL_RESEND_INTERVAL_MS) {
        throw new HttpsError(
          "resource-exhausted",
          "Please wait a minute before requesting another code.",
        );
      }

      const ipWindowStart = ipSnapshot.get("windowStartedAt") as Timestamp | undefined;
      const inCurrentWindow = ipWindowStart !== undefined
        && now - ipWindowStart.toMillis() < IP_WINDOW_MS;
      const requestCount = inCurrentWindow
        ? ipSnapshot.get("requestCount") as number
        : 0;
      if (requestCount >= IP_REQUEST_LIMIT) {
        throw new HttpsError(
          "resource-exhausted",
          "Too many verification requests. Please try again later.",
        );
      }

      transaction.set(emailRef, {
        codeHash,
        status: "pending",
        attempts: 0,
        sentAt: Timestamp.fromMillis(now),
        expiresAt: Timestamp.fromMillis(now + OTP_LIFETIME_MS),
      });
      transaction.set(ipRef, {
        windowStartedAt: inCurrentWindow ? ipWindowStart : Timestamp.fromMillis(now),
        requestCount: requestCount + 1,
      });
    });

    let deliveryFailed = false;
    try {
      const resend = new Resend(RESEND_API_KEY.value());
      const { error } = await resend.emails.send({
        from: EMAIL_FROM.value(),
        to: email,
        subject: "Your Needlefull verification code",
        text: `Your Needlefull verification code is ${code}. It expires in 10 minutes.`,
        html: `<p>Your Needlefull verification code is:</p><p style="font-size:24px;font-weight:bold;letter-spacing:4px">${code}</p><p>This code expires in 10 minutes. If you did not request it, you can ignore this email.</p>`,
      });
      deliveryFailed = error !== null;
    } catch {
      deliveryFailed = true;
    }

    if (deliveryFailed) {
      await emailRef.update({ status: "delivery_failed" });
      throw new HttpsError(
        "internal",
        "We could not send the verification email. Please try again later.",
      );
    }
    await emailRef.update({ status: "active" });

    return { sent: true };
  },
);

export const verifyEmailOtp = onCall(
  {
    region: "us-central1",
    secrets: [OTP_PEPPER],
    maxInstances: 5,
  },
  async (request) => {
    const email = normalizeEmail(request.data?.email);
    const code = request.data?.code;
    if (typeof code !== "string" || !/^\d{6}$/.test(code)) {
      throw new HttpsError("invalid-argument", "Enter the six-digit code.");
    }

    const emailRef = db.collection("emailOtpRequests").doc(emailDocumentId(email));
    const registrationToken = randomBytes(32).toString("hex");
    const registrationTokenHash = digest(`registration:${email}:${registrationToken}`);
    const now = Date.now();

    const verified = await db.runTransaction(async (transaction) => {
      const snapshot = await transaction.get(emailRef);
      if (!snapshot.exists) {
        throw new HttpsError("not-found", "Request a verification code first.");
      }
      const status = snapshot.get("status") as string;
      const expiresAt = snapshot.get("expiresAt") as Timestamp | undefined;
      if (!expiresAt || expiresAt.toMillis() <= now) {
        throw new HttpsError(
          "deadline-exceeded",
          "This code has expired. Request a new one.",
        );
      }
      if (status !== "active") {
        throw new HttpsError(
          "failed-precondition",
          "This code is not available. Request a new one.",
        );
      }

      const attempts = (snapshot.get("attempts") as number | undefined) ?? 0;
      if (attempts >= OTP_ATTEMPT_LIMIT) {
        throw new HttpsError(
          "resource-exhausted",
          "Too many incorrect attempts. Request a new code.",
        );
      }

      const codeHash = snapshot.get("codeHash") as string | undefined;
      if (!codeHash || !matchesDigest(`otp:${email}:${code}`, codeHash)) {
        const nextAttempts = attempts + 1;
        transaction.update(emailRef, {
          attempts: nextAttempts,
          status: nextAttempts >= OTP_ATTEMPT_LIMIT ? "locked" : "active",
        });
        return false;
      }

      transaction.update(emailRef, {
        status: "verified",
        registrationTokenHash,
        registrationTokenExpiresAt: Timestamp.fromMillis(
          now + REGISTRATION_TOKEN_LIFETIME_MS,
        ),
        verifiedAt: FieldValue.serverTimestamp(),
        codeHash: FieldValue.delete(),
      });
      return true;
    });

    if (!verified) {
      throw new HttpsError("invalid-argument", "That verification code is incorrect.");
    }
    return { registrationToken };
  },
);

export const completeEmailRegistration = onCall(
  {
    region: "us-central1",
    secrets: [OTP_PEPPER],
    maxInstances: 5,
  },
  async (request) => {
    const email = normalizeEmail(request.data?.email);
    const registrationToken = request.data?.registrationToken;
    const password = request.data?.password;
    if (typeof registrationToken !== "string" || registrationToken.length !== 64) {
      throw new HttpsError("invalid-argument", "Verify your email before continuing.");
    }
    if (typeof password !== "string" || password.length < 6 || password.length > 128) {
      throw new HttpsError(
        "invalid-argument",
        "Password must be between 6 and 128 characters.",
      );
    }

    const emailRef = db.collection("emailOtpRequests").doc(emailDocumentId(email));
    const now = Date.now();

    await db.runTransaction(async (transaction) => {
      const snapshot = await transaction.get(emailRef);
      if (!snapshot.exists || snapshot.get("status") !== "verified") {
        throw new HttpsError(
          "failed-precondition",
          "Verification expired. Request and verify a new code.",
        );
      }
      const expiresAt = snapshot.get("registrationTokenExpiresAt") as Timestamp | undefined;
      const storedHash = snapshot.get("registrationTokenHash") as string | undefined;
      if (
        !expiresAt
        || expiresAt.toMillis() <= now
        || !storedHash
        || !matchesDigest(`registration:${email}:${registrationToken}`, storedHash)
      ) {
        throw new HttpsError(
          "failed-precondition",
          "Verification expired. Request and verify a new code.",
        );
      }
    });

    let user;
    try {
      user = await getAuth().createUser({
        email,
        password,
        emailVerified: true,
      });
    } catch (error) {
      if (
        typeof error === "object"
        && error !== null
        && "code" in error
        && error.code === "auth/email-already-exists"
      ) {
        throw new HttpsError(
          "already-exists",
          "An account with this email already exists. Please log in.",
        );
      }
      throw new HttpsError(
        "internal",
        "Could not create the account. Please retry registration.",
      );
    }

    await db.collection("users").doc(user.uid).set({
      email,
      role: "customer",
      createdAt: FieldValue.serverTimestamp(),
    });
    await db.runTransaction(async (transaction) => {
      const snapshot = await transaction.get(emailRef);
      if (snapshot.exists && snapshot.get("status") === "verified") {
        const storedHash = snapshot.get("registrationTokenHash") as string | undefined;
        if (
          storedHash
          && matchesDigest(`registration:${email}:${registrationToken}`, storedHash)
        ) {
        transaction.update(emailRef, {
          status: "completed",
          registrationTokenHash: FieldValue.delete(),
        });
        }
      }
    });

    return { created: true };
  },
);
