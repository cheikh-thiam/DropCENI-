import "server-only";

export type ScriptRequest = {
  productName: string;
  productDescription: string;
  language: "fr";
  durationSeconds: 30;
};

export type VideoJob = { provider: string; reference: string };
export type VideoStatus = { state: "queued" | "processing" | "completed" | "failed"; videoUrl?: string };

export interface AIAdProvider {
  generateScript(request: ScriptRequest): Promise<string>;
  generateVideo(request: { script: string; imageUrls: string[] }): Promise<VideoJob>;
  getGenerationStatus(job: VideoJob): Promise<VideoStatus>;
  downloadVideo(job: VideoJob): Promise<Uint8Array>;
}

export class UnconfiguredAIAdProvider implements AIAdProvider {
  private unavailable(): never {
    throw new Error("Aucun fournisseur IA vidéo n’est configuré.");
  }

  async generateScript(): Promise<string> {
    return this.unavailable();
  }
  async generateVideo(): Promise<VideoJob> {
    return this.unavailable();
  }
  async getGenerationStatus(): Promise<VideoStatus> {
    return this.unavailable();
  }
  async downloadVideo(): Promise<Uint8Array> {
    return this.unavailable();
  }
}

export function getAIAdProvider(): AIAdProvider {
  if (process.env.AI_VIDEO_PROVIDER) {
    throw new Error(`Le fournisseur "${process.env.AI_VIDEO_PROVIDER}" n’a pas d’adaptateur installé.`);
  }
  return new UnconfiguredAIAdProvider();
}
