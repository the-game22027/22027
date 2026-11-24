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

// ---------- run ----------

async function run() {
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

run()
  .then(() =>
    figma.closePlugin(
      `✓ Built: ${progress.join(' · ')}${warnings.length ? ` · ⚠ ${warnings.length} links not wired: ${warnings.slice(0, 3).join('; ')}` : ''}`,
    ),
  )
  .catch(error => figma.closePlugin(`✗ Stopped after [${progress.join(' · ') || 'nothing'}]: ${error.message}`));
