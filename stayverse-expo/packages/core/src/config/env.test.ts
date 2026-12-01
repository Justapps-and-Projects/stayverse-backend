import { afterEach, describe, expect, it, vi } from "vitest";
import Constants from "expo-constants";
import { getEnv, resetEnvCache, stayverseEnvSchema } from "./env";

const originalExtra = Constants.expoConfig!.extra;

afterEach(() => {
  Constants.expoConfig!.extra = originalExtra;
  vi.unstubAllEnvs();
  resetEnvCache();
});

describe("startup environment", () => {
  it.each(["http://api.example.com", "https://127.0.0.1", "https://10.0.2.2", "https://localhost", "https://user:password@api.example.com"])("rejects unsafe production endpoint %s", (url) => {
    expect(stayverseEnvSchema.safeParse({ APP_ENV: "production", API_BASE_URL: url }).success).toBe(false);
  });
  it("keeps safe defaults when no manifest or process values are supplied", () => {
    Constants.expoConfig!.extra = {};
    for (const key of ["APP_ENV", "EXPO_PUBLIC_APP_ENV", "EXPO_PUBLIC_APP_TARGET", "EXPO_PUBLIC_API_BASE_URL", "EXPO_PUBLIC_SOCKET_URL"]) {
      vi.stubEnv(key, undefined);
    }
    resetEnvCache();
    expect(getEnv()).toMatchObject({
      APP_ENV: "development", APP_TARGET: "user",
      API_BASE_URL: "https://stayverse-backend-v2.onrender.com",
      SOCKET_URL: "https://stayverse-backend-v2.onrender.com",
    });
  });

  it("gives the built manifest precedence and defaults sockets to its API", () => {
    vi.stubEnv("EXPO_PUBLIC_API_BASE_URL", "https://unused.example.com");
    Constants.expoConfig!.extra = { stayverse: {
      APP_ENV: "production", APP_TARGET: "agent", API_BASE_URL: "https://release.example.com",
    } };
    resetEnvCache();
    expect(getEnv()).toMatchObject({ APP_TARGET: "agent", SOCKET_URL: "https://release.example.com" });
  });
});
