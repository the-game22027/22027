/// The competitions the app can show a logo for, by topic slug.
///
/// Every slug maps to `assets/leagues/<slug>.svg`, compiled by `vector_graphics_compiler`
/// (pubspec). The slugs are the server's topic slugs (`data/config/topics.toml`) plus `general`;
/// sources and licences are in `assets/LICENSES.md`.
const knownLeagueSlugs = <String>{
  'general',
  'national-teams',
  'premier-league',
  'la-liga',
  'serie-a',
  'bundesliga',
  'ligue-1',
  'primeira-liga',
  'eredivisie',
  'saudi-pro-league',
  'egyptian-premier-league',
  'champions-league',
  'world-cup',
  'euro',
  'afcon',
  'copa-america',
};

/// The asset path of [slug]'s logo; only meaningful for a slug in [knownLeagueSlugs].
String leagueLogoAssetPath(String slug) => 'assets/leagues/$slug.svg';
