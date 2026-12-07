// Les lagons de l'app (core/lagoons.ts) : mêmes chances partout, rien d'oublié (docs/lagons.md §2-§3).
import { describe, expect, it } from 'vitest';
import { APP_HOUSE } from '../src/core/appEconomy';
import { pearlById } from '../src/core/catalog';
import { FIND_ALBUMS } from '../src/core/finds';
import { LAGOON_FIND_ALBUMS, LAGOON_FINDS, LAGOON_OVERTONE_WEIGHTS, LAGOON_PEARLS, LAGOON_SHAPE_WEIGHTS, LAGOON_SHAPES, LAGOON_SLOTS, LAGOONS, lagoonById } from '../src/core/lagoons';
import { OVERTONES, SHAPES } from '../src/core/pearlTraits';

describe('lagons', () => {
  it('chaque perle reprend tout ce qui compte de la perle de la Crique sur sa case', () => {
    const jardin = lagoonById('jardin');
    expect(jardin.pearls).toHaveLength(LAGOON_SLOTS.length);
    jardin.pearls.forEach((id, i) => {
      const pearl = LAGOON_PEARLS.find((p) => p.id === id)!;
      const slot = pearlById(LAGOON_SLOTS[i]);
      const rules = (p: typeof slot | typeof pearl) => [p.rarity, p.probability, p.baseValue, p.sizeMm, p.trembles, p.goldenOrBetter, p.revealTier];
      expect(rules(pearl), id).toEqual(rules(slot));
    });
  });

  it('formes, reflets et albums existent', () => {
    const shapes = { ...SHAPES, ...LAGOON_SHAPES };
    for (const pearl of LAGOON_PEARLS) {
      for (const shape of Object.keys(LAGOON_SHAPE_WEIGHTS[pearl.id])) expect(shapes, `${pearl.id} ${shape}`).toHaveProperty([shape]);
      for (const overtone of Object.keys(LAGOON_OVERTONE_WEIGHTS[pearl.id])) expect(OVERTONES, `${pearl.id} ${overtone}`).toHaveProperty([overtone]);
    }
    const albums = [...FIND_ALBUMS, ...LAGOON_FIND_ALBUMS].map((a) => a.id);
    for (const lagoon of LAGOONS) for (const album of lagoon.albums) expect(albums, lagoon.id).toContain(album);
    expect(LAGOON_FINDS.filter((f) => f.album === 'herbier')).toHaveLength(8);
  });

  it('la lettre de la barque arrive au niveau du Jardin d’algues', () => {
    expect(APP_HOUSE.extraChapters.find((c) => c.restores === 'boat')?.level).toBe(lagoonById('jardin').level);
  });
});
