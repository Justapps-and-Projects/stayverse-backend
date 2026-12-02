import { ConfigService } from '@nestjs/config';
import { PaystackService } from './paystack.service';
const mockInitialize = jest.fn();
jest.mock('paystack-sdk', () => ({ Paystack: jest.fn().mockImplementation(() => ({
  transaction: { initialize: (...args: any[]) => mockInitialize(...args) },
})) }));

describe('checkout callback configuration', () => {
  beforeEach(() => mockInitialize.mockResolvedValue({ status: true, data: { reference: 'synthetic' } }));
  it.each(['your_paystack_callback_url', '', 'http://insecure.example.invalid/callback'])(
    'does not forward invalid callback %s', async (callback) => {
      const service = new PaystackService({ get: (name: string) => name === 'paystack.secretKey' ? 'synthetic-not-a-secret' : callback } as unknown as ConfigService);
      await service.initializeTransaction({ email: 'test@example.invalid', amount: 100000 });
      expect(mockInitialize).toHaveBeenLastCalledWith({ email: 'test@example.invalid', amount: '100000' });
    });
  it('preserves a configured HTTPS callback', async () => {
    const service = new PaystackService({ get: (name: string) => name === 'paystack.secretKey' ? 'synthetic-not-a-secret' : 'https://example.invalid/callback' } as unknown as ConfigService);
    await service.initializeTransaction({ email: 'test@example.invalid', amount: 100000 });
    expect(mockInitialize).toHaveBeenLastCalledWith(expect.objectContaining({ callback_url: 'https://example.invalid/callback' }));
  });
});
