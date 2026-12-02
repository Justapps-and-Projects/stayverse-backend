import { Platform } from 'react-native';
import { getApp } from '@react-native-firebase/app';
import { GoogleAuthProvider, signInWithCredential, signOut } from '@react-native-firebase/auth';
import { GoogleSignin } from '@react-native-google-signin/google-signin';
import { getEnv } from '@stayverse/core';
import { promptAgentGoogleIdToken, signOutAgentSocialSession } from '../src/auth/googleSignIn';

jest.mock('@stayverse/core', () => ({
  getEnv: jest.fn(() => ({ GOOGLE_IOS_CLIENT_ID: 'agent-ios.apps.googleusercontent.com' })),
  SocialSignInCancelled: class extends Error { code = 'SOCIAL_CANCELLED'; },
}));
jest.mock('@react-native-firebase/app', () => ({ getApp: jest.fn(() => ({ options: { projectId: 'stayverse-82fdd' } })) }));
jest.mock('@react-native-firebase/auth', () => ({
  getAuth: jest.fn(() => ({ name: 'auth' })),
  GoogleAuthProvider: { credential: jest.fn(token => ({ providerId: 'google.com', token })) },
  signInWithCredential: jest.fn(async () => ({ user: { uid: 'firebase-user' } })),
  signOut: jest.fn(async () => undefined),
}));
jest.mock('@react-native-google-signin/google-signin', () => ({
  GoogleSignin: {
    configure: jest.fn(), hasPlayServices: jest.fn(async () => true),
    signIn: jest.fn(async () => ({ type: 'success', data: { idToken: 'test-google-token' } })),
    signOut: jest.fn(async () => undefined),
  }, statusCodes: { SIGN_IN_CANCELLED: 'cancelled' },
}));

beforeEach(() => {
  jest.clearAllMocks();
  Object.defineProperty(Platform, 'OS', { value: 'ios', configurable: true });
});
it('uses the Agent iOS client and signs the Google credential into Firebase', async () => {
  await expect(promptAgentGoogleIdToken()).resolves.toEqual({ idToken: 'test-google-token' });
  expect(GoogleSignin.configure).toHaveBeenCalledWith(expect.objectContaining({ iosClientId: 'agent-ios.apps.googleusercontent.com' }));
  expect(GoogleAuthProvider.credential).toHaveBeenCalledWith('test-google-token');
  expect(signInWithCredential).toHaveBeenCalledWith({ name: 'auth' }, { providerId: 'google.com', token: 'test-google-token' });
  expect(GoogleSignin.hasPlayServices).not.toHaveBeenCalled();
});
it('checks Play Services on Android and still exchanges the credential', async () => {
  Object.defineProperty(Platform, 'OS', { value: 'android', configurable: true });
  await promptAgentGoogleIdToken();
  expect(GoogleSignin.hasPlayServices).toHaveBeenCalled();
  expect(signInWithCredential).toHaveBeenCalledTimes(1);
});
it('does not authenticate Firebase after cancellation or missing tokens', async () => {
  (GoogleSignin.signIn as jest.Mock).mockResolvedValueOnce({ type: 'cancelled' });
  await expect(promptAgentGoogleIdToken()).rejects.toMatchObject({ code: 'SOCIAL_CANCELLED' });
  (GoogleSignin.signIn as jest.Mock).mockResolvedValueOnce({ type: 'success', data: {} });
  await expect(promptAgentGoogleIdToken()).rejects.toThrow('token');
  expect(signInWithCredential).not.toHaveBeenCalled();
});
it('rejects missing iOS config and the wrong Firebase project', async () => {
  (getEnv as jest.Mock).mockReturnValueOnce({ GOOGLE_IOS_CLIENT_ID: '' });
  await expect(promptAgentGoogleIdToken()).rejects.toThrow('not available');
  (getApp as jest.Mock).mockReturnValueOnce({ options: { projectId: 'wrong-project' } });
  await expect(promptAgentGoogleIdToken()).rejects.toThrow('configuration');
  expect(GoogleSignin.signIn).not.toHaveBeenCalled();
});
it('propagates Firebase rejection rather than reporting Google success', async () => {
  (signInWithCredential as jest.Mock).mockRejectedValueOnce(new Error('Firebase rejected credential'));
  await expect(promptAgentGoogleIdToken()).rejects.toThrow('Firebase rejected credential');
});
it('clears Google and Firebase sessions together', async () => {
  await signOutAgentSocialSession();
  expect(signOut).toHaveBeenCalled();
  expect(GoogleSignin.signOut).toHaveBeenCalled();
});
