const SequencerHook = {
  mounted() {
    this.audioContext = null;
    this.samples = {};
    this.isLoaded = false;
    
    this.initAudio();
    
    this.handleEvent("play_beat", ({beat}) => {
      this.playBeat(beat);
    });
    
    this.handleEvent("note_changed", ({track, beat, active}) => {
      const button = this.el.querySelector(`[data-track="${track}"][data-beat="${beat}"]`);
      if (button) {
        if (active) {
          button.classList.add("active-note");
        } else {
          button.classList.remove("active-note");
        }
      }
    });
  },
  
  async initAudio() {
    this.audioContext = new (window.AudioContext || window.webkitAudioContext)();
    
    const instruments = ['kick', 'snare', 'hihat', 'clap', 'crash', 'ride'];
    
    for (const instrument of instruments) {
      this.samples[instrument] = await this.createSynthSound(instrument);
    }
    
    this.isLoaded = true;
  },
  
  async createSynthSound(instrument) {
    const params = this.getSynthParams(instrument);
    return params;
  },
  
  getSynthParams(instrument) {
    const params = {
      kick: { freq: 60, decay: 0.5, type: 'sine', gain: 0.9 },
      snare: { freq: 200, decay: 0.2, type: 'triangle', gain: 0.5, noise: true },
      hihat: { freq: 800, decay: 0.1, type: 'square', gain: 0.3, noise: true },
      clap: { freq: 1500, decay: 0.05, type: 'square', gain: 0.4, noise: true },
      crash: { freq: 500, decay: 1.0, type: 'sawtooth', gain: 0.3, noise: true },
      ride: { freq: 600, decay: 0.8, type: 'triangle', gain: 0.4 }
    };
    
    return params[instrument] || params.kick;
  },
  
  playBeat(beat) {
    if (!this.isLoaded || !this.audioContext) return;
    
    // Resume audio context if suspended (for browser autoplay policies)
    if (this.audioContext.state === 'suspended') {
      this.audioContext.resume();
    }
    
    const buttons = this.el.querySelectorAll(`[data-beat="${beat}"]`);
    
    buttons.forEach(button => {
      // Check if button has active note based on data or class
      const noteKey = `${button.dataset.track}-${button.dataset.beat}`;
      const isActive = button.classList.contains("active-note") || 
                      button.querySelector('.opacity-100');
      
      if (isActive) {
        const instrument = button.dataset.instrument;
        this.playSynthSound(instrument);
        
        // Visual feedback
        button.classList.add("playing-beat");
        setTimeout(() => {
          button.classList.remove("playing-beat");
        }, 80);
      }
    });
  },
  
  playSynthSound(instrument) {
    const params = this.samples[instrument];
    if (!params) return;
    
    const now = this.audioContext.currentTime;
    
    const oscillator = this.audioContext.createOscillator();
    const gainNode = this.audioContext.createGain();
    
    oscillator.type = params.type;
    oscillator.frequency.setValueAtTime(params.freq, now);
    
    gainNode.gain.setValueAtTime(params.gain, now);
    gainNode.gain.exponentialRampToValueAtTime(0.01, now + params.decay);
    
    oscillator.connect(gainNode);
    
    if (params.noise) {
      const noiseNode = this.createNoise();
      const noiseGain = this.audioContext.createGain();
      noiseGain.gain.setValueAtTime(params.gain * 0.5, now);
      noiseGain.gain.exponentialRampToValueAtTime(0.01, now + params.decay * 0.5);
      noiseNode.connect(noiseGain);
      noiseGain.connect(this.audioContext.destination);
    }
    
    gainNode.connect(this.audioContext.destination);
    
    oscillator.start(now);
    oscillator.stop(now + params.decay);
  },
  
  createNoise() {
    const bufferSize = 2 * this.audioContext.sampleRate;
    const noiseBuffer = this.audioContext.createBuffer(1, bufferSize, this.audioContext.sampleRate);
    const output = noiseBuffer.getChannelData(0);
    
    for (let i = 0; i < bufferSize; i++) {
      output[i] = Math.random() * 2 - 1;
    }
    
    const whiteNoise = this.audioContext.createBufferSource();
    whiteNoise.buffer = noiseBuffer;
    whiteNoise.loop = true;
    whiteNoise.start(0);
    
    return whiteNoise;
  },
  
  destroyed() {
    if (this.audioContext) {
      this.audioContext.close();
    }
  }
};

export default SequencerHook;