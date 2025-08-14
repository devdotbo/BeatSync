<template>
  <div class="circular-beat-indicator">
    <svg :width="size" :height="size" :viewBox="`0 0 ${size} ${size}`">
      <!-- Background circle -->
      <circle
        :cx="center"
        :cy="center"
        :r="radius"
        fill="none"
        stroke="rgba(255, 255, 255, 0.1)"
        :stroke-width="strokeWidth"
      />
      
      <!-- Beat segments -->
      <g v-for="(beat, index) in 16" :key="index">
        <!-- Beat indicator -->
        <circle
          :cx="getX(index)"
          :cy="getY(index)"
          :r="getBeatRadius(index)"
          :fill="getBeatColor(index)"
          :opacity="getBeatOpacity(index)"
        />
        
        <!-- Beat number -->
        <text
          :x="getX(index)"
          :y="getY(index)"
          text-anchor="middle"
          dominant-baseline="middle"
          fill="white"
          :font-size="fontSize"
          :opacity="index === currentBeat && playing ? 1 : 0.3"
          font-family="monospace"
        >
          {{ index + 1 }}
        </text>
      </g>
      
      <!-- Center play/stop indicator -->
      <g :transform="`translate(${center}, ${center})`">
        <circle
          r="30"
          fill="rgba(168, 85, 247, 0.2)"
          :opacity="playing ? 1 : 0.3"
        />
        <text
          text-anchor="middle"
          dominant-baseline="middle"
          fill="white"
          font-size="14"
          font-weight="bold"
        >
          {{ tempo }} BPM
        </text>
      </g>
      
      <!-- Animated ring pulse -->
      <circle
        v-if="playing"
        :cx="center"
        :cy="center"
        :r="radius"
        fill="none"
        stroke="rgba(168, 85, 247, 0.6)"
        :stroke-width="2"
        :stroke-dasharray="`${getDashArray()} ${circumference}`"
        :stroke-dashoffset="getDashOffset()"
        transform-origin="center"
        :style="{
          transform: `rotate(-90deg)`,
          transition: 'stroke-dashoffset 0.1s linear'
        }"
      />
    </svg>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'

interface Props {
  playing?: boolean
  currentBeat?: number
  tempo?: number
  activeBeats?: Set<number>
}

const props = withDefaults(defineProps<Props>(), {
  playing: false,
  currentBeat: 0,
  tempo: 120,
  activeBeats: () => new Set()
})

const size = 250
const center = size / 2
const radius = 90
const strokeWidth = 3
const fontSize = 12
const circumference = 2 * Math.PI * radius

function getAngle(beat: number): number {
  return (beat / 16) * Math.PI * 2 - Math.PI / 2
}

function getX(beat: number): number {
  return center + Math.cos(getAngle(beat)) * radius
}

function getY(beat: number): number {
  return center + Math.sin(getAngle(beat)) * radius
}

function getBeatRadius(beat: number): number {
  if (beat === props.currentBeat && props.playing) {
    return 18
  }
  return props.activeBeats.has(beat) ? 14 : 10
}

function getBeatColor(beat: number): string {
  if (beat === props.currentBeat && props.playing) {
    return '#a855f7'
  }
  if (props.activeBeats.has(beat)) {
    return '#60a5fa'
  }
  if (beat % 4 === 0) {
    return 'rgba(255, 255, 255, 0.5)'
  }
  return 'rgba(255, 255, 255, 0.2)'
}

function getBeatOpacity(beat: number): number {
  if (beat === props.currentBeat && props.playing) {
    return 1
  }
  return props.activeBeats.has(beat) ? 0.8 : 0.4
}

function getDashArray(): number {
  return (props.currentBeat / 16) * circumference
}

function getDashOffset(): number {
  return 0
}
</script>

<style scoped>
.circular-beat-indicator {
  display: flex;
  justify-content: center;
  align-items: center;
  padding: 20px;
}

svg {
  filter: drop-shadow(0 4px 20px rgba(168, 85, 247, 0.3));
}

@keyframes pulse {
  0% { transform: scale(1); }
  50% { transform: scale(1.05); }
  100% { transform: scale(1); }
}
</style>