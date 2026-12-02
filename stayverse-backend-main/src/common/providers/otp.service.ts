import { randomInt } from "node:crypto";
import { Injectable, Logger } from "@nestjs/common";
import { EmailService } from "./email.service";
import { otpEmailTemplate } from "./template/otp-email.template";
import { welcomeEmailTemplate } from './template/welcome-email.template'
import { EmailType } from "../constants/enum";
import { ConfigService } from "@nestjs/config";

interface EmailResponse {
    status: boolean;
    otp?: string;
    emailDelivered?: boolean;
}

@Injectable()
export class OtpService {
    private readonly logger = new Logger(OtpService.name);

    constructor(private readonly emailService: EmailService, private configService: ConfigService) { }

    private deliveryFailed(): EmailResponse {
        this.logger.warn('Email delivery failed; verification cannot proceed.');
        return { status: false, emailDelivered: false };
    }

    // Accept the established boolean mailer and the newer explicit transport result.
    // A logged or skipped message is never a delivered verification code.
    private wasDelivered(result: unknown): boolean {
        return result === true || (
            typeof result === 'object' && result !== null &&
            'success' in result && result.success === true &&
            'delivered' in result && result.delivered === true
        );
    }

    async sendEmailMessage(email: string, name: string, type: EmailType): Promise<EmailResponse> {
        let subject: string;
        let message: string;
        let otp: string | undefined = undefined;
        const baseurl = this.configService.get<string>('app.base_url');
        if (type === EmailType.EMAIL_VERIFICATION) {
            otp = randomInt(100000, 1000000).toString();
            subject = "Email Confirmation";
            message = otpEmailTemplate(name, otp, 'verification', baseurl);
        } else if (type === EmailType.RESET_PASSWORD) {
            otp = randomInt(100000, 1000000).toString();
            subject = "Password Reset OTP";
            message = otpEmailTemplate(name, otp, 'reset', baseurl);
        } else {
            subject = "Welcome to Our Platform";
            message = welcomeEmailTemplate(name);
        }

        try {
            const result = await this.emailService.sendEmail(email, subject, message);
            if (!this.wasDelivered(result)) {
                return this.deliveryFailed();
            }
            return {
                status: true,
                otp,
                emailDelivered: true,
            };
        } catch {
            return this.deliveryFailed();
        }
    }
}
