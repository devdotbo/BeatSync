// LiveVue app setup with TypeScript
import { getHooks } from "live_vue";
import type { Component, App } from 'vue';

interface LiveVueComponent {
  BeatVisualizer: Component;
  CircularBeatIndicator: Component;
}

interface LiveVueApp {
  components: LiveVueComponent;
  mounted(
    el: HTMLElement,
    component: Component,
    props: Record<string, any>,
    slots: any,
    plugin?: any
  ): App | undefined;
}

interface LiveVueSetupOptions {
  createApp: any;
  component: Component;
  props: Record<string, any>;
  slots: any;
  plugin?: any;
  el: HTMLElement;
}

// Simple LiveVue app that uses global Vue
const liveVueApp: LiveVueApp = {
  components: {
    BeatVisualizer: (window as any).BeatVisualizerComponent,
    CircularBeatIndicator: (window as any).CircularBeatIndicatorComponent
  },
  
  mounted(
    el: HTMLElement,
    component: Component,
    props: Record<string, any>,
    slots: any,
    plugin?: any
  ): App | undefined {
    const { createApp, h } = (window as any).Vue || {};
    if (!createApp) {
      console.error("Vue is not loaded");
      return;
    }
    
    const app = createApp({
      render: () => h(component, props, slots)
    });
    
    if (plugin) {
      app.use(plugin);
    }
    
    app.mount(el);
    return app;
  }
};

// Create hooks for LiveView
export function createLiveVueHooks(): Record<string, any> {
  return getHooks({
    resolve: (name: string): Component | undefined => {
      return (liveVueApp.components as any)[name];
    },
    setup: ({ createApp, component, props, slots, plugin, el }: LiveVueSetupOptions) => {
      return liveVueApp.mounted(el, component, props, slots, plugin);
    }
  });
}

export default liveVueApp;