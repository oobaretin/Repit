
import { MALA_MP3_BASE64 } from '../constants/malaAudioData';
import { SoundOption } from '../types';

type ScheduledNode = AudioScheduledSourceNode;

class AudioService {
  private audioCtx: AudioContext | null = null;
  private isInitialized = false;
  private masterGain: GainNode | null = null;
  private activeNodes: ScheduledNode[] = [];
  private malaBuffer: AudioBuffer | null = null;
  private malaDecodePromise: Promise<AudioBuffer | null> | null = null;

  public initialize() {
    if (this.isInitialized) return;
    try {
      this.audioCtx = new (window.AudioContext || (window as typeof window & { webkitAudioContext?: typeof AudioContext }).webkitAudioContext!)();
      this.isInitialized = true;
    } catch (e) {
      console.error('Web Audio API is not supported in this browser', e);
    }
  }

  /** Resume AudioContext — must run during (or right after) a user gesture on iOS. */
  public async unlock(): Promise<void> {
    this.initialize();
    if (!this.audioCtx) return;
    await this.resumeContext();
    void this.decodeMalaBuffer();
  }

  private decodeBase64(base64: string): ArrayBuffer {
    const binary = atob(base64);
    const bytes = new Uint8Array(binary.length);
    for (let i = 0; i < binary.length; i += 1) {
      bytes[i] = binary.charCodeAt(i);
    }
    return bytes.buffer;
  }

  private async decodeMalaBuffer(): Promise<AudioBuffer | null> {
    if (this.malaBuffer) return this.malaBuffer;
    if (!this.malaDecodePromise) {
      this.malaDecodePromise = (async () => {
        if (!this.audioCtx) return null;
        try {
          await this.resumeContext();
          const copy = this.decodeBase64(MALA_MP3_BASE64).slice(0);
          this.malaBuffer = await this.audioCtx.decodeAudioData(copy);
          return this.malaBuffer;
        } catch (e) {
          console.error('Failed to decode embedded Mala audio', e);
          return null;
        }
      })();
    }
    return this.malaDecodePromise;
  }

  private async resumeContext() {
    if (this.audioCtx?.state === 'suspended') {
      await this.audioCtx.resume();
    }
  }

  private getOutput(): GainNode | null {
    if (!this.audioCtx) return null;
    if (!this.masterGain) {
      this.masterGain = this.audioCtx.createGain();
      this.masterGain.gain.value = 0.9;
      this.masterGain.connect(this.audioCtx.destination);
    }
    return this.masterGain;
  }

  private clearActive() {
    for (const node of this.activeNodes) {
      try {
        node.stop();
      } catch {
        /* already stopped */
      }
    }
    this.activeNodes = [];
  }

  private track(node: ScheduledNode) {
    this.activeNodes.push(node);
  }

  private playSampleFromBuffer(buffer: AudioBuffer) {
    const output = this.getOutput();
    if (!output) return;
    const source = this.audioCtx!.createBufferSource();
    source.buffer = buffer;
    source.connect(output);
    source.start(0);
    this.track(source);
  }

  private async playMala() {
    const buffer = await this.decodeMalaBuffer();
    if (buffer) this.playSampleFromBuffer(buffer);
  }

  public async playSound(sound: SoundOption): Promise<void> {
    this.initialize();
    if (!this.isInitialized || !this.audioCtx || sound !== SoundOption.Mala) return;

    if (this.audioCtx.state === 'suspended') {
      await this.unlock();
    } else {
      void this.decodeMalaBuffer();
    }
    this.clearActive();
    await this.playMala();
  }
}

export const audioService = new AudioService();