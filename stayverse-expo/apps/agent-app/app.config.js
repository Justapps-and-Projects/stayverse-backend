const path = require("path");
const fs = require("fs");
const { readAgentFirebaseConfig } = require("./config/firebase-config");

function loadEnvFile() {
  const appEnv = process.env.APP_ENV || "development";
  const root = path.resolve(__dirname, "../..");
  const candidates = [
    path.join(root, `.env.${appEnv}`),
    path.join(root, ".env"),
    path.join(__dirname, `.env.${appEnv}`),
    path.join(__dirname, ".env"),
  ];

  for (const file of candidates) {
    if (!fs.existsSync(file)) continue;
    const text = fs.readFileSync(file, "utf8");
    for (const line of text.split("\n")) {
      const trimmed = line.trim();
      if (!trimmed || trimmed.startsWith("#")) continue;
      const eq = trimmed.indexOf("=");
      if (eq <= 0) continue;
      const key = trimmed.slice(0, eq).trim();
      let value = trimmed.slice(eq + 1).trim();
      if (
        (value.startsWith('"') && value.endsWith('"')) ||
        (value.startsWith("'") && value.endsWith("'"))
      ) {
        value = value.slice(1, -1);
      }
      if (process.env[key] === undefined) {
        process.env[key] = value;
      }
    }
    break;
  }

  return appEnv;
}

const appEnv = loadEnvFile();
const agentFirebase = readAgentFirebaseConfig(__dirname);

/** @type {import('expo/config').ExpoConfig} */
module.exports = ({ config }) => ({
  ...config,
  name: "Stayverse Agent",
  slug: "stayverse-agent-app",
  owner: "oyekunlesolomon",
  version: "2.0.3",
  orientation: "portrait",
  icon: "./assets/icon.png",
  scheme: "stayverse-agent",
  userInterfaceStyle: "automatic",
  newArchEnabled: true,
  splash: {
    image: "./assets/splash-icon.png",
    resizeMode: "contain",
    backgroundColor: "#000000",
  },
  ios: {
    supportsTablet: true,
    entitlements: { "aps-environment": "production" },
    usesAppleSignIn: true,
    bundleIdentifier: "com.stayverse.agent.app",
    buildNumber: "17",
    googleServicesFile: agentFirebase.googleServicesFile,
    config: {
      googleMapsApiKey:
        process.env.EXPO_PUBLIC_GOOGLE_MAPS_SDK_KEY ||
        process.env.EXPO_PUBLIC_GOOGLE_API_KEY ||
        "",
    },
    infoPlist: {
      ITSAppUsesNonExemptEncryption: false,
      UIBackgroundModes: ["remote-notification", "fetch"],
      NSLocationWhenInUseUsageDescription:
        "Stayverse Agent uses your location to set listing addresses and share live location during ride jobs.",
      NSLocationAlwaysAndWhenInUseUsageDescription:
        "Stayverse Agent uses your location to set listing addresses and share live location during ride jobs.",
      NSCameraUsageDescription:
        "We need camera access to allow you to take and send images.",
      NSPhotoLibraryUsageDescription:
        "We need access to your photo library so you can upload product images and set a profile picture.",
      NSPhotoLibraryAddUsageDescription:
        "We need permission to save images to your photo library.",
      NSMicrophoneUsageDescription:
        "We need microphone access to let you record audio and make calls.",
    },
  },
  android: {
    adaptiveIcon: {
      backgroundColor: "#FFFFFF",
      foregroundImage: "./assets/android-icon-foreground.png",
      backgroundImage: "./assets/android-icon-background.png",
      monochromeImage: "./assets/android-icon-monochrome.png",
    },
    package: "com.stayverse.agent.app",
    versionCode: 51,
    googleServicesFile: "./google-services.json",
    predictiveBackGestureEnabled: false,
    config: {
      googleMaps: {
        apiKey:
          process.env.EXPO_PUBLIC_GOOGLE_MAPS_SDK_KEY ||
          process.env.EXPO_PUBLIC_GOOGLE_API_KEY ||
          "",
      },
    },
    permissions: [
      "ACCESS_COARSE_LOCATION",
      "ACCESS_FINE_LOCATION",
      "CAMERA",
      "READ_MEDIA_IMAGES",
      "READ_EXTERNAL_STORAGE",
    ],
  },
  web: {
    favicon: "./assets/favicon.png",
    bundler: "metro",
  },
  plugins: [
    ["expo-splash-screen", { image: "./assets/splash-icon.png", imageWidth: 300, resizeMode: "contain", backgroundColor: "#000000" }],
    [
      "react-native-maps",
      {
        iosGoogleMapsApiKey: process.env.EXPO_PUBLIC_GOOGLE_MAPS_SDK_KEY || process.env.EXPO_PUBLIC_GOOGLE_API_KEY || "",
        androidGoogleMapsApiKey: process.env.EXPO_PUBLIC_GOOGLE_MAPS_SDK_KEY || process.env.EXPO_PUBLIC_GOOGLE_API_KEY || "",
      },
    ],
    "expo-router",
    "expo-status-bar",
    "expo-secure-store",
    "expo-web-browser",
    "expo-apple-authentication",
    "@react-native-google-signin/google-signin",
    [
      "expo-local-authentication",
      {
        faceIDPermission:
          "Allow Stayverse Agent to use Face ID so you can unlock the app.",
      },
    ],
    [
      "expo-location",
      {
        locationWhenInUsePermission:
          "Stayverse Agent uses your location to set listing addresses and share live location during ride jobs.",
        locationAlwaysAndWhenInUsePermission:
          "Stayverse Agent uses your location to set listing addresses and share live location during ride jobs.",
      },
    ],
    [
      "expo-camera",
      {
        cameraPermission:
          "We need camera access to allow you to take and send images.",
        microphonePermission:
          "We need microphone access to let you record audio and make calls.",
        recordAudioAndroid: false,
      },
    ],
    [
      "expo-image-picker",
      {
        photosPermission:
          "We need access to your photo library so you can upload product images and set a profile picture.",
        cameraPermission:
          "We need camera access to allow you to take and send images.",
      },
    ],
    "@sentry/react-native/expo",
    "@react-native-firebase/app",
    "@react-native-firebase/messaging",
    [
      "expo-build-properties",
      {
        ios: {
          useFrameworks: "static",
          forceStaticLinking: ["RNFBApp", "RNFBAuth", "RNFBMessaging", "RNFBAnalytics"],
        },
      },
    ],
  ],
  experiments: {
    typedRoutes: true,
  },
  extra: {
    eas: {
      projectId: "f512d490-cc8c-4f7f-b7bb-0a5a977157dd",
    },
    stayverse: {
      APP_ENV: appEnv,
      APP_TARGET: "agent",
      GOOGLE_IOS_CLIENT_ID: agentFirebase.iosClientId,
      API_BASE_URL:
        process.env.EXPO_PUBLIC_API_BASE_URL ||
        "https://stayverse-backend-v2.onrender.com",
      SOCKET_URL:
        process.env.EXPO_PUBLIC_SOCKET_URL ||
        process.env.EXPO_PUBLIC_API_BASE_URL ||
        "https://stayverse-backend-v2.onrender.com",
      GOOGLE_API_KEY: process.env.EXPO_PUBLIC_GOOGLE_API_KEY || "",
      GET_STREAM_KEY: process.env.EXPO_PUBLIC_GET_STREAM_KEY || "",
      SENTRY_DSN: process.env.EXPO_PUBLIC_SENTRY_DSN || "",
    },
  },
});
