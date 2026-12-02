import { verifiedNinProfile } from './nin-verification';
import type { VerifyNinWithSelfieResponse } from '../interfaces/dojah.interface';

const input = { nin: '00000000000' }; // Synthetic fixture; never sent to a provider.
const response = (changes = {}): VerifyNinWithSelfieResponse => ({ entity: {
  nin: input.nin, first_name: 'TEST', last_name: 'PERSON', middle_name: '',
  gender: '', image: '', phone_number: '', date_of_birth: '',
  selfie_verification: { match: true, confidence_value: 99 }, ...changes,
} });

describe('NIN/selfie verification gate', () => {
  it.each([false, undefined, null, 'true', 1])('rejects an unconfirmed selfie match: %s', (match) => {
    expect(() => verifiedNinProfile(response({ selfie_verification: { match } }), input)).toThrow();
  });
  it('rejects a lookup with no selfie verification result', () => {
    expect(() => verifiedNinProfile(response({ selfie_verification: undefined }), input)).toThrow();
  });
  it('rejects missing or mismatched identity records', () => {
    expect(() => verifiedNinProfile(undefined as any, input)).toThrow();
    expect(() => verifiedNinProfile(response({ nin: '11111111111' }), input)).toThrow();
    expect(() => verifiedNinProfile(response({ first_name: '' }), input)).toThrow();
  });
  it('keeps name checks and returns the actual User schema field names', () => {
    expect(verifiedNinProfile(response(), { ...input, firstName: ' test ', lastName: 'person' }))
      .toEqual({ firstname: 'TEST', lastname: 'PERSON' });
    expect(() => verifiedNinProfile(response(), { ...input, firstName: 'DIFFERENT' })).toThrow();
  });
});
