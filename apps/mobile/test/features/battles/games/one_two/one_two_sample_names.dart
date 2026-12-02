import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_round.dart';

/// The artboard's names (`OneTwoPlay`), in the viewer's language.
EntityRef oneTwoName(String id, bool isAr) => EntityRef(
  entityId: id,
  name: switch (id) {
    'bale' => isAr ? 'جاريث بيل' : 'Gareth Bale',
    'godin' => isAr ? 'دييجو جودين' : 'Diego Godín',
    'ramos' => isAr ? 'سيرجيو راموس' : 'Sergio Ramos',
    'messi' => isAr ? 'ليونيل ميسي' : 'Lionel Messi',
    'ronaldo' => isAr ? 'كريستيانو رونالدو' : 'Cristiano Ronaldo',
    'marcelo' => isAr ? 'مارسيلو' : 'Marcelo',
    'carrasco' => isAr ? 'يانيك كاراسكو' : 'Yannick Carrasco',
    'vinicius' => isAr ? 'فينيسيوس جونيور' : 'Vinícius Júnior',
    'salah' => isAr ? 'محمد صلاح' : 'Mohamed Salah',
    'benzema' => isAr ? 'كريم بنزيما' : 'Karim Benzema',
    _ => isAr ? 'ليفربول' : 'Liverpool',
  },
);

String oneTwoFinal(int year, bool isAr) => switch (year) {
  2014 =>
    isAr
        ? 'نهائي أبطال أوروبا 2014 · ريال مدريد يكسب أتلتيكو 4-1'
        : '2014 Champions League final · Real Madrid beat Atlético 4-1',
  2016 =>
    isAr
        ? 'نهائي أبطال أوروبا 2016 · ريال مدريد يكسب أتلتيكو بالترجيح بعد 1-1'
        : '2016 Champions League final · Real Madrid beat Atlético on penalties after 1-1',
  2018 =>
    isAr
        ? 'نهائي أبطال أوروبا 2018 · ريال مدريد يكسب ليفربول 3-1'
        : '2018 Champions League final · Real Madrid beat Liverpool 3-1',
  _ =>
    isAr
        ? 'نهائي أبطال أوروبا 2022 · ريال مدريد يكسب ليفربول 1-0'
        : '2022 Champions League final · Real Madrid beat Liverpool 1-0',
};

/// Vinícius (seed) → Salah → Benzema → Liverpool, and no pass left (`OneTwoResult`, dead end).
List<OneTwoReturn> oneTwoDeadEndChain(bool isAr) => [
  OneTwoReturn(
    entity: oneTwoName('salah', isAr),
    passType: 'FACED_IN_FINAL',
    returnedBy: 'p-bot',
    evidence: oneTwoFinal(2022, isAr),
  ),
  OneTwoReturn(
    entity: oneTwoName('benzema', isAr),
    passType: 'FACED_IN_FINAL',
    returnedBy: 'p-human',
    evidence: oneTwoFinal(2022, isAr),
  ),
  OneTwoReturn(
    entity: oneTwoName('liverpool', isAr),
    passType: 'SCORED_AGAINST',
    returnedBy: 'p-bot',
    evidence: oneTwoFinal(2018, isAr),
  ),
];
