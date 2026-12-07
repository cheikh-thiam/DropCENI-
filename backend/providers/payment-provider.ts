export type PaymentProviderName = "wave" | "orange_money";

export type PaymentRequest = {
  reference: string;
  amountXof: number;
  returnUrl: string;
  customerPhone?: string;
};

export type PaymentSession = {
  providerReference: string;
  redirectUrl: string;
};

export interface PaymentProvider {
  createPayment(request: PaymentRequest): Promise<PaymentSession>;
  verifyWebhook(rawBody: Uint8Array, signature: string): Promise<{
    reference: string;
    status: "succeeded" | "failed";
  }>;
}

export class UnconfiguredPaymentProvider implements PaymentProvider {
  constructor(private readonly name: PaymentProviderName) {}

  async createPayment(_request: PaymentRequest): Promise<PaymentSession> {
    throw new Error(`Le paiement ${this.name} n’est pas configuré avec les identifiants officiels.`);
  }

  async verifyWebhook(_rawBody: Uint8Array, _signature: string) {
    throw new Error(`La vérification du webhook ${this.name} n’est pas configurée.`);
  }
}
