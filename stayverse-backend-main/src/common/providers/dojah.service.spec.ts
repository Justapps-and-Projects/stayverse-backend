import axios from 'axios';
import { ConfigService } from '@nestjs/config';
import { Logger } from '@nestjs/common';
import { DojahService } from './dojah.service';

jest.mock('axios');

describe('Dojah verification transport', () => {
  const post = jest.fn();
  const create = axios.create as jest.Mock;
  const makeService = (values: Record<string, string> = {}) => new DojahService(new ConfigService({
    dojah: { apiKey: 'test-app-id', secretKey: 'test-server-secret', ...values },
  }));

  beforeEach(() => {
    jest.clearAllMocks();
    create.mockReturnValue({ post });
    jest.spyOn(Logger.prototype, 'error').mockImplementation(() => undefined);
    jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
  });
  afterEach(() => jest.restoreAllMocks());

  it('uses server-side headers and a bounded timeout', () => {
    makeService();
    expect(create).toHaveBeenCalledWith(expect.objectContaining({
      baseURL: 'https://api.dojah.io', timeout: 30000,
      headers: expect.objectContaining({ AppId: 'test-app-id', Authorization: 'test-server-secret' }),
    }));
  });

  it.each([
    { apiKey: '', secretKey: '' },
    { apiKey: 'your_dojah_app_id', secretKey: 'your_dojah_secret_key' },
  ])('rejects missing or placeholder credentials without contacting Dojah', async (config) => {
    await expect(makeService(config).verifyNinWithSelfie('synthetic-nin', 'aGVsbG8='))
      .rejects.toMatchObject({ status: 503 });
    expect(create).not.toHaveBeenCalled();
  });

  it.each(['data:image/jpeg;base64,aGVsbG8=', 'aGVsbG8='])('sends raw base64 for either client selfie format', async (selfie) => {
    const result = { entity: { selfie_verification: { match: true } } };
    post.mockResolvedValueOnce({ data: result });
    await expect(makeService().verifyNinWithSelfie('synthetic-nin', selfie)).resolves.toBe(result);
    expect(post).toHaveBeenCalledWith('/api/v1/kyc/nin/verify', {
      nin: 'synthetic-nin', selfie_image: 'aGVsbG8=',
    });
  });

  it.each([401, 402, 429, 500, undefined])('reports provider failure %s without blaming the NIN or logging payloads', async (status) => {
    post.mockRejectedValueOnce({ response: status ? { status, data: { error: 'sensitive-payload' } } : undefined });
    await expect(makeService().verifyNinWithSelfie('synthetic-nin', 'aGVsbG8='))
      .rejects.toMatchObject({ status: 503 });
    expect(JSON.stringify((Logger.prototype.error as jest.Mock).mock.calls)).not.toContain('sensitive-payload');
  });

  it('reports a malformed verification request as a correctable client error', async () => {
    post.mockRejectedValueOnce({ response: { status: 400 } });
    await expect(makeService().verifyNinWithSelfie('synthetic-nin', 'aGVsbG8='))
      .rejects.toMatchObject({ status: 400 });
  });
});
