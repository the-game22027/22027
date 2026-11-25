// The Game — screen builder (Figma development plugin).
// Builds Flow 2 (shell + predictions) and Flow 3 (battle mode entry) from the tokens and
// components already in the file. Safe to run again: it deletes what it built before.
// Everything is found by name, never by node id, so edits in Figma do not break it.

const COMPONENTS_PAGE = '02 · Components';
const SCREENS_PAGE = '03 · Screens';
const FLOW_2 = 'Flow 2 · Shell & predictions';
const FLOW_3 = 'Flow 3 · Battle mode';
const BUILT_COMPONENTS = ['Card / Match', 'Chip / Filter', 'Day / Pill', 'Button / Secondary'];

const colorVariables = {};
const textStyles = {};
const progress = [];
const warnings = [];

// ---------- tokens and small builders ----------

async function loadTokens() {
  for (const variable of await figma.variables.getLocalVariablesAsync()) colorVariables[variable.name] = variable;
  for (const style of await figma.getLocalTextStylesAsync()) {
    textStyles[style.name] = style;
    await figma.loadFontAsync(style.fontName);
  }
  await figma.loadFontAsync({ family: 'Inter', style: 'Regular' });
  for (const name of ['bg/pitch-night', 'accent/scoreboard', 'Display/M']) {
    if (!colorVariables[name] && !textStyles[name]) throw new Error(`Missing token "${name}": run this in the The Game design file`);
  }
}

function paintOf(variableName) {
  const variable = colorVariables[variableName];
  if (!variable) throw new Error(`Missing color variable "${variableName}"`);
  return figma.variables.setBoundVariableForPaint({ type: 'SOLID', color: { r: 0, g: 0, b: 0 } }, 'color', variable);
}

function bindRadius(node, variableName) {
  const variable = colorVariables[variableName];
  for (const corner of ['topLeftRadius', 'topRightRadius', 'bottomLeftRadius', 'bottomRightRadius']) {
    node.setBoundVariable(corner, variable);
  }
}

async function createText(characters, styleName, colorName, align = 'RIGHT') {
  const style = textStyles[styleName];
  if (!style) throw new Error(`Missing text style "${styleName}"`);
  const node = figma.createText();
  await node.setTextStyleIdAsync(style.id);
  node.characters = characters;
  node.fills = [paintOf(colorName)];
  node.textAlignHorizontal = align;
  return node;
}

async function createDigits(characters, colorName, size) {
  const node = await createText(characters, 'Score/Digits', colorName, 'CENTER');
  node.fontSize = size;
  return node;
}

function createAutoLayout(direction, name, itemSpacing = 0) {
  const frame = figma.createFrame();
  frame.name = name;
  frame.layoutMode = direction;
  frame.primaryAxisSizingMode = 'AUTO';
  frame.counterAxisSizingMode = 'AUTO';
  frame.itemSpacing = itemSpacing;
  frame.fills = [];
  frame.clipsContent = false;
  return frame;
}

function fixWidth(frame, width) {
  frame.resize(width, Math.max(frame.height, 1));
  if (frame.layoutMode === 'VERTICAL') {
    frame.counterAxisSizingMode = 'FIXED';
    frame.primaryAxisSizingMode = 'AUTO';
  } else {
    frame.primaryAxisSizingMode = 'FIXED';
    frame.counterAxisSizingMode = 'AUTO';
  }
}

function appendFilling(parent, child) {
  parent.appendChild(child);
  child.layoutSizingHorizontal = 'FILL';
  if (child.type === 'TEXT') child.textAutoResize = 'HEIGHT';
  return child;
}

function setPadding(frame, vertical, horizontal) {
  frame.paddingTop = frame.paddingBottom = vertical;
  frame.paddingLeft = frame.paddingRight = horizontal;
}

async function createPill(label, textColor, fillName, dotColor) {
  const pill = createAutoLayout('HORIZONTAL', 'Pill', 6);
  setPadding(pill, 4, 10);
  pill.counterAxisAlignItems = 'CENTER';
  pill.cornerRadius = 999;
  pill.fills = fillName ? [paintOf(fillName)] : [];
  const text = await createText(label, 'Label/S', textColor);
  text.name = 'Label';
  pill.appendChild(text);
  if (dotColor) {
    const dot = figma.createEllipse();
    dot.name = 'Dot';
    dot.resize(6, 6);
    dot.fills = [paintOf(dotColor)];
    pill.appendChild(dot);
  }
  return pill;
}

function createIcon(paths, hex, size = 20) {
  const icon = figma.createNodeFromSvg(
    `<svg width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="${hex}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" xmlns="http://www.w3.org/2000/svg">${paths}</svg>`,
  );
  return icon;
}
const BACK_ARROW = '<path d="M9 5l7 7-7 7"/>';

// ---------- finding what Flow 1 already built ----------

function findPage(name) {
  const page = figma.root.children.find(child => child.name === name);
  if (!page) throw new Error(`Missing page "${name}"`);
  return page;
}

function findComponent(page, name) {
  const node = page.findOne(n => (n.type === 'COMPONENT_SET' || n.type === 'COMPONENT') && n.name === name);
  if (!node) throw new Error(`Missing component "${name}" on ${page.name}`);
  return node;
}

function findVariant(set, variantName) {
  const variant = set.children.find(child => child.name === variantName);
  if (!variant) throw new Error(`Missing variant "${variantName}" in ${set.name}`);
  return variant;
}

function findPropertyKey(set, propertyName) {
  const key = Object.keys(set.componentPropertyDefinitions).find(k => k.split('#')[0] === propertyName);
  if (!key) throw new Error(`Missing property "${propertyName}" on ${set.name}`);
  return key;
}

async function setLayerText(root, layerName, characters) {
  const node = root.findOne(n => n.type === 'TEXT' && n.name === layerName);
  if (!node) throw new Error(`Missing text layer "${layerName}" in ${root.name}`);
  await figma.loadFontAsync(node.fontName);
  node.characters = characters;
}

// ---------- components ----------

const MATCH_STATES = {
  Open: { pill: ['مفتوح للتوقع', 'text/muted', 'surface/raised', null], digits: ['–', '–'], digitColor: 'text/faint', steppers: true, footer: ['دوس + عشان تتوقع.. التوقع بيتحفظ لوحده', 'text/muted'] },
  Predicted: { pill: ['اتحفظ', 'state/goal', 'surface/raised', 'state/goal'], digits: ['2', '1'], digitColor: 'accent/scoreboard', steppers: true, footer: ['يقفل بعد 05:32:10 · تقدر تغيّره لحد البداية', 'text/muted'] },
  Live: { pill: ["مباشر 67'", 'state/red-card', 'surface/raised', 'state/red-card'], digits: ['1', '1'], digitColor: 'text/floodlight', steppers: false, footer: ['توقعك: سيتي يكسب 2-0 · 3 من صحابك توقعوا', 'text/muted'] },
  Finished: { pill: ['انتهت', 'text/muted', 'surface/raised', null], digits: ['2', '1'], digitColor: 'text/floodlight', steppers: false, footer: ['توقعك: أتلتيكو يكسب 2-0 · +1 نقطة (جبت الفايز)', 'accent/scoreboard'] },
  Postponed: { pill: ['اتأجل', 'state/yellow-card', 'surface/raised', null], digits: null, steppers: false, footer: ['التوقع متشال لحد الميعاد الجديد', 'state/yellow-card'] },
  Cancelled: { pill: ['اتلغى', 'text/faint', 'surface/raised', null], digits: null, steppers: false, footer: ['الماتش اتلغى.. التوقع ملغي', 'text/faint'] },
};

async function createTeamBlock(side, teamName, crestCode) {
  const block = createAutoLayout('VERTICAL', `Team · ${side}`, 6);
  block.counterAxisAlignItems = 'CENTER';
  const crest = createAutoLayout('HORIZONTAL', 'Crest');
  crest.resize(40, 40);
  crest.primaryAxisSizingMode = 'FIXED';
  crest.counterAxisSizingMode = 'FIXED';
  crest.primaryAxisAlignItems = 'CENTER';
  crest.counterAxisAlignItems = 'CENTER';
  crest.cornerRadius = 20;
  crest.fills = [paintOf('surface/raised-strong')];
  const code = await createText(crestCode, 'Label/S', 'text/muted', 'CENTER');
  code.name = `Crest code · ${side}`;
  crest.appendChild(code);
  block.appendChild(crest);
  fixWidth(block, 96);
  const name = await createText(teamName, 'Label/S', 'text/floodlight', 'CENTER');
  name.name = `Team name · ${side}`;
  appendFilling(block, name);
  return { block, name, code };
}

async function createStepButton(symbol, name) {
  const button = createAutoLayout('HORIZONTAL', name);
  button.resize(40, 28);
  button.primaryAxisSizingMode = 'FIXED';
  button.counterAxisSizingMode = 'FIXED';
  button.primaryAxisAlignItems = 'CENTER';
  button.counterAxisAlignItems = 'CENTER';
  bindRadius(button, 'radius/sm');
  button.fills = [paintOf('surface/raised-strong')];
  button.appendChild(await createText(symbol, 'Label/Button', 'text/floodlight', 'CENTER'));
  return button;
}

async function createScoreCenter(config) {
  const center = createAutoLayout('HORIZONTAL', 'Score', 10);
  center.counterAxisAlignItems = 'CENTER';
  if (!config.digits) {
    const versus = await createText('ضد', 'Label/Button', 'text/faint', 'CENTER');
    versus.name = 'Versus';
    center.appendChild(versus);
    return center;
  }
  // RTL: the home team sits on the right, so its digit is the right one.
  for (const side of ['Away', 'Home']) {
    const digit = await createDigits(config.digits[side === 'Home' ? 0 : 1], config.digitColor, 40);
    digit.name = `Score · ${side}`;
    if (config.steppers) {
      const stepper = createAutoLayout('VERTICAL', `Stepper · ${side}`, 4);
      stepper.counterAxisAlignItems = 'CENTER';
      stepper.appendChild(await createStepButton('+', `Plus · ${side}`));
      stepper.appendChild(digit);
      stepper.appendChild(await createStepButton('−', `Minus · ${side}`));
      center.appendChild(stepper);
    } else {
      center.appendChild(digit);
    }
    if (side === 'Away') center.appendChild(await createDigits('-', 'text/faint', 28));
  }
  return center;
}

async function buildMatchCard(page) {
  const variants = [];
  const linked = [];
  for (const [state, config] of Object.entries(MATCH_STATES)) {
    const card = figma.createComponent();
    card.name = `state=${state}`;
    card.layoutMode = 'VERTICAL';
    card.itemSpacing = 12;
    setPadding(card, 14, 16);
    fixWidth(card, 342);
    card.fills = [paintOf('bg/stand')];
    card.strokes = [paintOf(state === 'Live' ? 'state/red-card' : 'line/edge')];
    card.strokeWeight = 1;
    bindRadius(card, 'radius/lg');
    if (state === 'Cancelled') card.opacity = 0.6;

    const meta = createAutoLayout('HORIZONTAL', 'Meta');
    meta.primaryAxisAlignItems = 'SPACE_BETWEEN';
    meta.counterAxisAlignItems = 'CENTER';
    appendFilling(card, meta);
    const [pillText, pillColor, pillFill, dot] = config.pill;
    const pill = await createPill(pillText, pillColor, pillFill, dot);
    pill.name = 'Status';
    const time = await createText('10:00 م', 'Label/S', 'text/muted');
    time.name = 'Kickoff';
    meta.appendChild(pill);
    meta.appendChild(time);

    const teams = createAutoLayout('HORIZONTAL', 'Teams');
    teams.primaryAxisAlignItems = 'SPACE_BETWEEN';
    teams.counterAxisAlignItems = 'CENTER';
    appendFilling(card, teams);
    const away = await createTeamBlock('Away', 'بايرن ميونخ', 'BAY');
    const home = await createTeamBlock('Home', 'برشلونة', 'BAR');
    teams.appendChild(away.block);
    teams.appendChild(await createScoreCenter(config));
    teams.appendChild(home.block);

    const footer = await createText(config.footer[0], 'Caption', config.footer[1]);
    footer.name = 'Footer';
    appendFilling(card, footer);
    variants.push(card);
    linked.push({ home: home.name, away: away.name, homeCode: home.code, awayCode: away.code, time });
  }
  const set = figma.combineAsVariants(variants, page);
  set.name = 'Card / Match';
  set.description =
    'One match in the Matches tab. Open/Predicted: + and − per team, saved automatically (no button); the server locks it at kickoff. Live/Finished: friends see picks after kickoff (DEC-21). Points are placeholders until DEC-01. Home team on the right (RTL).';
  const keys = {
    home: set.addComponentProperty('Home', 'TEXT', 'برشلونة'),
    away: set.addComponentProperty('Away', 'TEXT', 'بايرن ميونخ'),
    homeCode: set.addComponentProperty('Home crest', 'TEXT', 'BAR'),
    awayCode: set.addComponentProperty('Away crest', 'TEXT', 'BAY'),
    time: set.addComponentProperty('Kickoff', 'TEXT', '10:00 م'),
  };
  for (const nodes of linked) {
    for (const [field, node] of Object.entries(nodes)) node.componentPropertyReferences = { characters: keys[field] };
  }
  set.layoutMode = 'HORIZONTAL';
  set.layoutWrap = 'WRAP';
  set.itemSpacing = 24;
  set.counterAxisSpacing = 24;
  setPadding(set, 32, 32);
  fixWidth(set, 1150);
  set.fills = [paintOf('bg/pitch-night')];
  return set;
}

async function buildChip(page) {
  const variants = [];
  for (const state of ['Default', 'Selected']) {
    const chip = figma.createComponent();
    chip.name = `state=${state}`;
    chip.layoutMode = 'HORIZONTAL';
    chip.primaryAxisSizingMode = 'AUTO';
    chip.counterAxisSizingMode = 'AUTO';
    chip.counterAxisAlignItems = 'CENTER';
    setPadding(chip, 8, 14);
    chip.cornerRadius = 999;
    const selected = state === 'Selected';
    chip.fills = [paintOf(selected ? 'text/floodlight' : 'surface/raised')];
    if (!selected) {
      chip.strokes = [paintOf('line/edge')];
      chip.strokeWeight = 1;
    }
    const label = await createText('الكل', 'Label/S', selected ? 'bg/pitch-night' : 'text/floodlight', 'CENTER');
    label.name = 'Label';
    chip.appendChild(label);
    variants.push(chip);
  }
  const set = figma.combineAsVariants(variants, page);
  set.name = 'Chip / Filter';
  set.description = 'Competition filter and single choices (Man of the Match). Selected = floodlight white, so amber stays for the one main action.';
  const key = set.addComponentProperty('Label', 'TEXT', 'الكل');
  for (const variant of set.children) variant.findOne(n => n.name === 'Label').componentPropertyReferences = { characters: key };
  set.layoutMode = 'HORIZONTAL';
  set.itemSpacing = 16;
  setPadding(set, 24, 24);
  set.fills = [paintOf('bg/pitch-night')];
  return set;
}

async function buildDayPill(page) {
  const variants = [];
  for (const state of ['Default', 'Selected']) {
    const day = figma.createComponent();
    day.name = `state=${state}`;
    day.layoutMode = 'VERTICAL';
    day.primaryAxisAlignItems = 'CENTER';
    day.counterAxisAlignItems = 'CENTER';
    day.itemSpacing = 2;
    day.resize(62, 64);
    day.primaryAxisSizingMode = 'FIXED';
    day.counterAxisSizingMode = 'FIXED';
    bindRadius(day, 'radius/md');
    const selected = state === 'Selected';
    day.fills = [paintOf(selected ? 'surface/raised-strong' : 'surface/raised')];
    day.strokes = [paintOf(selected ? 'accent/scoreboard' : 'line/edge')];
    day.strokeWeight = selected ? 1.5 : 1;
    const weekday = await createText('الأربع', 'Caption', selected ? 'text/floodlight' : 'text/muted', 'CENTER');
    weekday.name = 'Weekday';
    const date = await createDigits('25', selected ? 'accent/scoreboard' : 'text/floodlight', 20);
    date.name = 'Date';
    day.appendChild(weekday);
    day.appendChild(date);
    variants.push(day);
  }
  const set = figma.combineAsVariants(variants, page);
  set.name = 'Day / Pill';
  set.description = 'Date strip of the Matches tab. Time runs right to left: past days on the right, coming days on the left; today in the middle.';
  const keys = { weekday: set.addComponentProperty('Weekday', 'TEXT', 'الأربع'), date: set.addComponentProperty('Date', 'TEXT', '25') };
  for (const variant of set.children) {
    variant.findOne(n => n.name === 'Weekday').componentPropertyReferences = { characters: keys.weekday };
    variant.findOne(n => n.name === 'Date').componentPropertyReferences = { characters: keys.date };
  }
  set.layoutMode = 'HORIZONTAL';
  set.itemSpacing = 16;
  setPadding(set, 24, 24);
  set.fills = [paintOf('bg/pitch-night')];
  return set;
}

async function buildSecondaryButton() {
  const button = figma.createComponent();
  button.name = 'Button / Secondary';
  button.description = 'The second choice next to a primary: same size, quiet surface.';
  button.layoutMode = 'HORIZONTAL';
  button.primaryAxisAlignItems = 'CENTER';
  button.counterAxisAlignItems = 'CENTER';
  button.resize(342, 56);
  button.primaryAxisSizingMode = 'FIXED';
  button.counterAxisSizingMode = 'FIXED';
  button.fills = [paintOf('surface/raised')];
  button.strokes = [paintOf('line/edge')];
  button.strokeWeight = 1;
  bindRadius(button, 'radius/md');
  const label = await createText('أوضة صحاب', 'Label/Button', 'text/floodlight', 'CENTER');
  label.name = 'Label';
  button.appendChild(label);
  label.componentPropertyReferences = { characters: button.addComponentProperty('Label', 'TEXT', 'أوضة صحاب') };
  return button;
}

// ---------- screens ----------

const MATCHES = {
  cityBenfica: { state: 'Live', home: 'مانشستر سيتي', away: 'بنفيكا', homeCode: 'MCI', awayCode: 'BEN', kickoff: '7:45 م', digits: ['1', '1'], footer: 'توقعك: سيتي يكسب 2-0 · 3 من صحابك توقعوا' },
  barcaBayern: { state: 'Open', home: 'برشلونة', away: 'بايرن ميونخ', homeCode: 'BAR', awayCode: 'BAY', kickoff: '10:00 م' },
  realLiverpool: { state: 'Predicted', home: 'ريال مدريد', away: 'ليفربول', homeCode: 'RMA', awayCode: 'LIV', kickoff: '10:00 م', digits: ['2', '1'] },
  atleticoInter: { state: 'Finished', home: 'أتلتيكو مدريد', away: 'إنتر', homeCode: 'ATM', awayCode: 'INT', kickoff: '7:45 م', digits: ['2', '1'] },
  ahlyZamalek: { state: 'Open', home: 'الأهلي', away: 'الزمالك', homeCode: 'AHL', awayCode: 'ZAM', kickoff: '8:00 م' },
  pyramidsMasry: { state: 'Postponed', home: 'بيراميدز', away: 'المصري', homeCode: 'PYR', awayCode: 'MAS', kickoff: 'كان 8:00 م' },
};

class ScreenBuilder {
  constructor(components) {
    this.c = components;
    this.keys = {
      card: {
        home: findPropertyKey(components.card, 'Home'),
        away: findPropertyKey(components.card, 'Away'),
        homeCode: findPropertyKey(components.card, 'Home crest'),
        awayCode: findPropertyKey(components.card, 'Away crest'),
        kickoff: findPropertyKey(components.card, 'Kickoff'),
      },
      chip: findPropertyKey(components.chip, 'Label'),
      day: { weekday: findPropertyKey(components.day, 'Weekday'), date: findPropertyKey(components.day, 'Date') },
      primary: findPropertyKey(components.primary, 'Label'),
      secondary: findPropertyKey(components.secondary, 'Label'),
    };
  }

  createScreen(section, name, x, y) {
    const screen = figma.createFrame();
    screen.name = name;
    screen.resize(390, 844);
    screen.clipsContent = true;
    screen.fills = [paintOf('bg/pitch-night')];
    section.appendChild(screen);
    screen.x = x;
    screen.y = y;
    return screen;
  }

  createScrollContent(screen) {
    const content = createAutoLayout('VERTICAL', 'Content', 16);
    content.counterAxisAlignItems = 'MAX';
    content.paddingTop = 56;
    content.paddingBottom = 132;
    content.paddingLeft = content.paddingRight = 24;
    screen.appendChild(content);
    content.x = 0;
    content.y = 0;
    fixWidth(content, 390);
    return content;
  }

  // The fixed layers (banner, toast, nav) are the last children; the content scrolls under them.
  finishScrolling(screen, fixedCount) {
    screen.overflowDirection = 'VERTICAL';
    screen.numberOfFixedChildren = fixedCount;
  }

  addNav(screen, active) {
    const nav = findVariant(this.c.nav, `active=${active}`).createInstance();
    nav.name = 'Nav';
    screen.appendChild(nav);
    nav.x = 0;
    nav.y = 844 - 88;
    return nav;
  }

  async createHeader(title, withPoints) {
    const header = createAutoLayout('HORIZONTAL', 'Header');
    header.primaryAxisAlignItems = 'SPACE_BETWEEN';
    header.counterAxisAlignItems = 'CENTER';
    if (withPoints) {
      const points = await createPill('124 نقطة', 'accent/scoreboard', 'surface/raised', null);
      points.name = 'My points';
      header.appendChild(points);
    } else {
      header.appendChild(createAutoLayout('HORIZONTAL', 'Spacer'));
    }
    const titleText = await createText(title, 'Display/M', 'text/floodlight');
    titleText.name = 'Title';
    header.appendChild(titleText);
    return header;
  }

  async createDayStrip(selectedDate) {
    const strip = createAutoLayout('HORIZONTAL', 'Days', 8);
    // Left → right = future → past (RTL time).
    for (const [weekday, date] of [['الخميس', '26'], ['الأربع', '25'], ['النهارده', '24'], ['الإتنين', '23'], ['الحد', '22']]) {
      const day = findVariant(this.c.day, date === selectedDate ? 'state=Selected' : 'state=Default').createInstance();
      day.name = `Day · ${date}`;
      strip.appendChild(day);
      day.setProperties({ [this.keys.day.weekday]: weekday, [this.keys.day.date]: date });
    }
    return strip;
  }

  async createCompetitionChips() {
    const row = createAutoLayout('HORIZONTAL', 'Competitions', 8);
    row.primaryAxisAlignItems = 'MAX';
    // Four fit on screen; the row scrolls sideways for the rest (منتخبات, الإسباني, …).
    for (const [label, selected] of [['الإنجليزي', false], ['المصري', false], ['أبطال أوروبا', false], ['الكل', true]]) {
      const chip = findVariant(this.c.chip, selected ? 'state=Selected' : 'state=Default').createInstance();
      chip.name = `Competition · ${label}`;
      row.appendChild(chip);
      chip.setProperties({ [this.keys.chip]: label });
    }
    return row;
  }

  async createMatchCard(key, stateOverride) {
    const match = MATCHES[key];
    const state = stateOverride || match.state;
    const card = findVariant(this.c.card, `state=${state}`).createInstance();
    card.name = `Match · ${key}`;
    card.setProperties({
      [this.keys.card.home]: match.home,
      [this.keys.card.away]: match.away,
      [this.keys.card.homeCode]: match.homeCode,
      [this.keys.card.awayCode]: match.awayCode,
      [this.keys.card.kickoff]: match.kickoff,
    });
    if (match.digits && state !== 'Open') {
      await setLayerText(card, 'Score · Home', match.digits[0]);
      await setLayerText(card, 'Score · Away', match.digits[1]);
    }
    if (match.footer) await setLayerText(card, 'Footer', match.footer);
    return card;
  }

  async createGroupTitle(label) {
    const title = await createText(label, 'Label/S', 'text/muted');
    title.name = 'Group';
    return title;
  }

  async buildMatchesToday(section, x, y, selectedDate = '24') {
    const screen = this.createScreen(section, 'Matches · Today', x, y);
    const content = this.createScrollContent(screen);
    appendFilling(content, await this.createHeader('الماتشات', true));
    content.appendChild(await this.createDayStrip(selectedDate));
    appendFilling(content, await this.createCompetitionChips());
    appendFilling(content, await this.createGroupTitle('دوري أبطال أوروبا · الجولة 5'));
    for (const key of ['cityBenfica', 'barcaBayern', 'realLiverpool', 'atleticoInter']) appendFilling(content, await this.createMatchCard(key));
    appendFilling(content, await this.createGroupTitle('الدوري المصري · الجولة 12'));
    for (const key of ['ahlyZamalek', 'pyramidsMasry']) appendFilling(content, await this.createMatchCard(key));
    this.addNav(screen, 'Matches');
    this.finishScrolling(screen, 1);
    return screen;
  }

  async buildPredictionSaved(section, today, x, y) {
    const screen = today.clone();
    section.appendChild(screen);
    screen.name = 'Matches · Prediction saved';
    screen.x = x;
    screen.y = y;
    const card = screen.findOne(n => n.name === 'Match · barcaBayern');
    card.swapComponent(findVariant(this.c.card, 'state=Predicted'));
    await setLayerText(card, 'Score · Home', '1');
    await setLayerText(card, 'Score · Away', '0');
    await setLayerText(card, 'Footer', 'يقفل بعد 05:32:10 · تقدر تغيّره لحد البداية');
    const toast = createAutoLayout('VERTICAL', 'Toast · Saved', 2);
    toast.counterAxisAlignItems = 'MAX';
    setPadding(toast, 12, 16);
    toast.fills = [paintOf('text/floodlight')];
    bindRadius(toast, 'radius/md');
    const nav = screen.findOne(n => n.name === 'Nav');
    screen.insertChild(screen.children.indexOf(nav), toast);
    fixWidth(toast, 342);
    appendFilling(toast, await createText('اتحفظ توقعك', 'Label/Button', 'bg/pitch-night'));
    appendFilling(toast, await createText('تقدر تغيّره لحد ما الماتش يبدأ', 'Caption', 'bg/stand'));
    toast.x = 24;
    toast.y = 844 - 88 - 40 - toast.height;
    this.finishScrolling(screen, 2);
    return screen;
  }

  async buildRoomInvite(section, today, x, y) {
    const screen = today.clone();
    section.appendChild(screen);
    screen.name = 'Matches · Room invite';
    screen.x = x;
    screen.y = y;
    const banner = createAutoLayout('HORIZONTAL', 'Banner · Room invite', 12);
    banner.counterAxisAlignItems = 'CENTER';
    setPadding(banner, 12, 14);
    banner.fills = [paintOf('bg/stand')];
    banner.strokes = [paintOf('accent/scoreboard')];
    banner.strokeWeight = 1.5;
    bindRadius(banner, 'radius/md');
    banner.effects = [{ type: 'DROP_SHADOW', color: { r: 0, g: 0, b: 0, a: 0.5 }, offset: { x: 0, y: 8 }, radius: 24, spread: 0, visible: true, blendMode: 'NORMAL' }];
    const nav = screen.findOne(n => n.name === 'Nav');
    screen.insertChild(screen.children.indexOf(nav), banner);
    fixWidth(banner, 342);
    const join = createAutoLayout('HORIZONTAL', 'Join room');
    setPadding(join, 8, 16);
    join.fills = [paintOf('accent/scoreboard')];
    bindRadius(join, 'radius/sm');
    join.appendChild(await createText('ادخل', 'Label/Button', 'accent/on-scoreboard', 'CENTER'));
    const copy = createAutoLayout('VERTICAL', 'Copy', 2);
    copy.counterAxisAlignItems = 'MAX';
    banner.appendChild(join);
    appendFilling(banner, copy);
    appendFilling(copy, await createText('محمد عادل بيعزمك على أوضة', 'Label/Button', 'text/floodlight'));
    appendFilling(copy, await createText('بازر + خزنة · 3 لاعيبة مستنيينك', 'Caption', 'text/muted'));
    const avatar = createAutoLayout('HORIZONTAL', 'Avatar');
    avatar.resize(40, 40);
    avatar.primaryAxisSizingMode = 'FIXED';
    avatar.counterAxisSizingMode = 'FIXED';
    avatar.primaryAxisAlignItems = 'CENTER';
    avatar.counterAxisAlignItems = 'CENTER';
    avatar.cornerRadius = 20;
    avatar.fills = [paintOf('surface/raised-strong')];
    avatar.appendChild(await createText('م ع', 'Label/S', 'accent/scoreboard', 'CENTER'));
    banner.appendChild(avatar);
    banner.x = 24;
    banner.y = 52;
    this.finishScrolling(screen, 2);
    return screen;
  }

  async buildNoMatches(section, x, y) {
    const screen = this.createScreen(section, 'Matches · No matches that day', x, y);
    const content = this.createScrollContent(screen);
    appendFilling(content, await this.createHeader('الماتشات', true));
    content.appendChild(await this.createDayStrip('25'));
    const empty = createAutoLayout('VERTICAL', 'Empty state', 12);
    empty.counterAxisAlignItems = 'CENTER';
    empty.paddingTop = 96;
    appendFilling(content, empty);
    const ball = createIcon('<circle cx="12" cy="12" r="9"/><path d="M12 7.6l3.7 2.7-1.4 4.4H9.7l-1.4-4.4z"/><path d="M12 3v4.6M15.7 10.3l4.8-1.4M14.3 14.7l2.9 4M9.7 14.7l-2.9 4M8.3 10.3 3.5 8.9"/>', '#5E7366', 56);
    ball.name = 'Ball';
    empty.appendChild(ball);
    appendFilling(empty, await createText('مفيش ماتشات اليوم ده', 'Display/M', 'text/floodlight', 'CENTER'));
    appendFilling(empty, await createText('بس الملعب مفتوح.. العب ماتش أسئلة على السريع.', 'Body/L', 'text/muted', 'CENTER'));
    const cta = findVariant(this.c.primary, 'state=Default').createInstance();
    cta.name = 'CTA · Enter the arena';
    empty.appendChild(cta);
    cta.setProperties({ [this.keys.primary]: 'ادخل الملعب' });
    cta.layoutSizingHorizontal = 'FILL';
    this.addNav(screen, 'Matches');
    this.finishScrolling(screen, 1);
    return screen;
  }

  async createSectionCard(name, strokeName) {
    const card = createAutoLayout('VERTICAL', name, 12);
    card.counterAxisAlignItems = 'MAX';
    setPadding(card, 16, 16);
    card.fills = [paintOf('bg/stand')];
    card.strokes = [paintOf(strokeName || 'line/edge')];
    card.strokeWeight = strokeName ? 1.5 : 1;
    bindRadius(card, 'radius/lg');
    return card;
  }

  async addFriendRow(parent, initials, name, pick, points, exact) {
    const row = createAutoLayout('HORIZONTAL', `Friend · ${name}`, 10);
    row.counterAxisAlignItems = 'CENTER';
    appendFilling(parent, row);
    const result = exact
      ? await createPill(`${points} · مظبوطة`, 'state/goal', 'surface/raised', 'state/goal')
      : await createPill(points, 'text/muted', 'surface/raised', null);
    row.appendChild(result);
    const texts = createAutoLayout('VERTICAL', 'Who', 0);
    texts.counterAxisAlignItems = 'MAX';
    appendFilling(row, texts);
    appendFilling(texts, await createText(name, 'Label/Button', 'text/floodlight'));
    appendFilling(texts, await createText(pick, 'Caption', 'text/muted'));
    const avatar = createAutoLayout('HORIZONTAL', 'Avatar');
    avatar.resize(36, 36);
    avatar.primaryAxisSizingMode = 'FIXED';
    avatar.counterAxisSizingMode = 'FIXED';
    avatar.primaryAxisAlignItems = 'CENTER';
    avatar.counterAxisAlignItems = 'CENTER';
    avatar.cornerRadius = 18;
    avatar.fills = [paintOf('surface/raised-strong')];
    avatar.appendChild(await createText(initials, 'Caption', 'text/floodlight', 'CENTER'));
    row.appendChild(avatar);
  }

  async buildMatchDetails(section, x, y) {
    const screen = this.createScreen(section, 'Match · Finished, vote open', x, y);
    const content = this.createScrollContent(screen);

    const top = createAutoLayout('HORIZONTAL', 'Top bar');
    top.primaryAxisAlignItems = 'SPACE_BETWEEN';
    top.counterAxisAlignItems = 'CENTER';
    appendFilling(content, top);
    const spacer = createAutoLayout('HORIZONTAL', 'Spacer');
    spacer.resize(40, 40);
    spacer.primaryAxisSizingMode = 'FIXED';
    spacer.counterAxisSizingMode = 'FIXED';
    top.appendChild(spacer);
    top.appendChild(await createText('دوري أبطال أوروبا · الجولة 5', 'Label/S', 'text/muted', 'CENTER'));
    const back = createAutoLayout('HORIZONTAL', 'Back');
    back.resize(40, 40);
    back.primaryAxisSizingMode = 'FIXED';
    back.counterAxisSizingMode = 'FIXED';
    back.primaryAxisAlignItems = 'CENTER';
    back.counterAxisAlignItems = 'CENTER';
    back.cornerRadius = 20;
    back.fills = [paintOf('surface/raised')];
    back.appendChild(createIcon(BACK_ARROW, '#F3F6EF', 20));
    top.appendChild(back);

    const board = await this.createSectionCard('Scoreboard');
    board.counterAxisAlignItems = 'CENTER';
    appendFilling(content, board);
    const teams = createAutoLayout('HORIZONTAL', 'Teams');
    teams.primaryAxisAlignItems = 'SPACE_BETWEEN';
    teams.counterAxisAlignItems = 'CENTER';
    appendFilling(board, teams);
    const away = await createTeamBlock('Away', 'إنتر', 'INT');
    const home = await createTeamBlock('Home', 'أتلتيكو مدريد', 'ATM');
    const score = createAutoLayout('HORIZONTAL', 'Score', 12);
    score.counterAxisAlignItems = 'CENTER';
    score.appendChild(await createDigits('1', 'text/floodlight', 56));
    score.appendChild(await createDigits('-', 'text/faint', 36));
    score.appendChild(await createDigits('2', 'text/floodlight', 56));
    teams.appendChild(away.block);
    teams.appendChild(score);
    teams.appendChild(home.block);
    board.appendChild(await createText('انتهت', 'Label/S', 'text/muted', 'CENTER'));

    const mine = await this.createSectionCard('My prediction');
    appendFilling(content, mine);
    const mineRow = createAutoLayout('HORIZONTAL', 'Row');
    mineRow.primaryAxisAlignItems = 'SPACE_BETWEEN';
    mineRow.counterAxisAlignItems = 'CENTER';
    appendFilling(mine, mineRow);
    mineRow.appendChild(await createPill('+1 نقطة', 'accent/on-scoreboard', 'accent/scoreboard', null));
    mineRow.appendChild(await createText('توقعك: أتلتيكو يكسب 2-0', 'Title/M', 'text/floodlight'));
    appendFilling(mine, await createText('ليه؟ جبت الفايز صح، بس النتيجة لأ.', 'Body/M', 'text/muted'));

    appendFilling(content, await this.createGroupTitle('صحابك توقعوا'));
    const friends = await this.createSectionCard('Friends');
    appendFilling(content, friends);
    await this.addFriendRow(friends, 'م ع', 'محمد عادل', 'أتلتيكو يكسب 2-1', '+3', true);
    await this.addFriendRow(friends, 'ي ح', 'يوسف حسن', 'إنتر يكسب 1-0', '0', false);
    await this.addFriendRow(friends, 'ك س', 'كريم سامي', 'تعادل 1-1', '0', false);

    const vote = await this.createSectionCard('Man of the Match', 'accent/scoreboard');
    appendFilling(content, vote);
    const voteHead = createAutoLayout('HORIZONTAL', 'Head');
    voteHead.primaryAxisAlignItems = 'SPACE_BETWEEN';
    voteHead.counterAxisAlignItems = 'CENTER';
    appendFilling(vote, voteHead);
    const timer = await createDigits('42:10', 'accent/scoreboard', 24);
    timer.name = 'Closes in';
    voteHead.appendChild(timer);
    voteHead.appendChild(await createText('صوّت لرجل الماتش', 'Title/M', 'text/floodlight'));
    appendFilling(vote, await createText('التصويت بيقفل بعد ساعة من صفارة النهاية، والنتيجة بتظهر بعد ما يقفل.', 'Caption', 'text/muted'));
    const candidates = createAutoLayout('HORIZONTAL', 'Candidates', 8);
    candidates.layoutWrap = 'WRAP';
    candidates.counterAxisSpacing = 8;
    candidates.primaryAxisAlignItems = 'MAX';
    appendFilling(vote, candidates);
    for (const [player, selected] of [['أوبلاك', false], ['لاوتارو', false], ['خوليان ألفاريز', false], ['جريزمان', true], ['باريلا', false]]) {
      const chip = findVariant(this.c.chip, selected ? 'state=Selected' : 'state=Default').createInstance();
      chip.name = `Candidate · ${player}`;
      candidates.appendChild(chip);
      chip.setProperties({ [this.keys.chip]: player });
    }
    appendFilling(vote, await createText('صوّتّ لجريزمان · تقدر تغيّر صوتك لحد ما التصويت يقفل', 'Caption', 'state/goal'));

    this.addNav(screen, 'Matches');
    this.finishScrolling(screen, 1);
    return screen;
  }

  async buildTabSkeleton(section, name, active, title, blocks, x, y) {
    const screen = this.createScreen(section, name, x, y);
    const content = this.createScrollContent(screen);
    appendFilling(content, await this.createHeader(title, false));
    for (const block of blocks) {
      if (block.label) {
        appendFilling(content, await this.createGroupTitle(block.label));
      } else {
        const bar = figma.createRectangle();
        bar.name = 'Skeleton';
        bar.resize(342, block.height);
        bar.fills = [paintOf('surface/raised')];
        bar.cornerRadius = 14;
        appendFilling(content, bar);
        bar.layoutSizingHorizontal = 'FILL';
      }
    }
    appendFilling(content, await createText('التصميم الكامل للتاب ده في الخطوة الجاية', 'Caption', 'text/faint', 'CENTER'));
    this.addNav(screen, active);
    this.finishScrolling(screen, 1);
    return screen;
  }

  // ---- battle mode ----

  addPitch(screen, lights) {
    const pitch = findVariant(this.c.background, `lights=${lights}`).createInstance();
    pitch.name = 'Background';
    screen.appendChild(pitch);
    pitch.x = 0;
    pitch.y = 0;
    return pitch;
  }

  async addArenaTopBar(screen) {
    const exit = createAutoLayout('HORIZONTAL', 'Exit arena', 6);
    exit.counterAxisAlignItems = 'CENTER';
    setPadding(exit, 8, 12);
    exit.cornerRadius = 999;
    exit.fills = [paintOf('surface/raised')];
    exit.appendChild(await createText('خروج', 'Label/S', 'text/floodlight'));
    exit.appendChild(createIcon(BACK_ARROW, '#F3F6EF', 18));
    screen.appendChild(exit);
    exit.x = 366 - exit.width;
    exit.y = 84;
    const rank = await createPill('#42 الأسبوع ده', 'accent/scoreboard', 'surface/raised', null);
    rank.name = 'My battle rank';
    screen.appendChild(rank);
    rank.x = 24;
    rank.y = 88;
  }

  async addArenaTitle(screen, opacity) {
    const title = await createText('الملعب', 'Display/XL', 'text/floodlight', 'CENTER');
    title.name = 'Title';
    screen.appendChild(title);
    title.x = (390 - title.width) / 2;
    title.y = 168;
    title.opacity = opacity;
    const sub = await createText('ماتش أسئلة لايف قدام حد حقيقي.. ولو مفيش حد، بوت متعلّم عليه.', 'Body/M', 'text/muted', 'CENTER');
    sub.name = 'Subtitle';
    screen.appendChild(sub);
    sub.resize(300, sub.height);
    sub.textAutoResize = 'HEIGHT';
    sub.x = 45;
    sub.y = 236;
    sub.opacity = opacity;
  }

  async addRecentResults(screen) {
    const recent = createAutoLayout('VERTICAL', 'Recent battles', 8);
    recent.counterAxisAlignItems = 'MAX';
    screen.appendChild(recent);
    fixWidth(recent, 342);
    appendFilling(recent, await this.createGroupTitle('آخر ماتشاتك'));
    for (const [result, line] of [['فوز', 'قدام كريم سامي · بازر + خزنة + الهجمة'], ['خسارة', 'قدام لاعب عشوائي · التشكيلة + المزاد'], ['فوز', 'قدام بوت · كارير + مين اللاعب']]) {
      const row = createAutoLayout('HORIZONTAL', `Battle · ${result}`);
      row.primaryAxisAlignItems = 'SPACE_BETWEEN';
      row.counterAxisAlignItems = 'CENTER';
      setPadding(row, 12, 14);
      row.fills = [paintOf('bg/stand')];
      bindRadius(row, 'radius/md');
      appendFilling(recent, row);
      const won = result === 'فوز';
      row.appendChild(await createPill(result, won ? 'state/goal' : 'state/red-card', 'surface/raised', won ? 'state/goal' : 'state/red-card'));
      row.appendChild(await createText(line, 'Label/S', 'text/floodlight'));
    }
    recent.x = 24;
    recent.y = 340;
    return recent;
  }

  async addArenaActions(screen) {
    const actions = createAutoLayout('VERTICAL', 'Actions', 12);
    actions.counterAxisAlignItems = 'CENTER';
    screen.appendChild(actions);
    fixWidth(actions, 342);
    const play = findVariant(this.c.primary, 'state=Default').createInstance();
    play.name = 'Play now';
    appendFilling(actions, play);
    play.setProperties({ [this.keys.primary]: 'العب دلوقتي' });
    const room = this.c.secondary.createInstance();
    room.name = 'Friends room';
    appendFilling(actions, room);
    room.setProperties({ [this.keys.secondary]: 'أوضة صحاب' });
    const code = await createText('معاك كود؟ ادخل أوضة', 'Label/S', 'accent/scoreboard', 'CENTER');
    code.name = 'Join with code';
    appendFilling(actions, code);
    actions.x = 24;
    actions.y = 844 - 34 - actions.height;
    return actions;
  }

  async buildArenaTunnel(section, x, y) {
    const screen = this.createScreen(section, 'Arena · Tunnel', x, y);
    this.addPitch(screen, 'Off');
    await this.addArenaTitle(screen, 0);
    return screen;
  }

  async buildArenaHome(section, x, y) {
    const screen = this.createScreen(section, 'Arena · Home', x, y);
    this.addPitch(screen, 'On');
    await this.addArenaTopBar(screen);
    await this.addArenaTitle(screen, 1);
    await this.addRecentResults(screen);
    await this.addArenaActions(screen);
    return screen;
  }

  async buildArenaSearching(section, home, x, y) {
    const screen = home.clone();
    section.appendChild(screen);
    screen.name = 'Arena · Searching';
    screen.x = x;
    screen.y = y;
    const actions = screen.findOne(n => n.name === 'Actions');
    for (const child of [...actions.children]) child.remove();
    const searching = await this.createSectionCard('Searching', 'accent/scoreboard');
    searching.counterAxisAlignItems = 'CENTER';
    appendFilling(actions, searching);
    searching.appendChild(await createDigits('00:12', 'accent/scoreboard', 36));
    appendFilling(searching, await createText('بندوّر على خصم…', 'Title/M', 'text/floodlight', 'CENTER'));
    appendFilling(searching, await createText('لو مفيش حد خلال 20 ثانية هتلعب قدام بوت (مكتوب عليه إنه بوت).', 'Caption', 'text/muted', 'CENTER'));
    const cancel = await createText('إلغاء', 'Label/Button', 'text/muted', 'CENTER');
    cancel.name = 'Cancel search';
    appendFilling(actions, cancel);
    actions.y = 844 - 34 - actions.height;
    return screen;
  }

  async buildArenaLeaveSheet(section, searching, x, y) {
    const screen = searching.clone();
    section.appendChild(screen);
    screen.name = 'Arena · Leave while searching';
    screen.x = x;
    screen.y = y;
    const dim = figma.createRectangle();
    dim.name = 'Dim';
    dim.resize(390, 844);
    dim.fills = [{ type: 'SOLID', color: { r: 0, g: 0, b: 0 }, opacity: 0.62 }];
    screen.appendChild(dim);
    const sheet = createAutoLayout('VERTICAL', 'Sheet', 14);
    sheet.counterAxisAlignItems = 'CENTER';
    sheet.paddingTop = 14;
    sheet.paddingBottom = 40;
    sheet.paddingLeft = sheet.paddingRight = 24;
    sheet.fills = [paintOf('bg/stand')];
    sheet.topLeftRadius = sheet.topRightRadius = 24;
    screen.appendChild(sheet);
    fixWidth(sheet, 390);
    const grabber = figma.createRectangle();
    grabber.name = 'Grabber';
    grabber.resize(40, 4);
    grabber.cornerRadius = 2;
    grabber.fills = [paintOf('line/edge')];
    sheet.appendChild(grabber);
    appendFilling(sheet, await createText('هتلغي البحث عن خصم؟', 'Display/M', 'text/floodlight', 'CENTER'));
    appendFilling(sheet, await createText('لو خرجت دلوقتي هنوقف البحث، وتقدر ترجع تدوّر في أي وقت.', 'Body/M', 'text/muted', 'CENTER'));
    const keep = findVariant(this.c.primary, 'state=Default').createInstance();
    keep.name = 'Keep searching';
    appendFilling(sheet, keep);
    keep.setProperties({ [this.keys.primary]: 'كمّل دوّر' });
    const leave = this.c.secondary.createInstance();
    leave.name = 'Leave arena';
    appendFilling(sheet, leave);
    leave.setProperties({ [this.keys.secondary]: 'أيوه، اخرج' });
    sheet.x = 0;
    sheet.y = 844 - sheet.height;
    return screen;
  }
}

// ---------- prototype ----------

const smartAnimate = duration => ({ type: 'SMART_ANIMATE', easing: { type: 'EASE_OUT' }, duration });
const dissolve = { type: 'DISSOLVE', easing: { type: 'EASE_OUT' }, duration: 0.2 };
const pushForward = { type: 'SLIDE_IN', direction: 'RIGHT', matchLayers: false, easing: { type: 'EASE_OUT' }, duration: 0.3 };

// A missing hotspot or a refused interaction is a warning, not a failed build: the screens still count.
async function navigateOnTap(node, destination, transition) {
  if (!node) {
    warnings.push(`no hotspot for → ${destination.name}`);
    return;
  }
  try {
    await node.setReactionsAsync([
      { trigger: { type: 'ON_CLICK' }, actions: [{ type: 'NODE', destinationId: destination.id, navigation: 'NAVIGATE', transition }] },
    ]);
  } catch (error) {
    warnings.push(`${node.name} → ${destination.name}: ${error.message}`);
  }
}

async function navigateAfter(node, seconds, destination, transition) {
  await node.setReactionsAsync([
    { trigger: { type: 'AFTER_TIMEOUT', timeout: seconds }, actions: [{ type: 'NODE', destinationId: destination.id, navigation: 'NAVIGATE', transition }] },
  ]);
}

async function goBackOnTap(node) {
  await node.setReactionsAsync([{ trigger: { type: 'ON_CLICK' }, actions: [{ type: 'BACK' }] }]);
}

async function wireNav(screen, tabs, arenaEntry) {
  const nav = screen.findOne(n => n.name === 'Nav');
  for (const [tab, destination] of Object.entries(tabs)) {
    if (destination && destination !== screen) await navigateOnTap(nav.findOne(n => n.name === `Tab · ${tab}`), destination, dissolve);
  }
  await navigateOnTap(nav.findOne(n => n.name === 'Arena button'), arenaEntry, dissolve);
}

// ---------- battle games: shared pieces (Flow 4–6) ----------

const FLOW_4 = 'Flow 4 · الماتش (مشترك)';
const FLOW_5 = 'Flow 5 · إكس أو 3×3';
const FLOW_6 = 'Flow 6 · البازر';
const BUILT_GAME_COMPONENTS = [
  'Battle / Top bar',
  'Battle / Answer bar',
  'Grid / Cell',
  'Background / Studio',
  'Background / Tactics board',
];

// The opponent is blue on every screen: amber and blue differ in lightness too, so colour-blind players tell them apart.
async function ensurePlayerColors() {
  const collection = (await figma.variables.getLocalVariableCollectionsAsync()).find(c => c.name === 'Color');
  if (!collection) throw new Error('Missing variable collection "Color": run this in the The Game design file');
  const existing = new Set((await figma.variables.getLocalVariablesAsync('COLOR')).map(v => v.name));
  const modeId = collection.modes[0].modeId;
  const colors = [
    ['player/rival', [0.357, 0.722, 1], ['FRAME_FILL', 'SHAPE_FILL', 'TEXT_FILL', 'STROKE_COLOR'], 'The opponent, on every battle screen (me = accent/scoreboard)'],
    ['player/on-rival', [0.016, 0.071, 0.122], ['TEXT_FILL', 'SHAPE_FILL'], 'Text and icons on the rival blue'],
  ];
  for (const [name, [r, g, b], scopes, description] of colors) {
    if (existing.has(name)) continue;
    const variable = figma.variables.createVariable(name, collection, 'COLOR');
    variable.setValueForMode(modeId, { r, g, b, a: 1 });
    variable.scopes = scopes;
    variable.description = description;
  }
}

async function createCircleLabel(name, size, characters, textColor, strokeColor) {
  const circle = createAutoLayout('HORIZONTAL', name);
  circle.resize(size, size);
  circle.primaryAxisSizingMode = 'FIXED';
  circle.counterAxisSizingMode = 'FIXED';
  circle.primaryAxisAlignItems = 'CENTER';
  circle.counterAxisAlignItems = 'CENTER';
  circle.cornerRadius = size / 2;
  circle.fills = [paintOf('surface/raised-strong')];
  if (strokeColor) {
    circle.strokes = [paintOf(strokeColor)];
    circle.strokeWeight = 2;
  }
  const text = await createText(characters, 'Caption', textColor, 'CENTER');
  text.name = 'Initials';
  circle.appendChild(text);
  return circle;
}

async function createBattlePlayer(side, isActive) {
  const isMe = side === 'Me';
  const color = isMe ? 'accent/scoreboard' : 'player/rival';
  const block = createAutoLayout('HORIZONTAL', `Player · ${side}`, 10);
  block.counterAxisAlignItems = 'CENTER';
  const avatar = await createCircleLabel('Avatar', 40, isMe ? 'أس' : 'ك س', color, isActive ? color : null);
  const texts = createAutoLayout('VERTICAL', 'Texts', 2);
  texts.counterAxisAlignItems = isMe ? 'MAX' : 'MIN';
  const name = await createText(isMe ? 'أنت' : 'كريم سامي', 'Caption', 'text/muted', isMe ? 'RIGHT' : 'LEFT');
  name.name = 'Name';
  const score = await createDigits('0', color, 24);
  score.name = 'Score';
  texts.appendChild(name);
  texts.appendChild(score);
  // RTL: I sit on the right with my avatar outermost; the opponent mirrors it on the left.
  if (isMe) {
    block.appendChild(texts);
    block.appendChild(avatar);
  } else {
    block.appendChild(avatar);
    block.appendChild(texts);
  }
  return { block, score };
}

async function buildBattleBar(page) {
  const variants = [];
  const linked = [];
  for (const turn of ['None', 'Me', 'Rival']) {
    const bar = figma.createComponent();
    bar.name = `turn=${turn}`;
    bar.layoutMode = 'HORIZONTAL';
    bar.resize(390, 120);
    bar.primaryAxisSizingMode = 'FIXED';
    bar.counterAxisSizingMode = 'FIXED';
    bar.primaryAxisAlignItems = 'SPACE_BETWEEN';
    bar.counterAxisAlignItems = 'MIN';
    bar.paddingTop = 52;
    bar.paddingLeft = bar.paddingRight = 20;
    bar.fills = [];
    const rival = await createBattlePlayer('Rival', turn === 'Rival');
    const center = createAutoLayout('VERTICAL', 'Game', 6);
    center.counterAxisAlignItems = 'CENTER';
    const game = await createText('البازر', 'Label/Button', 'text/floodlight', 'CENTER');
    game.name = 'Game name';
    const round = await createText('الجولة 1 من 3', 'Caption', 'text/muted', 'CENTER');
    round.name = 'Round';
    const dots = createAutoLayout('HORIZONTAL', 'Segments', 4);
    for (let index = 0; index < 3; index++) {
      const dot = figma.createRectangle();
      dot.name = `Segment ${index + 1}`;
      dot.resize(16, 4);
      dot.cornerRadius = 2;
      dot.fills = [paintOf(index === 0 ? 'accent/scoreboard' : 'line/edge')];
      dots.appendChild(dot);
    }
    center.appendChild(game);
    center.appendChild(round);
    center.appendChild(dots);
    const me = await createBattlePlayer('Me', turn === 'Me');
    bar.appendChild(rival.block);
    bar.appendChild(center);
    bar.appendChild(me.block);
    variants.push(bar);
    linked.push({ game, round, meScore: me.score, rivalScore: rival.score });
  }
  const set = figma.combineAsVariants(variants, page);
  set.name = 'Battle / Top bar';
  set.description = 'Every battle screen: me on the right (amber), the opponent on the left (blue), the game and round in the middle. turn = whose move it is (a ring on the avatar). Segment dots: recolor per segment.';
  const keys = {
    game: set.addComponentProperty('Game', 'TEXT', 'البازر'),
    round: set.addComponentProperty('Round', 'TEXT', 'الجولة 1 من 3'),
    meScore: set.addComponentProperty('My score', 'TEXT', '0'),
    rivalScore: set.addComponentProperty('Rival score', 'TEXT', '0'),
  };
  for (const nodes of linked) {
    for (const [field, node] of Object.entries(nodes)) node.componentPropertyReferences = { characters: keys[field] };
  }
  set.layoutMode = 'VERTICAL';
  set.itemSpacing = 24;
  setPadding(set, 24, 24);
  set.fills = [paintOf('bg/pitch-night')];
  return set;
}

async function buildAnswerBar() {
  const bar = figma.createComponent();
  bar.name = 'Battle / Answer bar';
  bar.description = 'Typed answers only, never suggestions (ADR-0021). The server judges; the bar shows its timer (server deadline) and the prompt of the cell or question.';
  bar.layoutMode = 'VERTICAL';
  bar.itemSpacing = 10;
  bar.paddingTop = 14;
  bar.paddingBottom = 34;
  bar.paddingLeft = bar.paddingRight = 24;
  fixWidth(bar, 390);
  bar.fills = [paintOf('bg/stand')];
  bar.strokes = [paintOf('line/edge')];
  bar.strokeTopWeight = 1;
  bar.strokeBottomWeight = bar.strokeLeftWeight = bar.strokeRightWeight = 0;

  const head = createAutoLayout('HORIZONTAL', 'Head');
  head.primaryAxisAlignItems = 'SPACE_BETWEEN';
  head.counterAxisAlignItems = 'CENTER';
  appendFilling(bar, head);
  const timer = await createDigits('00:14', 'accent/scoreboard', 18);
  timer.name = 'Timer';
  const prompt = await createText('يوفنتوس × فرنسا', 'Body/M', 'text/floodlight');
  prompt.name = 'Prompt';
  head.appendChild(timer);
  head.appendChild(prompt);

  const track = createAutoLayout('HORIZONTAL', 'Time track');
  track.primaryAxisAlignItems = 'MAX';
  // resize() resets sizing to fixed, so size first and fill after.
  track.resize(342, 4);
  appendFilling(bar, track);
  track.cornerRadius = 2;
  track.fills = [paintOf('line/pitch')];
  const left = figma.createRectangle();
  left.name = 'Time left';
  left.resize(240, 4);
  left.cornerRadius = 2;
  left.fills = [paintOf('accent/scoreboard')];
  track.appendChild(left);

  const row = createAutoLayout('HORIZONTAL', 'Input row', 8);
  appendFilling(bar, row);
  const send = createAutoLayout('HORIZONTAL', 'Send');
  send.resize(76, 52);
  send.primaryAxisSizingMode = 'FIXED';
  send.counterAxisSizingMode = 'FIXED';
  send.primaryAxisAlignItems = 'CENTER';
  send.counterAxisAlignItems = 'CENTER';
  bindRadius(send, 'radius/md');
  send.fills = [paintOf('accent/scoreboard')];
  send.appendChild(await createText('ابعت', 'Label/Button', 'accent/on-scoreboard', 'CENTER'));
  row.appendChild(send);
  const input = createAutoLayout('HORIZONTAL', 'Input');
  input.primaryAxisAlignItems = 'MAX';
  input.counterAxisAlignItems = 'CENTER';
  input.paddingLeft = input.paddingRight = 16;
  input.fills = [paintOf('surface/raised')];
  input.strokes = [paintOf('accent/scoreboard')];
  input.strokeWeight = 1.5;
  bindRadius(input, 'radius/md');
  input.resize(258, 52);
  row.appendChild(input);
  input.layoutSizingHorizontal = 'FILL';
  const value = await createText('بوجبا', 'Body/L', 'text/floodlight');
  value.name = 'Value';
  input.appendChild(value);

  const skip = await createText('عدّي الدور', 'Label/S', 'text/muted', 'CENTER');
  skip.name = 'Skip';
  appendFilling(bar, skip);

  const keys = {
    prompt: bar.addComponentProperty('Prompt', 'TEXT', 'يوفنتوس × فرنسا'),
    value: bar.addComponentProperty('Value', 'TEXT', 'بوجبا'),
    timer: bar.addComponentProperty('Timer', 'TEXT', '00:14'),
    skip: bar.addComponentProperty('Show skip', 'BOOLEAN', true),
  };
  prompt.componentPropertyReferences = { characters: keys.prompt };
  value.componentPropertyReferences = { characters: keys.value };
  timer.componentPropertyReferences = { characters: keys.timer };
  skip.componentPropertyReferences = { visible: keys.skip };
  return bar;
}

const GRID_CELL_LOOKS = {
  Empty: { fill: 'surface/raised', stroke: 'line/edge', strokeWeight: 1, text: 'text/floodlight', top: '' },
  Selected: { fill: 'surface/raised-strong', stroke: 'accent/scoreboard', strokeWeight: 2, text: 'accent/scoreboard', top: 'اخترتها', glow: [1, 0.7, 0.1, 0.35] },
  Mine: { fill: 'accent/scoreboard', text: 'accent/on-scoreboard', top: 'أنت' },
  Win: { fill: 'accent/scoreboard', text: 'accent/on-scoreboard', top: 'أنت', glow: [1, 0.7, 0.1, 0.6] },
  Rival: { fill: 'player/rival', text: 'player/on-rival', top: 'كريم' },
  Missed: { fill: 'surface/raised', stroke: 'state/red-card', strokeWeight: 2, text: 'state/red-card', top: 'غلط' },
  Sample: { stroke: 'line/edge', strokeWeight: 1, dashed: true, text: 'text/muted', top: 'مثلاً' },
};

async function buildGridCell(page) {
  const variants = [];
  for (const [state, look] of Object.entries(GRID_CELL_LOOKS)) {
    const cell = figma.createComponent();
    cell.name = `state=${state}`;
    cell.layoutMode = 'VERTICAL';
    cell.primaryAxisAlignItems = 'CENTER';
    cell.counterAxisAlignItems = 'CENTER';
    cell.itemSpacing = 2;
    cell.resize(86, 86);
    cell.primaryAxisSizingMode = 'FIXED';
    cell.counterAxisSizingMode = 'FIXED';
    cell.cornerRadius = 12;
    cell.fills = look.fill ? [paintOf(look.fill)] : [];
    if (look.stroke) {
      cell.strokes = [paintOf(look.stroke)];
      cell.strokeWeight = look.strokeWeight;
      if (look.dashed) cell.dashPattern = [4, 4];
    }
    if (look.glow) {
      const [r, g, b, a] = look.glow;
      cell.effects = [{ type: 'DROP_SHADOW', color: { r, g, b, a }, offset: { x: 0, y: 0 }, radius: 16, spread: 0, visible: true, blendMode: 'NORMAL' }];
    }
    const top = await createText(look.top || ' ', 'Caption', look.text, 'CENTER');
    top.name = 'Top';
    top.fontSize = 10;
    const label = await createText(state === 'Empty' ? ' ' : state === 'Selected' ? '؟' : 'بنزيما', 'Label/S', look.text, 'CENTER');
    label.name = 'Label';
    cell.appendChild(top);
    cell.appendChild(label);
    variants.push(cell);
  }
  const set = figma.combineAsVariants(variants, page);
  set.name = 'Grid / Cell';
  set.description = 'One cell of إكس أو. Mine = amber, Rival = blue, Missed = a wrong answer just now (DEC-60), Sample = a right answer shown in an empty cell after the round (revealAnswersAtEnd).';
  const keys = { top: set.addComponentProperty('Top', 'TEXT', 'أنت'), label: set.addComponentProperty('Label', 'TEXT', 'بنزيما') };
  for (const variant of set.children) {
    variant.findOne(n => n.name === 'Top').componentPropertyReferences = { characters: keys.top };
    variant.findOne(n => n.name === 'Label').componentPropertyReferences = { characters: keys.label };
  }
  set.layoutMode = 'HORIZONTAL';
  set.itemSpacing = 16;
  setPadding(set, 24, 24);
  set.fills = [paintOf('bg/pitch-night')];
  return set;
}

// The game worlds are drawn as SVG so they stay editable vectors, never pictures.
const STUDIO_MODES = {
  Play: { tint: '255,244,214', beam: 0.09, wall: 0.05, led: 0.10, ring: 0.06 },
  Buzz: { tint: '255,178,26', beam: 0.18, wall: 0.11, led: 0.24, ring: 0.16 },
  Wrong: { tint: '240,68,58', beam: 0.14, wall: 0.08, led: 0.18, ring: 0.12 },
  Win: { tint: '47,211,107', beam: 0.15, wall: 0.09, led: 0.20, ring: 0.14 },
};

function studioSvg({ tint, beam, wall, led, ring }) {
  const color = `rgb(${tint})`;
  const lamps = [40, 92, 144, 195, 246, 298, 350]
    .map(x => `<circle cx="${x}" cy="40" r="5" fill="${color}" fill-opacity="${Math.min(1, beam * 5).toFixed(2)}"/>`)
    .join('');
  let dots = '';
  for (let row = 0; row < 12; row++) {
    const y = 616 + row * 20;
    const opacity = (led * ((row + 1) / 12)).toFixed(3);
    for (let column = 0; column < 20; column++) dots += `<circle cx="${10 + column * 20}" cy="${y}" r="1.6" fill="${color}" fill-opacity="${opacity}"/>`;
  }
  return `<svg width="390" height="844" viewBox="0 0 390 844" xmlns="http://www.w3.org/2000/svg">
<defs>
<radialGradient id="wall" cx="50%" cy="0%" r="75%"><stop offset="0" stop-color="${color}" stop-opacity="${wall}"/><stop offset="1" stop-color="${color}" stop-opacity="0"/></radialGradient>
<linearGradient id="beam" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${color}" stop-opacity="${beam}"/><stop offset="0.8" stop-color="${color}" stop-opacity="0"/></linearGradient>
</defs>
<rect width="390" height="844" fill="#060F0B"/>
<rect width="390" height="460" fill="url(#wall)"/>
<polygon points="78,40 92,40 300,844 110,844" fill="url(#beam)"/>
<polygon points="298,40 312,40 280,844 90,844" fill="url(#beam)"/>
<rect x="0" y="39" width="390" height="2" fill="#EEF3EA" fill-opacity="0.08"/>
${lamps}
<circle cx="195" cy="554" r="200" fill="none" stroke="${color}" stroke-opacity="${ring}"/>
<circle cx="195" cy="554" r="160" fill="none" stroke="${color}" stroke-opacity="${ring}"/>
<circle cx="195" cy="554" r="120" fill="none" stroke="${color}" stroke-opacity="${ring}" stroke-width="1.5"/>
${dots}
</svg>`;
}

const TACTICS_MODES = {
  Play: { chalk: 0.07, me: 0.35, rival: 0.35 },
  Show: { chalk: 0.16, me: 0.7, rival: 0.7 },
  Win: { chalk: 0.1, me: 0.9, rival: 0.35 },
};

function tacticsSvg({ chalk, me, rival }) {
  const stroke = `stroke="#EEF3EA" stroke-opacity="${chalk}" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" fill="none"`;
  return `<svg width="390" height="844" viewBox="0 0 390 844" xmlns="http://www.w3.org/2000/svg">
<rect width="390" height="844" fill="#0A1712"/>
<rect x="10.5" y="10.5" width="369" height="823" rx="20" fill="none" stroke="#EEF3EA" stroke-opacity="0.06"/>
<path d="M44 142 l22 22 M66 142 l-22 22" ${stroke}/>
<circle cx="334" cy="118" r="13" ${stroke}/>
<path d="M312 612 l20 20 M332 612 l-20 20" ${stroke}/>
<circle cx="66" cy="706" r="12" ${stroke}/>
<path d="M78 176 Q 160 96 296 124" ${stroke} stroke-dasharray="7 8"/>
<path d="M296 124 l-12 -8 M296 124 l-13 5" ${stroke}/>
<path d="M316 648 Q 220 730 96 700" ${stroke} stroke-dasharray="7 8"/>
<path d="M96 700 l12 -6 M96 700 l11 8" ${stroke}/>
<path d="M95 844 V 748 H 295 V 844" ${stroke}/>
<path d="M150 748 A 45 45 0 0 1 240 748" ${stroke}/>
<circle cx="66" cy="176" r="7" fill="#FFB21A" fill-opacity="${me}"/>
<circle cx="180" cy="790" r="7" fill="#FFB21A" fill-opacity="${me}"/>
<circle cx="316" cy="648" r="7" fill="#5BB8FF" fill-opacity="${rival}"/>
<circle cx="250" cy="806" r="7" fill="#5BB8FF" fill-opacity="${rival}"/>
</svg>`;
}

function buildWorld(page, setName, modes, svgOf, description) {
  const variants = [];
  for (const [mode, look] of Object.entries(modes)) {
    const world = figma.createComponent();
    world.name = `mode=${mode}`;
    world.resize(390, 844);
    world.clipsContent = true;
    world.fills = [];
    const art = figma.createNodeFromSvg(svgOf(look));
    art.name = 'Art';
    world.appendChild(art);
    art.x = 0;
    art.y = 0;
    variants.push(world);
  }
  const set = figma.combineAsVariants(variants, page);
  set.name = setName;
  set.description = description;
  set.layoutMode = 'HORIZONTAL';
  set.itemSpacing = 40;
  setPadding(set, 32, 32);
  set.fills = [{ type: 'SOLID', color: { r: 0.12, g: 0.12, b: 0.12 } }];
  return set;
}

// ---------- battle games: screens ----------

class GameScreens {
  constructor(components) {
    this.c = components;
    this.keys = {
      bar: {
        game: findPropertyKey(components.bar, 'Game'),
        round: findPropertyKey(components.bar, 'Round'),
        meScore: findPropertyKey(components.bar, 'My score'),
        rivalScore: findPropertyKey(components.bar, 'Rival score'),
      },
      answer: {
        prompt: findPropertyKey(components.answer, 'Prompt'),
        value: findPropertyKey(components.answer, 'Value'),
        timer: findPropertyKey(components.answer, 'Timer'),
        skip: findPropertyKey(components.answer, 'Show skip'),
      },
      cell: { top: findPropertyKey(components.cell, 'Top'), label: findPropertyKey(components.cell, 'Label') },
      primary: findPropertyKey(components.primary, 'Label'),
      secondary: findPropertyKey(components.secondary, 'Label'),
      banner: { title: findPropertyKey(components.banner, 'Title'), body: findPropertyKey(components.banner, 'Body') },
    };
  }

  createScreen(section, name, column) {
    const screen = figma.createFrame();
    screen.name = name;
    screen.resize(390, 844);
    screen.clipsContent = true;
    screen.fills = [paintOf('bg/pitch-night')];
    section.appendChild(screen);
    screen.x = 80 + column * 470;
    screen.y = 120;
    return screen;
  }

  addWorld(screen, set, variantName) {
    const world = findVariant(set, variantName).createInstance();
    world.name = 'World';
    screen.appendChild(world);
    world.x = 0;
    world.y = 0;
    return world;
  }

  addBar(screen, { turn = 'None', game, round, me = '1', rival = '0' }) {
    const bar = findVariant(this.c.bar, `turn=${turn}`).createInstance();
    bar.name = 'Top bar';
    screen.appendChild(bar);
    bar.x = 0;
    bar.y = 0;
    bar.setProperties({ [this.keys.bar.game]: game, [this.keys.bar.round]: round, [this.keys.bar.meScore]: me, [this.keys.bar.rivalScore]: rival });
    return bar;
  }

  addAnswerBar(screen, { prompt, value, timer, showSkip }) {
    const bar = this.c.answer.createInstance();
    bar.name = 'Answer bar';
    screen.appendChild(bar);
    bar.setProperties({ [this.keys.answer.prompt]: prompt, [this.keys.answer.value]: value, [this.keys.answer.timer]: timer, [this.keys.answer.skip]: showSkip });
    bar.x = 0;
    bar.y = 844 - bar.height;
    return bar;
  }

  async addCenteredText(screen, characters, style, color, y, width = 342) {
    const text = await createText(characters, style, color, 'CENTER');
    screen.appendChild(text);
    text.resize(width, text.height);
    text.textAutoResize = 'HEIGHT';
    text.x = (390 - width) / 2;
    text.y = y;
    return text;
  }

  addRedCard(screen, title, body, y) {
    const card = this.c.banner.createInstance();
    card.name = 'Red card';
    screen.appendChild(card);
    card.setProperties({ [this.keys.banner.title]: title, [this.keys.banner.body]: body });
    card.x = 24;
    card.y = y;
    return card;
  }

  addPrimary(screen, name, label, y) {
    const button = findVariant(this.c.primary, 'state=Default').createInstance();
    button.name = name;
    screen.appendChild(button);
    button.setProperties({ [this.keys.primary]: label });
    button.x = 24;
    button.y = y;
    return button;
  }

  addSecondary(screen, name, label, y) {
    const button = this.c.secondary.createInstance();
    button.name = name;
    screen.appendChild(button);
    button.setProperties({ [this.keys.secondary]: label });
    button.x = 24;
    button.y = y;
    return button;
  }

  async addPillAt(screen, label, textColor, dotColor, y) {
    const pill = await createPill(label, textColor, 'surface/raised', dotColor);
    screen.appendChild(pill);
    pill.x = (390 - pill.width) / 2;
    pill.y = y;
    return pill;
  }

  // ---- shared match screens ----

  async buildMatchFound(section) {
    const screen = this.createScreen(section, 'Battle · Opponent found', 0);
    this.addWorld(screen, this.c.pitch, 'lights=On');
    await this.addCenteredText(screen, 'لقينالك خصم!', 'Display/L', 'text/floodlight', 96);
    const versus = createAutoLayout('HORIZONTAL', 'Versus');
    versus.primaryAxisAlignItems = 'SPACE_BETWEEN';
    versus.counterAxisAlignItems = 'CENTER';
    screen.appendChild(versus);
    fixWidth(versus, 342);
    versus.x = 24;
    versus.y = 176;
    for (const [side, initials, name, rank, color] of [
      ['Rival', 'ك س', 'كريم سامي', '#57 الأسبوع ده', 'player/rival'],
      null,
      ['Me', 'أس', 'أنت', '#42 الأسبوع ده', 'accent/scoreboard'],
    ]) {
      if (!side) {
        versus.appendChild(await createDigits('VS', 'text/muted', 36));
        continue;
      }
      const card = createAutoLayout('VERTICAL', `Player · ${side}`, 8);
      card.counterAxisAlignItems = 'CENTER';
      const avatar = await createCircleLabel('Avatar', 84, initials, color, color);
      avatar.strokeWeight = 3;
      card.appendChild(avatar);
      card.appendChild(await createText(name, 'Title/M', 'text/floodlight', 'CENTER'));
      card.appendChild(await createText(rank, 'Caption', 'text/muted', 'CENTER'));
      versus.appendChild(card);
    }
    const games = createAutoLayout('VERTICAL', 'Games of this match', 12);
    games.counterAxisAlignItems = 'MAX';
    setPadding(games, 16, 16);
    games.fills = [paintOf('bg/stand')];
    games.strokes = [paintOf('line/edge')];
    games.strokeWeight = 1;
    bindRadius(games, 'radius/lg');
    screen.appendChild(games);
    fixWidth(games, 342);
    games.x = 24;
    games.y = 420;
    appendFilling(games, await createText('الماتش ده 3 فقرات', 'Label/S', 'text/muted'));
    for (const [no, name, rule, rounds] of [
      ['1', 'البازر', 'أول واحد يعرف يدوس ويجاوب', '3 جولات'],
      ['2', 'إكس أو', 'تلاتة في صف بلاعيبة تنفع للخانة', 'جولة'],
      ['3', 'الخزنة', 'افتح الكود قبل خصمك', 'جولة'],
    ]) {
      const row = createAutoLayout('HORIZONTAL', `Game ${no}`, 12);
      row.counterAxisAlignItems = 'CENTER';
      appendFilling(games, row);
      row.appendChild(await createText(rounds, 'Caption', 'text/muted', 'LEFT'));
      const texts = createAutoLayout('VERTICAL', 'Texts');
      texts.counterAxisAlignItems = 'MAX';
      row.appendChild(texts);
      texts.layoutSizingHorizontal = 'FILL';
      appendFilling(texts, await createText(name, 'Label/Button', 'text/floodlight'));
      appendFilling(texts, await createText(rule, 'Caption', 'text/muted'));
      const number = await createCircleLabel('Number', 32, no, 'accent/scoreboard', null);
      row.appendChild(number);
    }
    await this.addPillAt(screen, 'كريم جاهز', 'state/goal', 'state/goal', 712);
    this.addPrimary(screen, 'Ready', 'جاهز · 00:10', 844 - 34 - 56);
    return screen;
  }

  async buildBetweenGames(section) {
    const screen = this.createScreen(section, 'Battle · Next game (إكس أو)', 1);
    this.addWorld(screen, this.c.tactics, 'mode=Show');
    this.addBar(screen, { game: 'بين الفقرات', round: 'الفقرة 2 من 3', me: '1', rival: '0' });
    await this.addPillAt(screen, 'كسبت البازر · +1', 'state/goal', 'state/goal', 168);
    await this.addCenteredText(screen, 'الفقرة 2', 'Label/Button', 'accent/scoreboard', 212);
    await this.addCenteredText(screen, 'إكس أو', 'Display/XL', 'text/floodlight', 240);
    const mini = createAutoLayout('VERTICAL', 'Mini board', 6);
    screen.appendChild(mini);
    const pattern = [['player/rival', 'accent/scoreboard', 'surface/raised'], ['surface/raised', 'accent/scoreboard', 'surface/raised'], ['player/rival', 'accent/scoreboard', 'surface/raised']];
    for (const colors of pattern) {
      const row = createAutoLayout('HORIZONTAL', 'Row', 6);
      for (const color of colors) {
        const square = figma.createRectangle();
        square.resize(28, 28);
        square.cornerRadius = 6;
        square.fills = [paintOf(color)];
        row.appendChild(square);
      }
      mini.appendChild(row);
    }
    mini.x = (390 - mini.width) / 2;
    mini.y = 320;
    await this.addCenteredText(screen, 'كل خانة عايزة لاعب ينفع للصف والعمود مع بعض.\nتلاتة في صف واحد وتكسب الجولة.', 'Body/L', 'text/floodlight', 432);
    await this.addCenteredText(screen, 'جولة واحدة · 20 ثانية لكل دور · الإجابة بالكتابة', 'Caption', 'text/muted', 506);
    this.addSecondary(screen, 'Starts in', 'بتبدأ بعد 3', 844 - 34 - 56);
    return screen;
  }

  async buildBattleEnd(section) {
    const screen = this.createScreen(section, 'Battle · Final whistle', 2);
    this.addWorld(screen, this.c.pitch, 'lights=On');
    await this.addCenteredText(screen, 'صفارة النهاية', 'Label/S', 'text/muted', 96);
    await this.addCenteredText(screen, 'كسبت الماتش!', 'Display/XL', 'accent/scoreboard', 120);
    const score = createAutoLayout('HORIZONTAL', 'Score', 16);
    score.counterAxisAlignItems = 'CENTER';
    screen.appendChild(score);
    score.appendChild(await createDigits('1', 'player/rival', 56));
    score.appendChild(await createDigits('-', 'text/faint', 32));
    score.appendChild(await createDigits('2', 'accent/scoreboard', 56));
    score.x = (390 - score.width) / 2;
    score.y = 196;
    await this.addPillAt(screen, '+12 نقطة في ترتيب الماتشات', 'accent/scoreboard', null, 280);
    const list = createAutoLayout('VERTICAL', 'Games', 0);
    setPadding(list, 8, 16);
    list.fills = [paintOf('bg/stand')];
    list.strokes = [paintOf('line/edge')];
    list.strokeWeight = 1;
    bindRadius(list, 'radius/lg');
    screen.appendChild(list);
    fixWidth(list, 342);
    list.x = 24;
    list.y = 400;
    for (const [no, name, detail, result, color] of [
      ['1', 'البازر', 'جاوبت 2 من 3 قبله', 'كسبت', 'state/goal'],
      ['2', 'إكس أو', 'تلاتة في صف: بنزيما، جريزمان، بوجبا', 'كسبت', 'state/goal'],
      ['3', 'الخزنة', 'فتح الكود قبلك بـ 4 ثواني', 'خسرت', 'state/red-card'],
    ]) {
      const row = createAutoLayout('HORIZONTAL', `Game ${no}`, 12);
      row.counterAxisAlignItems = 'CENTER';
      row.paddingTop = row.paddingBottom = 12;
      appendFilling(list, row);
      row.appendChild(await createPill(result, color, 'surface/raised', color));
      const texts = createAutoLayout('VERTICAL', 'Texts');
      texts.counterAxisAlignItems = 'MAX';
      row.appendChild(texts);
      texts.layoutSizingHorizontal = 'FILL';
      appendFilling(texts, await createText(name, 'Label/Button', 'text/floodlight'));
      appendFilling(texts, await createText(detail, 'Caption', 'text/muted'));
      row.appendChild(await createCircleLabel('Number', 28, no, 'text/muted', null));
    }
    this.addPrimary(screen, 'Play again', 'ماتش تاني', 844 - 34 - 56 * 2 - 12 - 48);
    this.addSecondary(screen, 'Back to arena', 'رجوع للملعب', 844 - 34 - 56 - 48);
    await this.addCenteredText(screen, 'في سؤال غلط؟ بلّغ عنه', 'Label/S', 'text/muted', 844 - 34 - 24);
    return screen;
  }

  // ---- إكس أو ----

  async addGridBoard(screen, stage, y) {
    const rows = [['ريال مدريد', 'RMA'], ['برشلونة', 'BAR'], ['يوفنتوس', 'JUV']];
    const cols = [['البرازيل', 'BR'], ['فرنسا', 'FR'], ['الأرجنتين', 'AR']];
    const cells = { '0,0': ['Rival', 'كريم', 'مارسيلو'], '2,0': ['Rival', 'كريم', 'دانيلو'], '0,1': ['Mine', 'أنت', 'بنزيما'], '1,1': ['Mine', 'أنت', 'جريزمان'] };
    if (stage === 'rivalMissed') cells['1,0'] = ['Missed', 'غلط', 'كاكا'];
    if (stage === 'myTurn') cells['2,1'] = ['Selected', 'اخترتها', '؟'];
    if (stage === 'result') {
      for (const key of ['0,1', '1,1']) cells[key] = ['Win', 'أنت', cells[key][2]];
      cells['2,1'] = ['Win', 'أنت', 'بوجبا'];
      cells['1,0'] = ['Sample', 'مثلاً', 'نيمار'];
      cells['0,2'] = ['Sample', 'مثلاً', 'دي ماريا'];
      cells['1,2'] = ['Sample', 'مثلاً', 'ميسي'];
      cells['2,2'] = ['Sample', 'مثلاً', 'ديبالا'];
    }
    const board = createAutoLayout('VERTICAL', 'Board', 6);
    screen.appendChild(board);
    const header = createAutoLayout('HORIZONTAL', 'Columns', 6);
    board.appendChild(header);
    // RTL: the first column sits next to the row headers, on the right.
    for (const [name, code] of [...cols].reverse()) header.appendChild(await this.createCriterion(name, code, 86, 64));
    const corner = figma.createFrame();
    corner.name = 'Corner';
    corner.resize(64, 64);
    corner.fills = [];
    header.appendChild(corner);
    for (let r = 0; r < 3; r++) {
      const row = createAutoLayout('HORIZONTAL', `Row · ${rows[r][0]}`, 6);
      board.appendChild(row);
      for (let c = 2; c >= 0; c--) {
        const [state, top, label] = cells[`${r},${c}`] || ['Empty', ' ', ' '];
        const cell = findVariant(this.c.cell, `state=${state}`).createInstance();
        cell.name = `Cell · ${rows[r][0]} × ${cols[c][0]}`;
        row.appendChild(cell);
        cell.setProperties({ [this.keys.cell.top]: top, [this.keys.cell.label]: label });
      }
      row.appendChild(await this.createCriterion(rows[r][0], rows[r][1], 64, 86));
    }
    board.x = 24;
    board.y = y;
    return board;
  }

  async createCriterion(name, code, width, height) {
    const criterion = createAutoLayout('VERTICAL', `Criterion · ${name}`, 4);
    criterion.primaryAxisAlignItems = 'CENTER';
    criterion.counterAxisAlignItems = 'CENTER';
    criterion.resize(width, height);
    criterion.primaryAxisSizingMode = 'FIXED';
    criterion.counterAxisSizingMode = 'FIXED';
    criterion.appendChild(await createCircleLabel('Crest', 32, code, 'text/muted', null));
    criterion.appendChild(await createText(name, 'Caption', 'text/floodlight', 'CENTER'));
    return criterion;
  }

  async buildRps(section) {
    const screen = this.createScreen(section, 'إكس أو · Who starts', 0);
    this.addWorld(screen, this.c.tactics, 'mode=Play');
    this.addBar(screen, { game: 'إكس أو', round: 'مين يبدأ؟' });
    await this.addCenteredText(screen, 'مين يبدأ؟', 'Display/L', 'text/floodlight', 168);
    await this.addCenteredText(screen, 'حجرة، ورقة، مقص.. اللي يكسب يلعب الأول.', 'Body/L', 'text/muted', 222);
    const timer = await createDigits('00:05', 'accent/scoreboard', 32);
    screen.appendChild(timer);
    timer.x = (390 - timer.width) / 2;
    timer.y = 270;
    const choices = createAutoLayout('HORIZONTAL', 'Choices', 12);
    screen.appendChild(choices);
    const icons = {
      'حجرة': '<path d="M4.5 14.5 6.5 8l5-3.5 5.5 2 2.5 6-3 5.5H8z"/><path d="M9 11.5l2.5-1.5 2.5 1"/>',
      'ورقة': '<rect x="5" y="3" width="14" height="18" rx="2"/><path d="M9 8h6M9 12h6M9 16h4"/>',
      'مقص': '<circle cx="6" cy="6" r="3"/><circle cx="6" cy="18" r="3"/><path d="M20 4 8.12 15.88M14.47 14.48 20 20M8.12 8.12 12 12"/>',
    };
    // RTL: حجرة is read first, so it sits on the right.
    for (const name of ['مقص', 'ورقة', 'حجرة']) {
      const picked = name === 'ورقة';
      const choice = createAutoLayout('VERTICAL', `Choice · ${name}`, 12);
      choice.primaryAxisAlignItems = 'CENTER';
      choice.counterAxisAlignItems = 'CENTER';
      choice.resize(106, 150);
      choice.primaryAxisSizingMode = 'FIXED';
      choice.counterAxisSizingMode = 'FIXED';
      bindRadius(choice, 'radius/lg');
      choice.fills = [paintOf(picked ? 'surface/raised-strong' : 'surface/raised')];
      choice.strokes = [paintOf(picked ? 'accent/scoreboard' : 'line/edge')];
      choice.strokeWeight = picked ? 2 : 1;
      const icon = createIcon(icons[name], picked ? '#FFB21A' : '#F3F6EF', 48);
      icon.name = 'Icon';
      choice.appendChild(icon);
      choice.appendChild(await createText(name, 'Title/M', picked ? 'accent/scoreboard' : 'text/floodlight', 'CENTER'));
      choices.appendChild(choice);
    }
    choices.x = 24;
    choices.y = 380;
    await this.addPillAt(screen, 'كريم بيختار…', 'player/rival', 'player/rival', 560);
    await this.addCenteredText(screen, 'اختيارك مستخبي لحد ما الاتنين يختاروا. لو الوقت خلص، بنختارلك.', 'Caption', 'text/muted', 600);
    return screen;
  }

  async buildRpsResult(section) {
    const screen = this.createScreen(section, 'إكس أو · You start', 1);
    this.addWorld(screen, this.c.tactics, 'mode=Show');
    this.addBar(screen, { turn: 'Me', game: 'إكس أو', round: 'مين يبدأ؟' });
    const duel = createAutoLayout('HORIZONTAL', 'Picks');
    duel.primaryAxisAlignItems = 'SPACE_BETWEEN';
    duel.counterAxisAlignItems = 'CENTER';
    screen.appendChild(duel);
    fixWidth(duel, 342);
    for (const [side, pick, who, color, winner] of [
      ['Rival', 'حجرة', 'كريم', 'player/rival', false],
      null,
      ['Me', 'ورقة', 'أنت', 'accent/scoreboard', true],
    ]) {
      if (!side) {
        duel.appendChild(await createDigits('VS', 'text/muted', 28));
        continue;
      }
      const card = createAutoLayout('VERTICAL', `Pick · ${side}`, 10);
      card.primaryAxisAlignItems = 'CENTER';
      card.counterAxisAlignItems = 'CENTER';
      card.resize(140, 180);
      card.primaryAxisSizingMode = 'FIXED';
      card.counterAxisSizingMode = 'FIXED';
      bindRadius(card, 'radius/lg');
      card.fills = [paintOf(winner ? 'surface/raised-strong' : 'surface/raised')];
      card.strokes = [paintOf(winner ? 'accent/scoreboard' : 'line/edge')];
      card.strokeWeight = winner ? 2 : 1;
      if (!winner) card.opacity = 0.7;
      card.appendChild(await createText(pick, 'Display/M', color, 'CENTER'));
      card.appendChild(await createText(who, 'Caption', 'text/muted', 'CENTER'));
      duel.appendChild(card);
    }
    duel.x = 24;
    duel.y = 200;
    await this.addCenteredText(screen, 'أنت اللي هتبدأ!', 'Display/L', 'accent/scoreboard', 430);
    await this.addCenteredText(screen, 'الورقة بتلف الحجرة.', 'Body/L', 'text/muted', 486);
    this.addSecondary(screen, 'Starts in', 'اللعبة بتبدأ بعد 2', 844 - 34 - 56);
    return screen;
  }

  async buildRivalMissed(section) {
    const screen = this.createScreen(section, 'إكس أو · Opponent misses', 2);
    this.addWorld(screen, this.c.tactics, 'mode=Play');
    this.addBar(screen, { turn: 'Rival', game: 'إكس أو', round: 'الجولة 1 من 1' });
    const turn = await createPill('دور كريم · 00:11', 'player/rival', 'surface/raised', 'player/rival');
    screen.appendChild(turn);
    turn.x = 366 - turn.width;
    turn.y = 132;
    await this.addGridBoard(screen, 'rivalMissed', 184);
    this.addRedCard(screen, 'كريم قال كاكا.. غلط', 'كاكا مش إجابة لخانة برشلونة × البرازيل. الخانة لسه فاضية.', 548);
    this.addSecondary(screen, 'Your turn next', 'الدور جاي عليك…', 844 - 34 - 56);
    return screen;
  }

  async buildMyTurn(section) {
    const screen = this.createScreen(section, 'إكس أو · My turn', 3);
    this.addWorld(screen, this.c.tactics, 'mode=Play');
    this.addBar(screen, { turn: 'Me', game: 'إكس أو', round: 'الجولة 1 من 1' });
    const turn = await createPill('دورك', 'accent/on-scoreboard', 'accent/scoreboard', null);
    screen.appendChild(turn);
    turn.x = 366 - turn.width;
    turn.y = 132;
    await this.addGridBoard(screen, 'myTurn', 184);
    await this.addCenteredText(screen, 'لاعب واحد مينفعش يتقال مرتين في نفس اللوحة.', 'Caption', 'text/muted', 548);
    this.addAnswerBar(screen, { prompt: 'يوفنتوس × فرنسا', value: 'بوجبا', timer: '00:14', showSkip: true });
    return screen;
  }

  async buildRoundWon(section) {
    const screen = this.createScreen(section, 'إكس أو · Round won', 4);
    this.addWorld(screen, this.c.tactics, 'mode=Win');
    this.addBar(screen, { game: 'إكس أو', round: 'الجولة 1 من 1', me: '2' });
    await this.addGridBoard(screen, 'result', 140);
    const sheet = createAutoLayout('VERTICAL', 'Result sheet', 10);
    sheet.paddingTop = 20;
    sheet.paddingBottom = 34;
    sheet.paddingLeft = sheet.paddingRight = 24;
    sheet.fills = [paintOf('bg/stand')];
    sheet.topLeftRadius = sheet.topRightRadius = 24;
    screen.appendChild(sheet);
    fixWidth(sheet, 390);
    const head = createAutoLayout('HORIZONTAL', 'Head');
    head.primaryAxisAlignItems = 'SPACE_BETWEEN';
    head.counterAxisAlignItems = 'CENTER';
    appendFilling(sheet, head);
    head.appendChild(await createDigits('+13', 'accent/scoreboard', 24));
    head.appendChild(await createText('كسبت الجولة!', 'Display/M', 'accent/scoreboard'));
    appendFilling(sheet, await createText('تلاتة في صف فرنسا: بنزيما · جريزمان · بوجبا', 'Body/M', 'text/floodlight'));
    appendFilling(sheet, await createText('10 للجولة + 3 خانات. الخانات الفاضية فيها أمثلة لإجابات صح.', 'Caption', 'text/muted'));
    const next = findVariant(this.c.primary, 'state=Default').createInstance();
    next.name = 'Continue';
    appendFilling(sheet, next);
    next.setProperties({ [this.keys.primary]: 'كمّل' });
    appendFilling(sheet, await createText('في خانة شكلها غلط؟ بلّغ', 'Label/S', 'text/muted', 'CENTER'));
    sheet.x = 0;
    sheet.y = 844 - sheet.height;
    return screen;
  }

  // ---- البازر ----

  async addQuestionCard(screen, { revealed, hiddenCount, status, statusColor, highlight }) {
    const card = createAutoLayout('VERTICAL', 'Question', 16);
    setPadding(card, 20, 20);
    card.counterAxisAlignItems = 'MAX';
    card.fills = [paintOf('bg/stand')];
    card.strokes = [paintOf(highlight ? 'accent/scoreboard' : 'line/edge')];
    card.strokeWeight = highlight ? 1.5 : 1;
    bindRadius(card, 'radius/lg');
    screen.appendChild(card);
    fixWidth(card, 342);
    const head = createAutoLayout('HORIZONTAL', 'Head');
    head.primaryAxisAlignItems = 'SPACE_BETWEEN';
    head.counterAxisAlignItems = 'CENTER';
    appendFilling(card, head);
    head.appendChild(await createPill(status, statusColor, 'surface/raised', statusColor === 'text/muted' ? null : statusColor));
    const shown = 6 - hiddenCount;
    head.appendChild(await createText(`اتكشف ${shown} من 6`, 'Caption', 'text/muted'));
    // One text node for the revealed part keeps Arabic wrapping right to left; the hidden pieces are bars under it.
    const question = await createText(revealed, 'Title/M', 'text/floodlight');
    question.name = 'Revealed';
    question.fontSize = 24;
    appendFilling(card, question);
    const hidden = createAutoLayout('HORIZONTAL', 'Hidden pieces', 10);
    hidden.primaryAxisAlignItems = 'MAX';
    appendFilling(card, hidden);
    for (const width of [64, 72, 56, 60, 68, 70].slice(0, hiddenCount)) {
      const bar = figma.createRectangle();
      bar.name = 'Hidden';
      bar.resize(width, 22);
      bar.cornerRadius = 6;
      bar.fills = [paintOf('surface/raised')];
      hidden.appendChild(bar);
    }
    card.x = 24;
    card.y = 140;
    return card;
  }

  async addBuzzer(screen, y) {
    const buzzer = createAutoLayout('HORIZONTAL', 'Buzzer');
    buzzer.resize(168, 168);
    buzzer.primaryAxisSizingMode = 'FIXED';
    buzzer.counterAxisSizingMode = 'FIXED';
    buzzer.primaryAxisAlignItems = 'CENTER';
    buzzer.counterAxisAlignItems = 'CENTER';
    buzzer.cornerRadius = 84;
    buzzer.fills = [paintOf('accent/scoreboard')];
    buzzer.effects = [
      { type: 'DROP_SHADOW', color: { r: 1, g: 0.7, b: 0.1, a: 0.14 }, offset: { x: 0, y: 0 }, radius: 0, spread: 10, visible: true, blendMode: 'NORMAL' },
      { type: 'DROP_SHADOW', color: { r: 1, g: 0.7, b: 0.1, a: 0.45 }, offset: { x: 0, y: 0 }, radius: 40, spread: 0, visible: true, blendMode: 'NORMAL' },
    ];
    buzzer.appendChild(await createText('بازر!', 'Display/L', 'accent/on-scoreboard', 'CENTER'));
    screen.appendChild(buzzer);
    buzzer.x = (390 - 168) / 2;
    buzzer.y = y;
    return buzzer;
  }

  async addPointsNow(screen, points, y) {
    const pill = createAutoLayout('HORIZONTAL', 'Points now', 8);
    pill.counterAxisAlignItems = 'CENTER';
    setPadding(pill, 6, 14);
    pill.cornerRadius = 999;
    pill.fills = [paintOf('surface/raised')];
    pill.appendChild(await createDigits(points, 'accent/scoreboard', 20));
    pill.appendChild(await createText('لو جاوبت صح دلوقتي:', 'Body/M', 'text/muted'));
    screen.appendChild(pill);
    pill.x = (390 - pill.width) / 2;
    pill.y = y;
    return pill;
  }

  async buildBuzzerReveal(section) {
    const screen = this.createScreen(section, 'البازر · Question revealing', 0);
    this.addWorld(screen, this.c.studio, 'mode=Play');
    this.addBar(screen, { game: 'البازر', round: 'الجولة 2 من 3' });
    await this.addQuestionCard(screen, { revealed: 'مين اللاعب اللي سجّل', hiddenCount: 4, status: 'بيتكشف', statusColor: 'state/goal' });
    await this.addPointsNow(screen, '18', 384);
    await this.addBuzzer(screen, 470);
    await this.addCenteredText(screen, 'أول واحد يدوس يجاوب. لو غلطت، تتقفل الجولة دي وخصمك يكمّل.', 'Caption', 'text/muted', 656, 310);
    return screen;
  }

  async buildBuzzerAnswering(section) {
    const screen = this.createScreen(section, 'البازر · I buzzed', 1);
    this.addWorld(screen, this.c.studio, 'mode=Buzz');
    this.addBar(screen, { turn: 'Me', game: 'البازر', round: 'الجولة 2 من 3' });
    await this.addQuestionCard(screen, { revealed: 'مين اللاعب اللي سجّل هاتريك', hiddenCount: 3, status: 'الكشف واقف', statusColor: 'text/muted', highlight: true });
    await this.addCenteredText(screen, 'دوست بازر!', 'Display/L', 'accent/scoreboard', 352);
    await this.addCenteredText(screen, 'لو صح تاخد 16 نقطة. لو غلط، مش هتقدر تدوس تاني الجولة دي.', 'Body/M', 'text/muted', 406);
    this.addAnswerBar(screen, { prompt: 'مين اللاعب؟', value: 'جيف هيرست', timer: '00:06', showSkip: false });
    return screen;
  }

  async buildBuzzerRivalWrong(section) {
    const screen = this.createScreen(section, 'البازر · Opponent wrong', 2);
    this.addWorld(screen, this.c.studio, 'mode=Wrong');
    this.addBar(screen, { game: 'البازر', round: 'الجولة 2 من 3' });
    await this.addQuestionCard(screen, { revealed: 'مين اللاعب اللي سجّل هاتريك في نهائي', hiddenCount: 2, status: 'الكشف كمّل', statusColor: 'state/goal' });
    this.addRedCard(screen, 'كريم داس وقال بيليه.. غلط', 'كريم اتقفل الجولة دي. الملعب ليك لوحدك.', 352);
    await this.addBuzzer(screen, 480);
    await this.addPointsNow(screen, '14', 664);
    return screen;
  }

  async buildBuzzerRight(section) {
    const screen = this.createScreen(section, 'البازر · Right answer', 3);
    this.addWorld(screen, this.c.studio, 'mode=Win');
    this.addBar(screen, { game: 'البازر', round: 'الجولة 2 من 3', me: '2' });
    await this.addCenteredText(screen, 'صح!', 'Display/XL', 'state/goal', 140);
    await this.addCenteredText(screen, '+16', 'Score/Digits', 'accent/scoreboard', 206);
    await this.addCenteredText(screen, '10 للإجابة + 6 عشان جاوبت بعد 3 بس', 'Caption', 'text/muted', 262);
    const answer = createAutoLayout('VERTICAL', 'Answer', 12);
    answer.counterAxisAlignItems = 'MAX';
    setPadding(answer, 20, 20);
    answer.fills = [paintOf('bg/stand')];
    answer.strokes = [paintOf('line/edge')];
    answer.strokeWeight = 1;
    bindRadius(answer, 'radius/lg');
    screen.appendChild(answer);
    fixWidth(answer, 342);
    appendFilling(answer, await createText('مين اللاعب اللي سجّل هاتريك في نهائي كأس العالم سنة 1966؟', 'Body/L', 'text/floodlight'));
    const who = createAutoLayout('HORIZONTAL', 'Who', 12);
    who.counterAxisAlignItems = 'CENTER';
    who.primaryAxisAlignItems = 'MAX';
    appendFilling(answer, who);
    const texts = createAutoLayout('VERTICAL', 'Texts');
    texts.counterAxisAlignItems = 'MAX';
    texts.appendChild(await createText('الإجابة', 'Caption', 'text/muted'));
    texts.appendChild(await createText('جيف هيرست', 'Display/M', 'text/floodlight'));
    who.appendChild(texts);
    who.appendChild(await createCircleLabel('Avatar', 48, 'ج ه', 'accent/scoreboard', null));
    answer.x = 24;
    answer.y = 312;
    for (const [index, [label, points, color]] of [['أنت · جاوبت صح', '+16', 'accent/scoreboard'], ['كريم · قال بيليه', '0', 'text/muted']].entries()) {
      const row = createAutoLayout('HORIZONTAL', `Result · ${index + 1}`);
      row.primaryAxisAlignItems = 'SPACE_BETWEEN';
      row.counterAxisAlignItems = 'CENTER';
      setPadding(row, 12, 14);
      row.fills = [paintOf('bg/stand')];
      bindRadius(row, 'radius/md');
      screen.appendChild(row);
      fixWidth(row, 342);
      row.appendChild(await createDigits(points, color, 18));
      row.appendChild(await createText(label, 'Body/M', 'text/floodlight'));
      row.x = 24;
      row.y = 540 + index * 56;
    }
    this.addSecondary(screen, 'Next', 'الجولة الجاية بعد 3', 844 - 34 - 56 - 40);
    await this.addCenteredText(screen, 'السؤال فيه غلط؟ بلّغ', 'Label/S', 'text/muted', 844 - 34 - 24);
    return screen;
  }
}

async function buildGames() {
  await ensurePlayerColors();
  await loadTokens();
  const componentsPage = findPage(COMPONENTS_PAGE);
  const screensPage = findPage(SCREENS_PAGE);
  await screensPage.loadAsync();
  await componentsPage.loadAsync();

  for (const node of screensPage.children.filter(n => n.type === 'SECTION' && [FLOW_4, FLOW_5, FLOW_6].includes(n.name))) node.remove();
  for (const name of BUILT_GAME_COMPONENTS) {
    const old = componentsPage.findOne(n => (n.type === 'COMPONENT_SET' || n.type === 'COMPONENT') && n.name === name);
    if (old) old.remove();
  }

  await figma.setCurrentPageAsync(componentsPage);
  figma.notify('Building battle components…');
  const bar = await buildBattleBar(componentsPage);
  bar.x = 2600;
  bar.y = 0;
  const answer = await buildAnswerBar();
  answer.x = 2600;
  answer.y = bar.y + bar.height + 60;
  const cell = await buildGridCell(componentsPage);
  cell.x = 2600;
  cell.y = answer.y + answer.height + 60;
  const studio = buildWorld(componentsPage, 'Background / Studio', STUDIO_MODES, studioSvg, 'البازر\'s world: a TV quiz studio. mode follows the round: Play while revealing, Buzz when I hold the buzz, Wrong after a wrong answer, Win after a right one.');
  studio.x = 2600;
  studio.y = cell.y + cell.height + 60;
  const tactics = buildWorld(componentsPage, 'Background / Tactics board', TACTICS_MODES, tacticsSvg, 'إكس أو\'s world: a coach\'s chalk board. Show at full strength between games, Play (faint) during turns, Win when my line wins.');
  tactics.x = 2600;
  tactics.y = studio.y + studio.height + 60;
  progress.push('battle components: Top bar, Answer bar, Grid / Cell (7 states), Studio (4 modes), Tactics board (3 modes)');

  const components = {
    bar,
    answer,
    cell,
    studio,
    tactics,
    pitch: findComponent(componentsPage, 'Background / Pitch at night'),
    primary: findComponent(componentsPage, 'Button / Primary'),
    banner: findComponent(componentsPage, 'Banner / Red card'),
    secondary: componentsPage.findOne(n => n.type === 'COMPONENT' && n.name === 'Button / Secondary'),
  };
  if (!components.secondary) throw new Error('Missing "Button / Secondary": run "Build app shell & predictions" first');

  await figma.setCurrentPageAsync(screensPage);
  figma.notify('Building battle screens…');
  const screens = new GameScreens(components);
  const sections = {};
  for (const [key, name, y, columns] of [['match', FLOW_4, 3600, 3], ['grid', FLOW_5, 4800, 5], ['buzzer', FLOW_6, 6000, 4]]) {
    const section = figma.createSection();
    section.name = name;
    section.x = 0;
    section.y = y;
    section.resizeWithoutConstraints(80 + columns * 470 + 10, 1084);
    sections[key] = section;
  }
  const found = await screens.buildMatchFound(sections.match);
  const between = await screens.buildBetweenGames(sections.match);
  const end = await screens.buildBattleEnd(sections.match);
  const rps = await screens.buildRps(sections.grid);
  const rpsResult = await screens.buildRpsResult(sections.grid);
  const rivalMissed = await screens.buildRivalMissed(sections.grid);
  const myTurn = await screens.buildMyTurn(sections.grid);
  const roundWon = await screens.buildRoundWon(sections.grid);
  const reveal = await screens.buildBuzzerReveal(sections.buzzer);
  const answering = await screens.buildBuzzerAnswering(sections.buzzer);
  const rivalWrong = await screens.buildBuzzerRivalWrong(sections.buzzer);
  const right = await screens.buildBuzzerRight(sections.buzzer);
  progress.push('Flow 4: 3 screens · Flow 5: 5 screens · Flow 6: 4 screens');

  // Prototype: arena search → opponent found → البازر → between games → إكس أو → final whistle → arena.
  const searching = screensPage.findOne(n => n.type === 'FRAME' && n.name === 'Arena · Searching');
  const arenaHome = screensPage.findOne(n => n.type === 'FRAME' && n.name === 'Arena · Home');
  if (searching) await navigateAfter(searching, 2.5, found, dissolve);
  await navigateOnTap(found.findOne(n => n.name === 'Ready'), reveal, dissolve);
  await navigateOnTap(reveal.findOne(n => n.name === 'Buzzer'), answering, smartAnimate(0.2));
  await navigateOnTap(rivalWrong.findOne(n => n.name === 'Buzzer'), answering, smartAnimate(0.2));
  await navigateOnTap(answering.findOne(n => n.name === 'Send'), right, smartAnimate(0.3));
  await navigateOnTap(right.findOne(n => n.name === 'Next'), between, dissolve);
  await navigateAfter(between, 3, rps, dissolve);
  for (const name of ['حجرة', 'ورقة', 'مقص']) await navigateOnTap(rps.findOne(n => n.name === `Choice · ${name}`), rpsResult, smartAnimate(0.3));
  await navigateAfter(rpsResult, 2, rivalMissed, dissolve);
  await navigateAfter(rivalMissed, 2.5, myTurn, smartAnimate(0.3));
  await navigateOnTap(myTurn.findOne(n => n.name === 'Send'), roundWon, smartAnimate(0.3));
  await navigateOnTap(roundWon.findOne(n => n.name === 'Continue'), end, dissolve);
  if (searching) await navigateOnTap(end.findOne(n => n.name === 'Play again'), searching, dissolve);
  if (arenaHome) await navigateOnTap(end.findOne(n => n.name === 'Back to arena'), arenaHome, dissolve);

  const flows = screensPage.flowStartingPoints.filter(flow => !flow.name.startsWith('6 ·'));
  screensPage.flowStartingPoints = [...flows, { nodeId: found.id, name: '6 · Battle (البازر → إكس أو)' }];
  progress.push('battle prototype wired');
  figma.viewport.scrollAndZoomIntoView(Object.values(sections));
}

// ---------- run ----------

async function buildShell() {
  await loadTokens();
  const componentsPage = findPage(COMPONENTS_PAGE);
  const screensPage = findPage(SCREENS_PAGE);
  await screensPage.loadAsync();
  await componentsPage.loadAsync();

  // Remove what an earlier run built (screens first: they hold instances of the components).
  for (const node of screensPage.children.filter(n => n.type === 'SECTION' && (n.name === FLOW_2 || n.name === FLOW_3))) node.remove();
  for (const name of BUILT_COMPONENTS) {
    const old = componentsPage.findOne(n => (n.type === 'COMPONENT_SET' || n.type === 'COMPONENT') && n.name === name);
    if (old) old.remove();
  }

  await figma.setCurrentPageAsync(componentsPage);
  figma.notify('Building components…');
  const card = await buildMatchCard(componentsPage);
  card.x = 1300;
  card.y = 1200;
  const chip = await buildChip(componentsPage);
  chip.x = 1300;
  chip.y = card.y + card.height + 80;
  const day = await buildDayPill(componentsPage);
  day.x = chip.x + chip.width + 40;
  day.y = chip.y;
  const secondary = await buildSecondaryButton();
  secondary.x = day.x + day.width + 40;
  secondary.y = chip.y;
  progress.push('components: Card / Match (6 states), Chip / Filter, Day / Pill, Button / Secondary');

  const components = {
    card,
    chip,
    day,
    secondary,
    primary: findComponent(componentsPage, 'Button / Primary'),
    nav: findComponent(componentsPage, 'Nav / Tab bar'),
    background: findComponent(componentsPage, 'Background / Pitch at night'),
  };

  await figma.setCurrentPageAsync(screensPage);
  figma.notify('Building screens…');
  const builder = new ScreenBuilder(components);
  const flow2 = figma.createSection();
  flow2.name = FLOW_2;
  flow2.x = 0;
  flow2.y = 1200;
  const flow3 = figma.createSection();
  flow3.name = FLOW_3;
  flow3.x = 0;
  flow3.y = 2400;
  const column = index => 80 + index * 470;

  const today = await builder.buildMatchesToday(flow2, column(0), 120);
  const saved = await builder.buildPredictionSaved(flow2, today, column(1), 120);
  const details = await builder.buildMatchDetails(flow2, column(2), 120);
  const empty = await builder.buildNoMatches(flow2, column(3), 120);
  const invite = await builder.buildRoomInvite(flow2, today, column(4), 120);
  const ranking = await builder.buildTabSkeleton(flow2, 'Ranking · Skeleton', 'Ranking', 'الترتيب', [{ height: 44 }, { height: 36 }, { height: 72 }, { label: 'الأسبوع ده' }, { height: 56 }, { height: 56 }, { height: 56 }], column(5), 120);
  const social = await builder.buildTabSkeleton(flow2, 'Friends · Skeleton', 'Social', 'الشلة', [{ label: 'دورياتك' }, { height: 88 }, { label: 'صحابك' }, { height: 56 }, { height: 56 }, { height: 56 }], column(6), 120);
  const profile = await builder.buildTabSkeleton(flow2, 'Profile · Skeleton', 'Profile', 'حسابي', [{ height: 176 }, { label: 'أرقامك' }, { height: 72 }, { height: 72 }], column(7), 120);
  flow2.resizeWithoutConstraints(column(8) + 10, 1084);
  progress.push('Flow 2: 8 screens');

  const tunnel = await builder.buildArenaTunnel(flow3, column(0), 120);
  const arenaHome = await builder.buildArenaHome(flow3, column(1), 120);
  const searching = await builder.buildArenaSearching(flow3, arenaHome, column(2), 120);
  const leave = await builder.buildArenaLeaveSheet(flow3, searching, column(3), 120);
  flow3.resizeWithoutConstraints(column(4) + 10, 1084);
  progress.push('Flow 3: 4 screens');

  // Prototype
  const tabs = { Matches: today, Ranking: ranking, Social: social, Profile: profile };
  for (const screen of [today, saved, details, empty, invite, ranking, social, profile]) await wireNav(screen, tabs, tunnel);
  await navigateOnTap(today.findOne(n => n.name === 'Match · barcaBayern').findOne(n => n.name === 'Plus · Home'), saved, smartAnimate(0.25));
  await navigateOnTap(today.findOne(n => n.name === 'Match · atleticoInter'), details, pushForward);
  await navigateOnTap(today.findOne(n => n.name === 'Day · 25'), empty, dissolve);
  await navigateOnTap(saved.findOne(n => n.name === 'Match · atleticoInter'), details, pushForward);
  await navigateOnTap(empty.findOne(n => n.name === 'Day · 24'), today, dissolve);
  await navigateOnTap(empty.findOne(n => n.name === 'CTA · Enter the arena'), tunnel, dissolve);
  await goBackOnTap(details.findOne(n => n.name === 'Back'));
  await navigateOnTap(invite.findOne(n => n.name === 'Join room'), arenaHome, dissolve);
  await navigateAfter(tunnel, 0.35, arenaHome, smartAnimate(0.6));
  await navigateOnTap(arenaHome.findOne(n => n.name === 'Exit arena'), today, dissolve);
  await navigateOnTap(arenaHome.findOne(n => n.name === 'Play now'), searching, smartAnimate(0.3));
  await navigateOnTap(searching.findOne(n => n.name === 'Exit arena'), leave, smartAnimate(0.25));
  await navigateOnTap(searching.findOne(n => n.name === 'Cancel search'), arenaHome, smartAnimate(0.3));
  await navigateOnTap(leave.findOne(n => n.name === 'Keep searching'), searching, smartAnimate(0.25));
  await navigateOnTap(leave.findOne(n => n.name === 'Leave arena'), today, dissolve);

  // Flow 1 now ends in the real home (Matches) instead of the stub.
  const playerCard = screensPage.findOne(n => n.type === 'FRAME' && n.name === 'Player card · First time');
  if (playerCard) {
    await navigateOnTap(playerCard.findOne(n => n.name === 'CTA · Enter the pitch'), today, pushForward);
    const season = playerCard.findOne(n => n.type === 'TEXT' && n.name === 'Season');
    if (season) {
      await figma.loadFontAsync(season.fontName);
      season.characters = 'بطاقة لاعب · موسم 2026';
    }
  }
  const returning = screensPage.findOne(n => n.type === 'FRAME' && n.name === 'Sign-in · Returning player');
  if (returning) {
    for (const provider of ['Google', 'Facebook', 'X']) {
      const button = returning.findOne(n => n.name === `Sign in · ${provider}`);
      if (button) await navigateOnTap(button, today, smartAnimate(0.4));
    }
  }
  const stub = screensPage.findOne(n => n.type === 'FRAME' && n.name === 'Home · next design step');
  if (stub) stub.remove();

  const flows = screensPage.flowStartingPoints.filter(flow => !flow.name.startsWith('4 ·') && !flow.name.startsWith('5 ·'));
  screensPage.flowStartingPoints = [
    ...flows,
    { nodeId: today.id, name: '4 · App home (Matches)' },
    { nodeId: arenaHome.id, name: '5 · Battle mode' },
  ];
  progress.push('prototype wired; Flow 1 now ends in Matches');
  figma.viewport.scrollAndZoomIntoView([flow2, flow3]);
}

// The plugin menu picks what to build; "all" runs the shell first, since the battle screens link into the arena.
async function run() {
  const command = figma.command || 'all';
  if (command === 'shell' || command === 'all') await buildShell();
  if (command === 'games' || command === 'all') await buildGames();
}

run()
  .then(() =>
    figma.closePlugin(
      `✓ Built: ${progress.join(' · ')}${warnings.length ? ` · ⚠ ${warnings.length} links not wired: ${warnings.slice(0, 3).join('; ')}` : ''}`,
    ),
  )
  .catch(error => figma.closePlugin(`✗ Stopped after [${progress.join(' · ') || 'nothing'}]: ${error.message}`));
