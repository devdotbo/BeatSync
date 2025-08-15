// Vue components for BeatSync
import type { ComponentOptions } from 'vue';

interface Particle {
  x: number;
  y: number;
  vx: number;
  vy: number;
  size: number;
  alpha: number;
}

interface BeatVisualizerProps {
  playing: boolean;
  currentBeat: number;
  tempo: number;
  pattern: any;
  activeNotes: Record<string, boolean>;
}

interface CircularBeatIndicatorProps {
  playing: boolean;
  currentBeat: number;
  tempo: number;
  activeBeats: number[];
}

declare global {
  interface Window {
    BeatVisualizerComponent: ComponentOptions;
    CircularBeatIndicatorComponent: ComponentOptions;
    Vue: any;
  }
}

export const BeatVisualizerComponent: ComponentOptions = {
  props: {
    playing: Boolean,
    currentBeat: Number,
    tempo: Number,
    pattern: Object,
    activeNotes: Object
  },
  template: `
    <div class="relative h-48 bg-black/20 rounded-xl overflow-hidden">
      <canvas ref="canvas" class="w-full h-full"></canvas>
      <div class="absolute inset-0 flex items-center justify-center">
        <div class="text-center">
          <div class="text-4xl font-bold text-white/80">
            {{ playing ? '▶' : '⏸' }}
          </div>
          <div class="text-sm text-white/60 mt-2">
            Beat {{ currentBeat + 1 }} | {{ tempo }} BPM
          </div>
        </div>
      </div>
    </div>
  `,
  mounted() {
    this.initCanvas();
    this.animate();
  },
  data() {
    return {
      ctx: null as CanvasRenderingContext2D | null,
      particles: [] as Particle[],
      animationId: null as number | null
    };
  },
  methods: {
    initCanvas() {
      const canvas = this.$refs.canvas as HTMLCanvasElement;
      if (!canvas) return;
      
      canvas.width = canvas.offsetWidth;
      canvas.height = canvas.offsetHeight;
      this.ctx = canvas.getContext('2d');
      
      // Initialize particles
      for (let i = 0; i < 50; i++) {
        this.particles.push({
          x: Math.random() * canvas.width,
          y: Math.random() * canvas.height,
          vx: (Math.random() - 0.5) * 2,
          vy: (Math.random() - 0.5) * 2,
          size: Math.random() * 3 + 1,
          alpha: Math.random()
        });
      }
    },
    animate() {
      if (!this.ctx) return;
      
      const canvas = this.$refs.canvas as HTMLCanvasElement;
      this.ctx.fillStyle = 'rgba(0, 0, 0, 0.1)';
      this.ctx.fillRect(0, 0, canvas.width, canvas.height);
      
      // Update and draw particles
      this.particles.forEach((p: Particle) => {
        p.x += p.vx;
        p.y += p.vy;
        
        if (p.x < 0 || p.x > canvas.width) p.vx *= -1;
        if (p.y < 0 || p.y > canvas.height) p.vy *= -1;
        
        if (this.playing) {
          p.alpha = Math.min(1, p.alpha + 0.02);
          p.size = Math.min(5, p.size + 0.05);
        } else {
          p.alpha = Math.max(0.1, p.alpha - 0.01);
          p.size = Math.max(1, p.size - 0.02);
        }
        
        if (this.ctx) {
          this.ctx.globalAlpha = p.alpha;
          this.ctx.fillStyle = `hsl(${280 + (this.currentBeat as number) * 10}, 70%, 60%)`;
          this.ctx.beginPath();
          this.ctx.arc(p.x, p.y, p.size, 0, Math.PI * 2);
          this.ctx.fill();
        }
      });
      
      this.animationId = requestAnimationFrame(() => this.animate());
    }
  },
  beforeUnmount() {
    if (this.animationId) {
      cancelAnimationFrame(this.animationId);
    }
  }
};

export const CircularBeatIndicatorComponent: ComponentOptions = {
  props: {
    playing: Boolean,
    currentBeat: Number,
    tempo: Number,
    activeBeats: Array
  },
  template: `
    <div class="relative w-48 h-48">
      <svg class="w-full h-full transform -rotate-90">
        <circle
          cx="96"
          cy="96"
          r="90"
          stroke="currentColor"
          stroke-width="2"
          fill="none"
          class="text-white/10"
        />
        <circle
          v-for="beat in 16"
          :key="beat"
          :cx="96 + 80 * Math.cos((beat - 1) * Math.PI * 2 / 16)"
          :cy="96 + 80 * Math.sin((beat - 1) * Math.PI * 2 / 16)"
          :r="beat - 1 === currentBeat ? 8 : 4"
          :fill="getBeatColor(beat - 1)"
          :opacity="beat - 1 === currentBeat ? 1 : 0.6"
          class="transition-all duration-100"
        />
      </svg>
      <div class="absolute inset-0 flex items-center justify-center">
        <div class="text-center">
          <div class="text-3xl font-bold text-white">
            {{ currentBeat + 1 }}
          </div>
          <div class="text-xs text-white/60">
            {{ playing ? 'Playing' : 'Stopped' }}
          </div>
        </div>
      </div>
    </div>
  `,
  methods: {
    getBeatColor(beat: number): string {
      if (beat === this.currentBeat) return '#10b981';
      const activeBeats = this.activeBeats as number[];
      if (activeBeats && activeBeats.includes && activeBeats.includes(beat)) return '#8b5cf6';
      return '#4b5563';
    }
  }
};

// Register components globally for window access
if (typeof window !== 'undefined') {
  window.BeatVisualizerComponent = BeatVisualizerComponent;
  window.CircularBeatIndicatorComponent = CircularBeatIndicatorComponent;
}