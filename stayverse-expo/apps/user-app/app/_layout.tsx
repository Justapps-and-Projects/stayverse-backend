import "../global.css";
import "react-native-gesture-handler";

import { useEffect, useState } from "react";
import { Stack } from "expo-router";
import { StatusBar } from "expo-status-bar";
import { useFonts } from "expo-font";
import { GestureHandlerRootView } from "react-native-gesture-handler";
import { BottomSheetModalProvider } from "@gorhom/bottom-sheet";
import { StyleSheet } from "react-native";
import { colorScheme } from "nativewind";
import { neueMontrealFonts } from "@stayverse/assets";
import {
  initStayverseSentry,
  SentryNavigationBridge,
  SentryUserBridge,
  SocketLifecycle,
  StayverseQueryProvider,
  wrapWithSentry,
} from "@stayverse/core";
import { ThemeProvider, ToastHost, BrandSplash } from "@stayverse/ui";
import { FirebaseBootstrap } from "../src/FirebaseBootstrap";
import { StreamChatProvider } from "../src/StreamChatProvider";

initStayverseSentry();

const FONT_BOOT_TIMEOUT_MS = 4000;

function RootLayout() {
  const [loaded, fontError] = useFonts(neueMontrealFonts);
  const [fontTimedOut, setFontTimedOut] = useState(false);
  const [splashComplete, setSplashComplete] = useState(false);

  useEffect(() => {
    const timer = setTimeout(() => setSplashComplete(true), 1800);
    return () => clearTimeout(timer);
  }, []);

  useEffect(() => {
    const t = setTimeout(() => setFontTimedOut(true), FONT_BOOT_TIMEOUT_MS);
    return () => clearTimeout(t);
  }, []);

  // Never block the app forever if a font asset fails to load in release builds.
  if (!splashComplete || (!loaded && !fontError && !fontTimedOut)) {
    return <><StatusBar style="light" /><BrandSplash /></>;
  }

  return (
    <GestureHandlerRootView style={styles.flex}>
      <StayverseQueryProvider>
        <SocketLifecycle />
        <SentryUserBridge />
        <FirebaseBootstrap />
        <ThemeProvider onSchemeChange={(scheme) => colorScheme.set(scheme)}>
          <StreamChatProvider>
            <BottomSheetModalProvider>
              <StatusBar style="auto" />
              <SentryNavigationBridge />
              <Stack
                screenOptions={{
                  headerShown: false,
                  headerBackTitle: "Back",
                  headerBackButtonDisplayMode: "minimal",
                }}
              >
                <Stack.Screen name="index" />
                <Stack.Screen name="onboarding" />
                <Stack.Screen
                  name="pick-experience"
                  options={{ headerShown: true, title: "" }}
                />
                <Stack.Screen name="(auth)" />
                <Stack.Screen
                  name="(tabs)"
                  options={{ title: "Home", headerBackTitle: "Back" }}
                />
                <Stack.Screen
                  name="search/index"
                  options={{ headerShown: true, title: "Search" }}
                />
                <Stack.Screen
                  name="listing/[type]/[id]"
                  options={{ headerShown: true, title: "Details" }}
                />
                <Stack.Screen
                  name="book/[type]/[id]"
                  options={{ headerShown: true, title: "Bookings" }}
                />
                <Stack.Screen
                  name="book/payment"
                  options={{ headerShown: true, title: "Confirm Payment" }}
                />
                <Stack.Screen
                  name="book/confirmed"
                  options={{ headerShown: true, title: "Booking Confirmed" }}
                />
                <Stack.Screen
                  name="booking/[id]"
                  options={{ headerShown: true, title: "Details" }}
                />
                <Stack.Screen
                  name="wallet/index"
                  options={{ headerShown: true, title: "Wallet" }}
                />
                <Stack.Screen
                  name="wallet/withdraw"
                  options={{ headerShown: true, title: "Withdraw" }}
                />
                <Stack.Screen
                  name="booking/review"
                  options={{ headerShown: true, title: "Rating" }}
                />
                <Stack.Screen
                  name="profile/edit"
                  options={{ headerShown: true, title: "Edit Profile" }}
                />
                <Stack.Screen
                  name="profile/change-password"
                  options={{ headerShown: true, title: "Change Password" }}
                />
                <Stack.Screen
                  name="profile/kyc"
                  options={{ headerShown: true, title: "KYC Verification" }}
                />
                <Stack.Screen
                  name="profile/delete"
                  options={{ headerShown: true, title: "Delete Account" }}
                />
                <Stack.Screen
                  name="chat/[cid]"
                  options={{ headerShown: true, title: "Chat" }}
                />
                <Stack.Screen
                  name="dev/components"
                  options={{ headerShown: true, title: "UI Kitchen Sink" }}
                />
                <Stack.Screen
                  name="dev/map"
                  options={{ headerShown: true, title: "Maps" }}
                />
                <Stack.Screen
                  name="dev/media"
                  options={{ headerShown: true, title: "Media" }}
                />
                <Stack.Screen
                  name="dev/sentry"
                  options={{ headerShown: true, title: "Sentry" }}
                />
              </Stack>
              <ToastHost />
            </BottomSheetModalProvider>
          </StreamChatProvider>
        </ThemeProvider>
      </StayverseQueryProvider>
    </GestureHandlerRootView>
  );
}

export default wrapWithSentry(RootLayout);

const styles = StyleSheet.create({
  flex: { flex: 1 },
});
