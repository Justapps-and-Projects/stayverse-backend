import { getApp } from "@react-native-firebase/app";
import { getAuth, GoogleAuthProvider, signInWithCredential, signOut } from "@react-native-firebase/auth";
import { Platform } from "react-native";
import { GoogleSignin, statusCodes } from "@react-native-google-signin/google-signin";
import { getEnv, SocialSignInCancelled } from "@stayverse/core";

export async function promptAgentGoogleIdToken(): Promise<{ idToken: string; firstname?: string; lastname?: string }> {
  const app = getApp();
  if (app.options.projectId !== "stayverse-82fdd") {
    throw new Error("Sign-in configuration is unavailable. Please contact support.");
  }
  const iosClientId = getEnv().GOOGLE_IOS_CLIENT_ID;
  if (Platform.OS === "ios" && !iosClientId) {
    throw new Error("Google sign-in is not available in this build. Please sign in with email.");
  }
  GoogleSignin.configure({
    webClientId: "576811326554-t11hkabu4d5oog1vf8ce8renubj219qn.apps.googleusercontent.com",
    iosClientId: iosClientId || undefined,
  });
  try {
    if (Platform.OS === "android") await GoogleSignin.hasPlayServices({ showPlayServicesUpdateDialog: true });
    const result = await GoogleSignin.signIn();
    if (result.type === "cancelled") throw new SocialSignInCancelled();
    const idToken = result.data?.idToken;
    if (!idToken) throw new Error("Google did not return a sign-in token.");
    // Firebase and the StayVerse API have separate sessions. The API still expects
    // the original Google ID token, not a Firebase ID token.
    const credential = GoogleAuthProvider.credential(idToken);
    await signInWithCredential(getAuth(app), credential);
    return { idToken };
  } catch (error) {
    if ((error as { code?: string }).code === statusCodes.SIGN_IN_CANCELLED) throw new SocialSignInCancelled();
    throw error;
  }
}

/** Clear both sessions after app logout or a rejected StayVerse login. */
export async function signOutAgentSocialSession(): Promise<void> {
  await Promise.allSettled([
    Promise.resolve().then(() => signOut(getAuth())),
    Promise.resolve().then(() => GoogleSignin.signOut()),
  ]);
}
