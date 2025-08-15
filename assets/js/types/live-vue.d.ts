// Type definitions for live_vue
declare module 'live_vue' {
  import type { Component, App } from 'vue';

  export interface LiveVueHooks {
    [key: string]: any;
  }

  export interface LiveVueConfig {
    resolve: (name: string) => Component | undefined;
    setup: (options: {
      createApp: any;
      component: Component;
      props: Record<string, any>;
      slots: any;
      plugin?: any;
      el: HTMLElement;
    }) => App | undefined;
  }

  export function getHooks(config: LiveVueConfig): LiveVueHooks;
}

// Type definitions for Vue global
declare global {
  interface Window {
    Vue: {
      createApp: any;
      h: any;
    };
  }
}