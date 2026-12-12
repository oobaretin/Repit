import { SoundOption } from '../types';

export const SOUND_HINTS: Record<SoundOption, string> = {
  [SoundOption.Mala]: 'Warm bead',
};

export const ALL_SOUND_OPTIONS: SoundOption[] = [SoundOption.Mala];

export const PLAYABLE_SOUND_COUNT = 1;

export const SOUND_GROUPS: { id: string; label: string; options: SoundOption[]; columns?: 1 | 2 | 3 }[] = [];

/** Coerce persisted values; always Mala. */
export function normalizeSoundOption(_value: unknown): SoundOption {
  return SoundOption.Mala;
}