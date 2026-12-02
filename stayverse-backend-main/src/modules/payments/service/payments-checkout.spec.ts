import { PaymentsService } from './payments.service';

describe('wallet checkout initialization (no live provider calls)', () => {
  const initializeTransaction = jest.fn();
  const createCustomer = jest.fn();
  const create = jest.fn();
  const findById = jest.fn();
  const service = new PaymentsService(
    { initializeTransaction, createCustomer } as any,
    { findOne: jest.fn().mockResolvedValue(null), create } as any,
    {} as any, { findById } as any, {} as any, {} as any, {} as any, {} as any,
  );
  beforeEach(() => {
    jest.clearAllMocks();
    findById.mockResolvedValue({ email: ' TEST@example.invalid ', save: jest.fn() });
    initializeTransaction.mockResolvedValue({ reference: 'synthetic-ref', authorization_url: 'https://checkout.paystack.com/synthetic' });
  });
  it('starts checkout for a new customer without a separate customer API request', async () => {
    await service.fundWallet('507f1f77bcf86cd799439011', 1500.25);
    expect(initializeTransaction).toHaveBeenCalledWith({ email: 'test@example.invalid', amount: 150025 });
    expect(createCustomer).not.toHaveBeenCalled();
    expect(create).toHaveBeenCalledWith(expect.objectContaining({ amount: 1500.25, status: 'pending' }));
  });
  it('does not forward a stale customer code from another Paystack integration', async () => {
    findById.mockResolvedValue({ email: 'test@example.invalid', customerCode: 'old-integration-customer' });
    await service.fundWallet('507f1f77bcf86cd799439011', 1000);
    expect(initializeTransaction).toHaveBeenCalledWith({ email: 'test@example.invalid', amount: 100000 });
  });
  it.each([0, -1, NaN, Infinity, 10.001])('rejects invalid money %s before a provider request', async (amount) => {
    await expect(service.fundWallet('507f1f77bcf86cd799439011', amount)).rejects.toThrow();
    expect(initializeTransaction).not.toHaveBeenCalled();
  });
  it('does not create a pending ledger record when checkout fails', async () => {
    initializeTransaction.mockRejectedValue(new Error('synthetic provider failure'));
    await expect(service.fundWallet('507f1f77bcf86cd799439011', 1000)).rejects.toThrow();
    expect(create).not.toHaveBeenCalled();
  });
  it('rejects incomplete checkout responses', async () => {
    initializeTransaction.mockResolvedValue({ reference: 'synthetic-ref' });
    await expect(service.fundWallet('507f1f77bcf86cd799439011', 1000)).rejects.toThrow('checkout is unavailable');
    expect(create).not.toHaveBeenCalled();
  });
});
