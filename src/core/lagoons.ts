// Les lagons de l'app iOS (docs/lagons.md, AGENTS.md §6, 2026-11-27). Chaque lagon est une série de 7 perles posée
// case par case sur la table de la Crique : même chance, même valeur de base, même taille, même mise en scène que la
// perle de la Crique qui occupe la case. Seules les perles, leurs formes et l'album de trouvailles changent.
// La webapp n'a que la Crique : rien ici n'entre dans ses tirages. Exporté vers l'app par `npm run ios:export`.
// Noms, formes, poids, valeurs et textes : provisoires, à valider avec Mathys (docs/lagons.md §12).
import { pearlById, type PearlId, type PearlType } from './catalog';
import type { FindAlbum, FindType } from './finds';
import type { PearlOvertone } from './pearlTraits';

export type LagoonId = 'crique' | 'jardin';
export type LagoonPearlId = 'bubble' | 'pollen' | 'seagrape' | 'urchin' | 'jelly' | 'fern' | 'bloom';
/** Formes propres aux perles des lagons (même identifiant que leur photo, `pearl-<perle>-<forme>.png`). */
export type LagoonShape =
  | 'chapelet' | 'graine' | 'etoilee' | 'grappe' | 'brin' | 'grande-grappe' | 'boule' | 'galette' | 'herissee'
  | 'cloche' | 'ombrelle' | 'filaments' | 'spirale' | 'crosse' | 'bourgeon' | 'eclose';

export interface Lagoon {
  id: LagoonId;
  name: string;
  /** Une phrase sur la carte du lagon. */
  description: string;
  /** Les 7 perles, dans l'ordre des cases de la Crique (blanche, rosée, baroque, noire, dorée, géante, maudite). */
  pearls: readonly string[];
  /** Albums de trouvailles qui tombent ici (« Le bric-à-brac du port » reste à la Crique, docs/lagons.md §6). */
  albums: readonly string[];
  /** Niveau où le lagon s'ouvre (la lettre de Rose arrive au même niveau). */
  level: number;
  /** Marques rares (jumelle, étoilée…) possibles sur ses perles. Pas sur les formes du Jardin : elles sont dessinées
   * pour des perles rondes (docs/lagons.md §12.1), à revoir avec une marque propre au lagon. */
  marks: boolean;
  /** Le voleur du lagon (même règle partout, `APP_FISH_THIEF`) : sa photo `thief-<voleur>.png` et ses textes. */
  thief: 'fish' | 'octopus';
}

/** Les cases de la table, dans l'ordre (la Crique). */
export const LAGOON_SLOTS: readonly PearlId[] = ['white', 'rose', 'baroque', 'black', 'golden', 'giant', 'cursed'];

export const LAGOONS: readonly Lagoon[] = [
  {
    id: 'crique', name: 'La Crique', description: 'Le lagon turquoise sous la Maison de Rose.',
    pearls: LAGOON_SLOTS, albums: ['port', 'clins', 'tresors'], level: 1, marks: true, thief: 'fish',
  },
  {
    id: 'jardin', name: 'Le Jardin d’algues', description: 'Une forêt de kelp où la lumière tombe en vert et or.',
    pearls: ['bubble', 'pollen', 'seagrape', 'urchin', 'jelly', 'fern', 'bloom'], albums: ['herbier', 'clins', 'tresors'], level: 15, marks: false, thief: 'octopus',
  },
];

type OwnPearl = Pick<PearlType, 'name' | 'color' | 'flavor'> & { id: LagoonPearlId; glow: string };

/** Une perle de lagon : tout ce qui compte pour le jeu vient de la perle de la Crique qui occupe sa case. */
function onSlot(slot: PearlId, own: OwnPearl): Omit<PearlType, 'id'> & { id: LagoonPearlId } {
  return { ...pearlById(slot), ...own };
}

/** Les perles des lagons autres que la Crique (docs/lagons.md §12.1). */
export const LAGOON_PEARLS = [
  onSlot('white', { id: 'bubble', name: 'Perle bulle', color: '#CFEFF7', glow: '#BFF3FF', flavor: 'Ne la serre pas trop fort.' }),
  onSlot('rose', { id: 'pollen', name: 'Perle pollen', color: '#F4D35E', glow: '#FFE98A', flavor: 'Elle fait éternuer les poissons.' }),
  onSlot('baroque', { id: 'seagrape', name: 'Perle raisin de mer', color: '#9CCB7A', glow: '#D4F59A', flavor: 'On n’en mange qu’une. Enfin, pas deux fois.' }),
  onSlot('black', { id: 'urchin', name: 'Perle oursin', color: '#4A2A6B', glow: '#B48CFF', flavor: 'Ça pique un peu. Elle trouve ça drôle.' }),
  onSlot('golden', { id: 'jelly', name: 'Perle méduse', color: '#F7B6D2', glow: '#5EF2E0', flavor: 'Elle s’allume quand elle est contente. Elle est souvent contente.' }),
  onSlot('giant', { id: 'fern', name: 'Perle fougère', color: '#D99A4E', glow: '#FFC978', flavor: 'Elle tourne sur elle-même depuis toujours. Elle n’a pas le tournis.' }),
  onSlot('cursed', { id: 'bloom', name: 'Fleur de nacre', color: '#F3EEFF', glow: '#FFD76A', flavor: 'Elle ne fleurit qu’une fois tous les cent ans. Tu tombes bien.' }),
] as const;

/** Formes nouvelles (le facteur de valeur suit la Crique : la forme la plus courante vaut 1, la plus rare le plus). */
export const LAGOON_SHAPES: Readonly<Record<LagoonShape, { label: string; value: number }>> = {
  chapelet: { label: 'Chapelet', value: 1.3 },
  graine: { label: 'Graine', value: 1.1 },
  etoilee: { label: 'En étoile', value: 1.3 },
  grappe: { label: 'Grappe', value: 1 },
  brin: { label: 'Brin', value: 1.1 },
  'grande-grappe': { label: 'Grande grappe', value: 1.4 },
  boule: { label: 'Boule à picots', value: 1 },
  galette: { label: 'Galette', value: 1.1 },
  herissee: { label: 'Hérissée', value: 1.3 },
  cloche: { label: 'Cloche', value: 1 },
  ombrelle: { label: 'Ombrelle', value: 1.1 },
  filaments: { label: 'À filaments', value: 1.3 },
  spirale: { label: 'Spirale', value: 1 },
  crosse: { label: 'Crosse', value: 1.25 },
  bourgeon: { label: 'En bouton', value: 1 },
  eclose: { label: 'Éclose', value: 1.5 },
};

type Weights = Readonly<Record<string, number>>;

/** Formes de chaque perle, du courant au rare (`ronde` et `goutte` sont celles de la Crique). L'ordre compte au tirage. */
export const LAGOON_SHAPE_WEIGHTS: Readonly<Record<LagoonPearlId, Weights>> = {
  bubble: { ronde: 45, goutte: 35, chapelet: 20 },
  pollen: { ronde: 45, graine: 35, etoilee: 20 },
  seagrape: { grappe: 50, brin: 35, 'grande-grappe': 15 },
  urchin: { boule: 50, galette: 35, herissee: 15 },
  jelly: { cloche: 50, ombrelle: 35, filaments: 15 },
  fern: { spirale: 65, crosse: 35 },
  bloom: { bourgeon: 70, eclose: 30 },
};

/** Reflets (les 11 de la Crique, teintés sur la photo), choisis selon la couleur de chaque perle. */
export const LAGOON_OVERTONE_WEIGHTS: Readonly<Record<LagoonPearlId, Readonly<Partial<Record<PearlOvertone, number>>>>> = {
  bubble: { bleute: 45, argente: 35, lavande: 15, 'arc-en-ciel': 5 },
  pollen: { dore: 50, creme: 35, cuivre: 15 },
  seagrape: { 'vert-paon': 45, argente: 30, dore: 15, 'arc-en-ciel': 10 },
  urchin: { lavande: 40, aubergine: 35, bleute: 20, 'arc-en-ciel': 5 },
  jelly: { rose: 50, lavande: 25, bleute: 20, 'arc-en-ciel': 5 },
  fern: { cuivre: 45, creme: 35, dore: 20 },
  bloom: { 'arc-en-ciel': 50, rose: 25, dore: 25 },
};

/** L'album du Jardin d'algues (docs/lagons.md §12.2), mêmes poids par rareté que les autres albums. */
export const LAGOON_FIND_ALBUMS: readonly FindAlbum[] = [
  { id: 'herbier', name: 'Herbier du jardin', description: 'Ce que le jardinier du fond a semé, perdu ou oublié.' },
];

export const LAGOON_FINDS: readonly FindType[] = [
  { id: 'bouton-scaphandre', album: 'herbier', name: 'Bouton de scaphandre', tier: 1, value: 8, glow: '#d9a35b', flavor: 'Trop petit pour une combinaison. Beaucoup trop lourd pour un jouet.' },
  { id: 'galet-pollen', album: 'herbier', name: 'Galet-pollen', tier: 1, value: 6, glow: '#c8ff6a', flavor: 'Il laisse des étincelles vertes sur les doigts.' },
  { id: 'peigne-arete', album: 'herbier', name: 'Peigne en arête', tier: 1, value: 7, glow: '#f4f0e0', flavor: 'Trois dents en moins. Le poisson, lui, s’en est bien sorti.' },
  { id: 'bracelet-liane', album: 'herbier', name: 'Bracelet Liane', tier: 2, value: 26, glow: '#7ddc7a', flavor: 'Une algue tressée qui ne sèche jamais.' },
  { id: 'arrosoir', album: 'herbier', name: 'Arrosoir miniature', tier: 2, value: 24, glow: '#9fe7c4', flavor: 'Pour arroser un jardin sous l’eau. Quelqu’un y a cru.' },
  { id: 'epouvantail', album: 'herbier', name: 'Épouvantail à poissons', tier: 3, value: 80, glow: '#ff7a5e', flavor: 'Il ne fait peur à personne. Les poissons lui racontent leur journée.' },
  { id: 'graine-lumineuse', album: 'herbier', name: 'Graine lumineuse', tier: 3, value: 85, glow: '#8dff9a', flavor: 'Plante-la. Ou pas. On ne sait pas ce qui en sort.' },
  { id: 'secateur-or', album: 'herbier', name: 'Sécateur d’or', tier: 4, value: 230, glow: '#ffd76a', flavor: 'Le jardinier du fond taille ses algues en topiaires. Il a perdu ça.' },
];

export function lagoonById(id: string): Lagoon {
  const lagoon = LAGOONS.find((l) => l.id === id);
  if (!lagoon) throw new Error(`Lagon inconnu : ${id}`);
  return lagoon;
}
