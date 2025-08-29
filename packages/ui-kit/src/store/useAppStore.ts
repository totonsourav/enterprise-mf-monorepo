import { create } from 'zustand';

type AppState = {
  user: string | null;
  counter: number;
  setUser: (u: string | null) => void;
  increment: () => void;
};

export const useAppStore = create<AppState>((set) => ({
  user: null,
  counter: 0,
  setUser: (u) => set({ user: u }),
  increment: () => set((s) => ({ counter: s.counter + 1 }))
}));
