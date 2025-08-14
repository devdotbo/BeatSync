<template>
  <div class="beat-visualizer" ref="visualizerRef">
    <canvas ref="canvasRef" :width="width" :height="height"></canvas>
    <div class="visualizer-stats">
      <span class="stat-item">{{ currentBPM }} BPM</span>
      <span class="stat-item">Beat {{ currentBeat + 1 }}/16</span>
      <span class="stat-item">{{ playing ? 'Playing' : 'Stopped' }}</span>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted, watch, computed } from 'vue'

interface Props {
  playing?: boolean
  currentBeat?: number
  tempo?: number
  pattern?: any
  activeNotes?: Record<string, boolean>
}

const props = withDefaults(defineProps<Props>(), {
  playing: false,
  currentBeat: 0,
  tempo: 120,
  activeNotes: () => ({})
})

const canvasRef = ref<HTMLCanvasElement>()
const visualizerRef = ref<HTMLDivElement>()
const width = ref(800)
const height = ref(200)
const animationId = ref<number>()

// Visual state
const particles = ref<Array<{
  x: number
  y: number
  vx: number
  vy: number
  size: number
  color: string
  life: number
  instrument: string
}>>([])

const waveformData = ref<number[]>(new Array(64).fill(0))
const beatPulse = ref(0)

const instrumentColors: Record<string, string> = {
  kick: '#ef4444',
  snare: '#f59e0b',
  hihat: '#84cc16',
  clap: '#06b6d4',
  crash: '#8b5cf6',
  ride: '#ec4899'
}

const currentBPM = computed(() => props.tempo)

// Create particles when a beat is played
watch(() => props.currentBeat, (newBeat, oldBeat) => {
  if (props.playing && newBeat !== oldBeat) {
    beatPulse.value = 1.0
    
    // Check which instruments are active at this beat
    Object.keys(props.activeNotes).forEach(key => {
      if (props.activeNotes[key]) {
        const [, instrument] = key.split('-')
        createBeatParticles(instrument)
      }
    })
    
    // Generate random waveform data for visual effect
    for (let i = 0; i < waveformData.value.length; i++) {
      waveformData.value[i] = Math.random() * 0.5 + 0.5
    }
  }
})

function createBeatParticles(instrument: string) {
  const color = instrumentColors[instrument] || '#ffffff'
  const centerX = width.value / 2
  const centerY = height.value / 2
  
  // Create multiple particles for each beat
  for (let i = 0; i < 10; i++) {
    const angle = (Math.PI * 2 * i) / 10 + Math.random() * 0.5
    const speed = 2 + Math.random() * 3
    
    particles.value.push({
      x: centerX,
      y: centerY,
      vx: Math.cos(angle) * speed,
      vy: Math.sin(angle) * speed,
      size: 3 + Math.random() * 4,
      color: color,
      life: 1.0,
      instrument: instrument
    })
  }
}

function animate() {
  const canvas = canvasRef.value
  if (!canvas) return
  
  const ctx = canvas.getContext('2d')
  if (!ctx) return
  
  // Clear canvas with fade effect
  ctx.fillStyle = 'rgba(17, 24, 39, 0.1)'
  ctx.fillRect(0, 0, width.value, height.value)
  
  // Draw waveform
  if (props.playing) {
    ctx.strokeStyle = `rgba(168, 85, 247, ${beatPulse.value * 0.5})`
    ctx.lineWidth = 2
    ctx.beginPath()
    
    const waveStep = width.value / waveformData.value.length
    for (let i = 0; i < waveformData.value.length; i++) {
      const x = i * waveStep
      const y = height.value / 2 + (waveformData.value[i] - 0.5) * height.value * 0.3 * beatPulse.value
      
      if (i === 0) {
        ctx.moveTo(x, y)
      } else {
        ctx.lineTo(x, y)
      }
    }
    ctx.stroke()
    
    // Decay waveform
    for (let i = 0; i < waveformData.value.length; i++) {
      waveformData.value[i] = waveformData.value[i] * 0.95 + 0.5 * 0.05
    }
  }
  
  // Draw beat indicator
  if (props.playing) {
    const beatX = (props.currentBeat / 16) * width.value
    ctx.fillStyle = `rgba(168, 85, 247, ${beatPulse.value})`
    ctx.fillRect(beatX - 2, 0, 4, height.value)
  }
  
  // Update and draw particles
  particles.value = particles.value.filter(particle => {
    // Update position
    particle.x += particle.vx
    particle.y += particle.vy
    particle.vy += 0.1 // gravity
    particle.life -= 0.02
    
    // Draw particle
    ctx.globalAlpha = particle.life
    ctx.fillStyle = particle.color
    ctx.beginPath()
    ctx.arc(particle.x, particle.y, particle.size * particle.life, 0, Math.PI * 2)
    ctx.fill()
    
    // Draw glow effect
    const gradient = ctx.createRadialGradient(
      particle.x, particle.y, 0,
      particle.x, particle.y, particle.size * 3 * particle.life
    )
    gradient.addColorStop(0, particle.color + '40')
    gradient.addColorStop(1, particle.color + '00')
    ctx.fillStyle = gradient
    ctx.beginPath()
    ctx.arc(particle.x, particle.y, particle.size * 3 * particle.life, 0, Math.PI * 2)
    ctx.fill()
    
    ctx.globalAlpha = 1
    
    return particle.life > 0
  })
  
  // Decay beat pulse
  beatPulse.value *= 0.9
  
  // Draw center pulse circle
  if (beatPulse.value > 0.1) {
    const centerX = width.value / 2
    const centerY = height.value / 2
    
    ctx.strokeStyle = `rgba(168, 85, 247, ${beatPulse.value * 0.3})`
    ctx.lineWidth = 2
    ctx.beginPath()
    ctx.arc(centerX, centerY, 50 * beatPulse.value, 0, Math.PI * 2)
    ctx.stroke()
  }
  
  animationId.value = requestAnimationFrame(animate)
}

function handleResize() {
  if (visualizerRef.value) {
    width.value = visualizerRef.value.clientWidth
    height.value = 200
  }
}

onMounted(() => {
  handleResize()
  window.addEventListener('resize', handleResize)
  animate()
})

onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
  if (animationId.value) {
    cancelAnimationFrame(animationId.value)
  }
})
</script>

<style scoped>
.beat-visualizer {
  position: relative;
  width: 100%;
  height: 200px;
  background: linear-gradient(135deg, rgba(17, 24, 39, 0.9) 0%, rgba(88, 28, 135, 0.3) 100%);
  border-radius: 1rem;
  overflow: hidden;
  box-shadow: 0 10px 30px rgba(0, 0, 0, 0.3);
}

canvas {
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
}

.visualizer-stats {
  position: absolute;
  bottom: 10px;
  left: 50%;
  transform: translateX(-50%);
  display: flex;
  gap: 20px;
  padding: 8px 16px;
  background: rgba(0, 0, 0, 0.5);
  border-radius: 20px;
  backdrop-filter: blur(10px);
}

.stat-item {
  color: rgba(255, 255, 255, 0.9);
  font-size: 0.875rem;
  font-weight: 600;
  font-family: 'Courier New', monospace;
}
</style>