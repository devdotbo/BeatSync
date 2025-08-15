interface SynthParams {
  freq: number;
  decay: number;
  type: OscillatorType;
  gain: number;
  noise?: boolean;
}

interface SequencerHook {
  el: HTMLElement;
  audioContext: AudioContext | null;
  masterGain: GainNode | null;
  samples: Record<string, SynthParams>;
  isLoaded: boolean;
  volume: number;
  handleEvent: (event: string, callback: (data: any) => void) => void;
}

const SequencerHook: any = {
  mounted(this: SequencerHook) {
    this.audioContext = null;
    this.masterGain = null;
    this.samples = {};
    this.isLoaded = false;
    this.volume = 50; // Default volume
    
    this.initAudio();
    
    this.handleEvent("play_beat", ({beat, volume}: {beat: number, volume?: number}) => {
      if (volume !== undefined) {
        this.setVolume(volume);
      }
      this.playBeat(beat);
    });
    
    this.handleEvent("volume_changed", ({volume}: {volume: number}) => {
      this.setVolume(volume);
    });
    
    this.handleEvent("note_changed", ({track, beat, active}: {track: number, beat: number, active: boolean}) => {
      const button = this.el.querySelector(`[data-track="${track}"][data-beat="${beat}"]`) as HTMLElement | null;
      if (button) {
        if (active) {
          button.classList.add("active-note");
        } else {
          button.classList.remove("active-note");
        }
      }
    });
  },
  
  async initAudio(this: SequencerHook): Promise<void> {
    this.audioContext = new (window.AudioContext || (window as any).webkitAudioContext)();
    
    // Create master gain node for volume control
    this.masterGain = this.audioContext.createGain();
    this.masterGain.gain.value = this.volume / 100;
    this.masterGain.connect(this.audioContext.destination);
    
    const instruments: string[] = ['kick', 'snare', 'hihat', 'clap', 'crash', 'ride'];
    
    for (const instrument of instruments) {
      this.samples[instrument] = await this.createSynthSound(instrument);
    }
    
    this.isLoaded = true;
  },
  
  setVolume(this: SequencerHook, volume: number): void {
    this.volume = volume;
    if (this.masterGain) {
      this.masterGain.gain.value = volume / 100;
    }
  },
  
  async createSynthSound(this: SequencerHook, instrument: string): Promise<SynthParams> {
    const params = this.getSynthParams(instrument);
    return params;
  },
  
  getSynthParams(this: SequencerHook, instrument: string): SynthParams {
    const params: Record<string, SynthParams> = {
      kick: { freq: 60, decay: 0.5, type: 'sine', gain: 0.9 },
      snare: { freq: 200, decay: 0.2, type: 'triangle', gain: 0.5, noise: true },
      hihat: { freq: 800, decay: 0.1, type: 'square', gain: 0.3, noise: true },
      clap: { freq: 1500, decay: 0.05, type: 'square', gain: 0.4, noise: true },
      crash: { freq: 500, decay: 1.0, type: 'sawtooth', gain: 0.3, noise: true },
      ride: { freq: 600, decay: 0.8, type: 'triangle', gain: 0.4 }
    };
    
    return params[instrument] || params.kick;
  },
  
  playBeat(this: SequencerHook, beat: number): void {
    if (!this.isLoaded || !this.audioContext) return;
    
    // Resume audio context if suspended (for browser autoplay policies)
    if (this.audioContext.state === 'suspended') {
      this.audioContext.resume();
    }
    
    const buttons = this.el.querySelectorAll<HTMLElement>(`[data-beat="${beat}"]`);
    
    buttons.forEach((button: HTMLElement) => {
      // Check if button has active note based on data or class
      const isActive = button.classList.contains("active-note") || 
                      button.querySelector('.opacity-100');
      
      if (isActive) {
        const instrument = button.dataset.instrument;
        if (instrument) {
          this.playSynthSound(instrument);
        }
        
        // Visual feedback
        button.classList.add("playing-beat");
        setTimeout(() => {
          button.classList.remove("playing-beat");
        }, 80);
      }
    });
  },
  
  playSynthSound(this: SequencerHook, instrument: string): void {
    const params = this.samples[instrument];
    if (!params || !this.audioContext || !this.masterGain) return;
    
    const now = this.audioContext.currentTime;
    
    const oscillator = this.audioContext.createOscillator();
    const gainNode = this.audioContext.createGain();
    
    oscillator.type = params.type;
    oscillator.frequency.setValueAtTime(params.freq, now);
    
    gainNode.gain.setValueAtTime(params.gain, now);
    gainNode.gain.exponentialRampToValueAtTime(0.01, now + params.decay);
    
    oscillator.connect(gainNode);
    gainNode.connect(this.masterGain); // Connect to master gain instead of destination
    
    if (params.noise) {
      const noiseNode = this.createNoise(now + params.decay * 0.5); // Pass stop time
      const noiseGain = this.audioContext.createGain();
      noiseGain.gain.setValueAtTime(params.gain * 0.5, now);
      noiseGain.gain.exponentialRampToValueAtTime(0.01, now + params.decay * 0.5);
      noiseNode.connect(noiseGain);
      noiseGain.connect(this.masterGain); // Connect to master gain
    }
    
    oscillator.start(now);
    oscillator.stop(now + params.decay);
  },
  
  createNoise(this: SequencerHook, stopTime: number): AudioBufferSourceNode {
    if (!this.audioContext) throw new Error("Audio context not initialized");
    
    const bufferSize = this.audioContext.sampleRate * 0.1; // Short buffer for percussive noise
    const noiseBuffer = this.audioContext.createBuffer(1, bufferSize, this.audioContext.sampleRate);
    const output = noiseBuffer.getChannelData(0);
    
    for (let i = 0; i < bufferSize; i++) {
      output[i] = Math.random() * 2 - 1;
    }
    
    const whiteNoise = this.audioContext.createBufferSource();
    whiteNoise.buffer = noiseBuffer;
    whiteNoise.loop = true; // Loop for the duration
    whiteNoise.start(0);
    whiteNoise.stop(stopTime); // Schedule stop time
    
    return whiteNoise;
  },
  
  destroyed(this: SequencerHook): void {
    if (this.audioContext) {
      this.audioContext.close();
    }
  }
};

export default SequencerHook;