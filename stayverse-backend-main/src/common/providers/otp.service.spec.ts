import { ConfigService } from '@nestjs/config';
import { EmailType } from '../constants/enum';
import { EmailService } from './email.service';
import { OtpService } from './otp.service';

describe('OTP delivery gate (synthetic mail transport)', () => {
  const sendEmail = jest.fn();
  const service = new OtpService(
    { sendEmail } as unknown as EmailService,
    { get: () => 'https://example.invalid' } as unknown as ConfigService,
  );
  beforeEach(() => sendEmail.mockReset());

  it.each([false, undefined, { success: true, delivered: false }, { success: false, delivered: true }])(
    'does not release a code when delivery is unconfirmed: %p', async (result) => {
      sendEmail.mockResolvedValue(result);
      expect(await service.sendEmailMessage('test@example.invalid', 'Test', EmailType.EMAIL_VERIFICATION))
        .toEqual({ status: false, emailDelivered: false });
    },
  );
  it('fails closed when the provider throws', async () => {
    sendEmail.mockRejectedValue(new Error('synthetic provider failure'));
    expect(await service.sendEmailMessage('test@example.invalid', 'Test', EmailType.RESET_PASSWORD))
      .toEqual({ status: false, emailDelivered: false });
  });
  it.each([true, { success: true, delivered: true }])('accepts confirmed transport delivery: %p', async (result) => {
    sendEmail.mockResolvedValue(result);
    const response = await service.sendEmailMessage('test@example.invalid', 'Test', EmailType.RESET_PASSWORD);
    expect(response).toEqual({ status: true, emailDelivered: true, otp: expect.stringMatching(/^\d{6}$/) });
    expect(sendEmail).toHaveBeenCalledTimes(1);
  });
});
