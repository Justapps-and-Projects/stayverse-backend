import axios, { AxiosInstance } from "axios";
import { BadRequestException, Injectable, Logger, ServiceUnavailableException } from "@nestjs/common";
import { ConfigService } from "@nestjs/config";
import { VerifyNinWithSelfieResponse } from "../interfaces/dojah.interface";

@Injectable()
export class DojahService {
  private readonly httpClient: AxiosInstance;
  private readonly logger: Logger;
  private readonly isConfigured: boolean;

  constructor(private readonly configService: ConfigService) {
    const secretKey = this.configService.get<string>('dojah.secretKey')?.trim();
    const appId = this.configService.get<string>('dojah.apiKey')?.trim();
    const baseUrl = this.configService.get<string>('dojah.baseUrl') || 'https://api.dojah.io';
    this.logger = new Logger(DojahService.name);

    if (!secretKey || !appId || secretKey.startsWith('your_') || appId.startsWith('your_')) {
      this.isConfigured = false;
      this.logger.warn('DOJAH not configured. KYC verification will be unavailable until keys are set.');
      return;
    }

    this.isConfigured = true;
    this.httpClient = axios.create({
      baseURL: baseUrl,
      timeout: 30000,
      headers: {
        'Authorization': secretKey,
        'AppId': appId,
        'Content-Type': 'application/json',
      },
    });
  }
  async verifyNinWithSelfie(nin: string, selfie: string) {
    if (!this.isConfigured || !this.httpClient) {
      throw new ServiceUnavailableException('Identity verification is not configured. Please contact support.');
    }
    const selfieImage = selfie?.replace(/^data:image\/[a-z0-9.+-]+;base64,/i, '');
    if (!selfieImage) throw new BadRequestException('Selfie is required');
    try {
      const response = await this.httpClient.post('/api/v1/kyc/nin/verify', {
        nin,
        selfie_image: selfieImage,
      });

      return response.data as VerifyNinWithSelfieResponse;
    } catch (error: any) {
      const status = error?.response?.status;
      // Provider responses and Axios errors can contain identity data or credentials.
      this.logger.error(`Dojah verification request failed (status: ${status ?? 'unavailable'})`);
      if (status === 400 || status === 404 || status === 422) {
        throw new BadRequestException('Unable to verify these identity details. Please check your NIN and selfie.');
      }
      throw new ServiceUnavailableException('Identity verification is temporarily unavailable. Please try again later.');
    }
  }

}
