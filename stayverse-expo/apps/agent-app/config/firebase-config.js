const fs = require("node:fs");
const path = require("node:path");
const plist = require("@expo/plist").default;

/** Use the same plist for Expo runtime settings and native Firebase initialization. */
function readAgentFirebaseConfig(appRoot, env = process.env) {
  const googleServicesFile = "./GoogleService-Info.plist";
  const config = plist.parse(fs.readFileSync(path.resolve(appRoot, googleServicesFile), "utf8"));
  if (config.PROJECT_ID !== "stayverse-82fdd" || config.BUNDLE_ID !== "com.stayverse.agent.app") {
    throw new Error("Agent Firebase plist must target stayverse-82fdd / com.stayverse.agent.app.");
  }
  if (typeof config.CLIENT_ID !== "string" || !config.CLIENT_ID.endsWith(".apps.googleusercontent.com")) {
    throw new Error("Agent Firebase plist is missing its iOS OAuth CLIENT_ID. Download the current Agent plist from Firebase.");
  }
  const reversedClientId = config.CLIENT_ID.split(".").reverse().join(".");
  if (config.REVERSED_CLIENT_ID !== reversedClientId) {
    throw new Error("Agent Firebase plist has an inconsistent REVERSED_CLIENT_ID.");
  }
  if (env.EXPO_PUBLIC_GOOGLE_AGENT_IOS_CLIENT_ID && env.EXPO_PUBLIC_GOOGLE_AGENT_IOS_CLIENT_ID !== config.CLIENT_ID) {
    throw new Error("EXPO_PUBLIC_GOOGLE_AGENT_IOS_CLIENT_ID conflicts with the Agent Firebase plist. Remove the stale override.");
  }
  return { googleServicesFile, iosClientId: config.CLIENT_ID, reversedClientId, projectId: config.PROJECT_ID };
}
module.exports = { readAgentFirebaseConfig };
