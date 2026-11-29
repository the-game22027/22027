/**
 * Name normalization of 07 §5.7, the same rules as the pipeline's `data/kb/normalize.py`: typed text is compared
 * with catalog forms the pipeline normalized, so both sides must pass the same test vectors.
 */

const ARABIC_DIACRITICS = /[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED]/g;
const TATWEEL = /\u0640/g;
const ARABIC_LETTERS: Record<string, string> = {
  أ: 'ا',
  إ: 'ا',
  آ: 'ا',
  ٱ: 'ا',
  ة: 'ه',
  ى: 'ي',
  ؤ: 'و',
  ئ: 'ي',
  '٠': '0',
  '١': '1',
  '٢': '2',
  '٣': '3',
  '٤': '4',
  '٥': '5',
  '٦': '6',
  '٧': '7',
  '٨': '8',
  '٩': '9',
};
const ARABIC_LETTER_PATTERN = new RegExp(`[${Object.keys(ARABIC_LETTERS).join('')}]`, 'g');
const COMBINING_MARK = /\p{M}/gu;
const IGNORED_WORDS = new Set(['fc', 'cf', 'club', 'نادي']);

/** Rules 1-3 of 07 §5.7: case, spaces, Latin accents, Arabic diacritics and letter variants. */
export function normalizeName(text: string): string {
  const lowered = text.normalize('NFKC').trim().toLowerCase().replaceAll('ß', 'ss');
  // Only marks on Latin (and other pre-Arabic) letters are accents; Arabic marks are handled below.
  const withoutAccents = lowered
    .normalize('NFD')
    .replace(COMBINING_MARK, (mark) => (mark < '\u0600' ? '' : mark))
    .normalize('NFC');
  return withoutAccents
    .replace(ARABIC_DIACRITICS, '')
    .replace(TATWEEL, '')
    .replace(ARABIC_LETTER_PATTERN, (letter) => ARABIC_LETTERS[letter])
    .replace(/\s+/g, ' ')
    .trim();
}

/** The most words of a run looked up as a name in a free text: "Cristiano Ronaldo dos Santos" is 4, but 3 finds it. */
const MAX_WORDS_PER_NAME_RUN = 3;

/** Punctuation and symbols: stuck to a clue's words ("Messi.", "«ميسي»", "ميسي،"), they would hide a name. */
const PUNCTUATION_OR_SYMBOLS = /[\p{P}\p{S}]+/gu;
const PUNCTUATION_AT_WORD_EDGES = /^[\p{P}\p{S}]+|[\p{P}\p{S}]+$/gu;
/** Where letters meet digits ("Messi10", "10ميسي"); the edges-only reading still keeps such a word whole. */
const LETTER_DIGIT_BOUNDARY = /(?<=\p{L})(?=\p{N})|(?<=\p{N})(?=\p{L})/gu;

/**
 * Every run of one to three neighbouring words of a free text, in matching form: what an IMPOSTER clue is looked up
 * by, to find a player it names (08 §18.7). "plays for real madrid" gives "plays", "plays for", … "real madrid".
 * The words are read twice: with marks cut from their edges only, so "Alexander-Arnold" still matches its catalog
 * form, and split at every mark and between letters and digits, so "Messi/Neymar" and "Messi10" give "messi".
 */
export function listWordRunsInMatchingForm(text: string): string[] {
  const words = text.split(/\s+/);
  const runs = new Set<string>();
  for (const readWords of [
    words.map((word) => word.replace(PUNCTUATION_AT_WORD_EDGES, '')),
    words.map((word) => word.replace(PUNCTUATION_OR_SYMBOLS, ' ').replace(LETTER_DIGIT_BOUNDARY, ' ')),
  ]) {
    for (const run of listWordRuns(convertToMatchingForm(readWords.join(' ')))) runs.add(run);
  }
  return [...runs];
}

function listWordRuns(textInMatchingForm: string): string[] {
  const words = textInMatchingForm.split(' ').filter((word) => word !== '');
  const runs: string[] = [];
  for (let start = 0; start < words.length; start++) {
    for (let length = 1; length <= MAX_WORDS_PER_NAME_RUN && start + length <= words.length; length++) {
      runs.push(words.slice(start, start + length).join(' '));
    }
  }
  return runs;
}

/** Rule 4 on top of normalizeName: the form typed text and catalog forms are compared in. */
export function convertToMatchingForm(text: string): string {
  return normalizeName(text)
    .split(' ')
    .filter((word) => !IGNORED_WORDS.has(word))
    .map((word) => (word.startsWith('ال') && word.length > 3 ? word.slice(2) : word))
    .join(' ');
}
