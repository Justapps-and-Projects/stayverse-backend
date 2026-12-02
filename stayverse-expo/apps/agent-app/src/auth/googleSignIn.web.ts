// Keep native Firebase/Google SDKs out of the web bundle.
export { promptGoogleIdToken as promptAgentGoogleIdToken } from "@stayverse/core";
export async function signOutAgentSocialSession(): Promise<void> {}
