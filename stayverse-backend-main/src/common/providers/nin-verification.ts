import { BadRequestException } from '@nestjs/common';
import type { VerifyNinWithSelfieResponse } from '../interfaces/dojah.interface';

/** A successful lookup alone is not a successful selfie verification. */
export function verifiedNinProfile(
  response: VerifyNinWithSelfieResponse,
  input: { nin: string; firstName?: string; lastName?: string },
) {
  const record = response?.entity;
  if (record?.selfie_verification?.match !== true) {
    throw new BadRequestException('The NIN and selfie could not be verified');
  }
  const sameName = (actual: string, expected?: string) =>
    !expected || actual?.trim().toLowerCase() === expected.trim().toLowerCase();
  if (
    record.nin !== input.nin ||
    !record.first_name?.trim() || !record.last_name?.trim() ||
    !sameName(record.first_name, input.firstName) ||
    !sameName(record.last_name, input.lastName)
  ) {
    throw new BadRequestException('User input does not match NIN records');
  }
  return { firstname: record.first_name, lastname: record.last_name };
}
