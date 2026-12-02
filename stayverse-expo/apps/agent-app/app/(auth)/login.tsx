import { promptAgentGoogleIdToken, signOutAgentSocialSession } from "../../src/auth/googleSignIn";
import { useCallback, useMemo, useState } from "react";
import {
  Keyboard,
  KeyboardAvoidingView,
  Platform,
  Pressable,
  ScrollView,
  StyleSheet,
  View,
  useWindowDimensions,
} from "react-native";
import { Ionicons } from "@expo/vector-icons";
import { Stack, router, type Href } from "expo-router";
import {
  forceDevLogin,
  getEnv,
  isApiError,
  isSocialSignInCancelled,
  promptAppleIdToken,
  useLoginMutation,
  useSocialLoginMutation,
  validateEmail,
  validateLoginPassword,
} from "@stayverse/core";
import {
  Button,
  SocialSignInButtons,
  Text,
  TextField,
  showToast,
  spacing,
  useTheme,
} from "@stayverse/ui";

/**
 * Flutter agent `LoginPage` — "Sign In", dark CTA, signup → SignupAs.
 * Uses shared Button (same as onboarding) + underlined text links.
 */
export default function LoginScreen() {
  const { colors } = useTheme();
  const { height } = useWindowDimensions();
  const loginMutation = useLoginMutation();
  const socialLogin = useSocialLoginMutation();
  const isDev = getEnv().APP_ENV === "development" && __DEV__;

  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [touched, setTouched] = useState({ email: false, password: false });

  const emailError = useMemo(
    () => (touched.email ? validateEmail(email) : null),
    [email, touched.email],
  );
  const passwordError = useMemo(
    () => (touched.password ? validateLoginPassword(password) : null),
    [password, touched.password],
  );

  const submit = useCallback(() => {
    Keyboard.dismiss();
    const eErr = validateEmail(email);
    const pErr = validateLoginPassword(password);
    setTouched({ email: true, password: true });
    if (eErr || pErr) {
      showToast({
        type: "error",
        title: "Please enter a valid email and password.",
      });
      return;
    }

    loginMutation.mutate(
      { email: email.trim(), password: password },
      {
        onSuccess: () => {
          router.replace("/(tabs)" as Href);
        },
        onError: (err) => {
          if (isApiError(err) && err.code === "EMAIL_NOT_VERIFIED") {
            showToast({
              type: "success",
              title: "Please verify your email",
            });
            router.push(
              `/(auth)/verify-otp?email=${encodeURIComponent(email.trim())}&password=${encodeURIComponent(password)}` as Href,
            );
            return;
          }
          showToast({
            type: "error",
            title: isApiError(err) ? err.message : "Login failed. Please try again.",
          });
        },
      },
    );
  }, [email, password, loginMutation]);

  const [socialBusy, setSocialBusy] = useState(false);
  const signInWith = useCallback(
    async (provider: "google" | "apple") => {
      if (socialBusy || socialLogin.isPending || loginMutation.isPending) return;
      setSocialBusy(true);
      try {
        const credential =
          provider === "google"
            ? await promptAgentGoogleIdToken()
            : await promptAppleIdToken();
        await socialLogin.mutateAsync({
          provider,
          idToken: credential.idToken,
          firstname: credential.firstname,
          lastname: credential.lastname,
        });
        router.replace("/(tabs)" as Href);
      } catch (err) {
        if (provider === "google") await signOutAgentSocialSession();
        if (isSocialSignInCancelled(err)) return;
        showToast({
          type: "error",
          title: isApiError(err)
            ? err.status === 404
              ? "Social sign-in is temporarily unavailable. Please sign in with email."
              : err.message
            : err instanceof Error
              ? err.message
              : "Sign-in failed. Please try again.",
        });
      } finally {
        setSocialBusy(false);
      }
    },
    [loginMutation.isPending, socialLogin, socialBusy],
  );

  return (
    <>
      <Stack.Screen options={{ title: "", headerBackTitle: "" }} />
      <KeyboardAvoidingView
        style={[styles.flex, { backgroundColor: colors.background }]}
        behavior={Platform.OS === "ios" ? "padding" : undefined}
      >
        <ScrollView
          contentContainerStyle={styles.content}
          keyboardShouldPersistTaps="handled"
        >
          <Text style={[styles.title, { color: colors.text }]}>Sign In</Text>
          <Text style={[styles.subtitle, { color: colors.text }]}>
            Please fill this form with your login credentials
          </Text>

          <View style={{ height: Math.round(height * 0.05) }} />

          <TextField
            placeholder="Email Address"
            value={email}
            onChangeText={setEmail}
            onBlur={() => setTouched((t) => ({ ...t, email: true }))}
            autoCapitalize="none"
            keyboardType="email-address"
            textContentType="emailAddress"
            returnKeyType="next"
            error={emailError ?? undefined}
          />
          <View style={{ height: 15 }} />
          <TextField
            placeholder="Password"
            value={password}
            onChangeText={setPassword}
            onBlur={() => setTouched((t) => ({ ...t, password: true }))}
            secureTextEntry={!showPassword}
            textContentType="password"
            returnKeyType="done"
            onSubmitEditing={submit}
            error={passwordError ?? undefined}
            suffix={
              <Pressable
                onPress={() => setShowPassword((v) => !v)}
                hitSlop={8}
                accessibilityRole="button"
                accessibilityLabel={showPassword ? "Hide password" : "Show password"}
              >
                <Ionicons
                  name={showPassword ? "eye-off-outline" : "eye-outline"}
                  size={22}
                  color={colors.muted}
                />
              </Pressable>
            }
          />

          <View style={{ height: 15 }} />

          <Pressable
            onPress={() => router.push("/(auth)/forgot-password" as Href)}
            hitSlop={8}
            accessibilityRole="link"
          >
            <Text style={[styles.link, { color: colors.primary }]}>
              Forgot Password
            </Text>
          </Pressable>

          <View style={{ height: Math.round(height * 0.08) }} />

          <Button
            label="Login"
            variant="dark"
            loading={loginMutation.isPending}
            disabled={socialBusy || socialLogin.isPending}
            onPress={submit}
          />

          <View style={{ height: 30 }} />

          <View style={styles.orRow}>
            <View style={[styles.line, { backgroundColor: colors.border }]} />
            <Text style={styles.orText}>Or</Text>
            <View style={[styles.line, { backgroundColor: colors.border }]} />
          </View>

          <View style={{ height: 25 }} />

          <SocialSignInButtons
            disabled={socialBusy || socialLogin.isPending || loginMutation.isPending}
            onGooglePress={() => void signInWith("google")}
            onApplePress={() => void signInWith("apple")}
          />

          <View style={{ height: 28 }} />

          <Text style={[styles.footer, { color: colors.text }]}>
            Don&apos;t have an account?{" "}
            <Text
              style={[styles.linkInline, { color: colors.primary }]}
              onPress={() => router.push("/(auth)/signup-as" as Href)}
            >
              Signup
            </Text>
          </Text>

          {isDev ? (
            <>
              <View style={{ height: 16 }} />
              <Button
                label="Continue as signed-in (dev)"
                variant="outline"
                onPress={() => {
                  forceDevLogin({
                    email: email || "agent@stayverse.com",
                    name: "Dev Agent",
                    role: "agent",
                    serviceType: "apartment",
                  });
                  router.replace("/(tabs)" as Href);
                }}
              />
            </>
          ) : null}
        </ScrollView>
      </KeyboardAvoidingView>
    </>
  );
}

const styles = StyleSheet.create({
  flex: { flex: 1 },
  content: {
    paddingHorizontal: spacing.md,
    paddingBottom: spacing.xl,
  },
  title: {
    fontSize: 26,
    lineHeight: 32,
    fontFamily: "NeueMontreal-Bold",
  },
  subtitle: {
    marginTop: 8,
    fontSize: 13,
    lineHeight: 18,
    fontFamily: "NeueMontreal-Regular",
  },
  link: {
    fontSize: 12,
    fontFamily: "NeueMontreal-Medium",
  },
  linkInline: {
    fontSize: 12,
    fontFamily: "NeueMontreal-Medium",
  },
  orRow: {
    flexDirection: "row",
    alignItems: "center",
    paddingHorizontal: 30,
    gap: 8,
  },
  line: { flex: 1, height: StyleSheet.hairlineWidth },
  orText: {
    fontSize: 15,
    color: "#9E9E9E",
    fontFamily: "NeueMontreal-Medium",
  },
  footer: {
    textAlign: "center",
    fontSize: 12,
    fontFamily: "NeueMontreal-Medium",
  },
});
