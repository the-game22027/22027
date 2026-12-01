# كل أشكال الأسئلة في اللعبة (bundle `dev-0018`)

مولَّد من الـ bundle نفسه، فالأمثلة حقيقية. الإجابة دايمًا **نص مكتوب** والسيرفر بيحكم عليها (typo tolerance)، مفيش اختيار من متعدد. كل سؤال عن لاعبين وأندية مشهورة بس (`data/config/fame.toml`: 60 لغة على ويكيبيديا للاعب، 40 للنادي، وقائمة يدوية للنجوم المصريين والعرب).

الرقم بجانب كل قالب = عدد الأسئلة في الـ bundle. ده عدد العينة اللي اتولّدت، مش الحد الأقصى المتاح (`--buzzers` = عدد لكل قالب).

## 1) البازر BUZZER — 771 سؤال، 42 قالب
السؤال بيظهر قطعة قطعة وإنت بتضغط وتجاوب. الإجابة: نادي أو دولة أو لاعب أو **رقم**.

| القالب | العدد | الإجابة | مثال (عربي) | مثال (English) |
|---|---|---|---|---|
| `ballon-dor-count` | 20 | NUMBER | كم مرة فاز رودري بجائزة الكرة الذهبية (بالون دور) حتى عام 2025؟ | How many times did Rodri win the Ballon d'Or up to 2025? |
| `ballon-dor-winner` | 20 | PLAYER | من فاز بجائزة الكرة الذهبية (بالون دور) عام 1978؟ | Who won the Ballon d'Or in 1978? |
| `between-clubs` | 20 | CLUB | أي نادٍ لعب له فرانك لامبارد بعد تشيلسي وقبل نيويورك سيتي؟ | Which club did Frank Lampard play for after Chelsea and before New York City? |
| `birth-year` | 20 | NUMBER | في أي عام وُلد فيديريكو فالفيردي؟ | In which year was Federico Valverde born? |
| `career-ended-at` | 20 | CLUB | في أي نادٍ أنهى رود خوليت مسيرته كلاعب؟ | At which club did Ruud Gullit end his playing career? |
| `european-cup-titles` | 20 | NUMBER | كم مرة فاز أياكس أمستردام بكأس أوروبا للأندية أو دوري أبطال أوروبا حتى عام 2026؟ | How many times have AFC Ajax won the European Cup or the Champions League up to 2026? |
| `european-cup-winner` | 20 | CLUB | أي نادٍ فاز ببطولة كأس أوروبا للأندية عام 1971؟ | Which club won the European Cup in 1971? |
| `final-assist` | 20 | PLAYER | من صنع الهدف الذي سجّله ديفوك أوريغي لصالح ليفربول في نهائي دوري أبطال أوروبا 2018-19؟ | Who provided the assist for Divock Origi's goal for Liverpool in the 2018-19 UEFA Champions League final? |
| `final-brace` | 20 | PLAYER | أي لاعب سجّل هدفين لصالح إنتر ميلان في نهائي كأس إيطاليا 2021-22؟ | Which player scored two goals for Inter Milan in the final of the Coppa Italia in 2021-22? |
| `final-captain` | 20 | PLAYER | من كان قائد مانشستر يونايتد في نهائي كأس الاتحاد الإنجليزي 2023-24؟ | Who was the captain of Manchester United in the final of the FA Cup in 2023-24? |
| `final-first-goal-minute` | 20 | NUMBER | في أي دقيقة سجّل فرناندو توريس الهدف الأول في نهائي درع المجتمع الإنجليزي 2012-13؟ | In which minute did Fernando Torres score the opening goal of the 2012-13 FA Community Shield final? |
| `final-first-scorer` | 20 | PLAYER | من سجّل الهدف الأول في نهائي كأس السوبر الأوروبي 2022-23 بين ريال مدريد وآينتراخت فرانكفورت؟ | Who scored the first goal of the 2022-23 UEFA Super Cup final between Real Madrid and Eintracht Frankfurt? |
| `final-goals-scored` | 20 | NUMBER | كم هدفًا سجّل منتخب البرتغال في مرمى منتخب فرنسا في نهائي بطولة أمم أوروبا 2016؟ | How many goals did Portugal score against France in the 2016 UEFA European Championship final? |
| `final-hat-trick` | 5 | PLAYER | أي لاعب سجّل هاتريك لصالح بايرن ميونخ في نهائي كأس السوبر الألماني 2018-19؟ | Which player scored a hat-trick for FC Bayern Munich in the final of the DFL-Supercup in 2018-19? |
| `final-last-goal` | 20 | PLAYER | من سجّل آخر هدف في نهائي دوري أبطال أوروبا 2018-19 بين توتنهام هوتسبير وليفربول؟ | Who scored the last goal of the 2018-19 UEFA Champions League final between Tottenham Hotspur and Liverpool? |
| `final-loser` | 20 | CLUB | أي فريق خسر نهائي دوري أبطال أوروبا 2019-20 أمام بايرن ميونخ؟ | Which team lost the 2019-20 UEFA Champions League final to FC Bayern Munich? |
| `final-on-penalties` | 20 | CLUB | أي فريق فاز بنهائي الدوري الأوروبي 2020-21 بركلات الترجيح على مانشستر يونايتد؟ | Which team won the 2020-21 UEFA Europa League final on penalties against Manchester United? |
| `final-penalty-scorer` | 20 | PLAYER | من سجّل ركلة جزاء لصالح إنتر ميلان في نهائي كأس السوبر الإيطالي 2021-22؟ | Who scored a penalty for Inter Milan in the final of the Supercoppa Italiana in 2021-22? |
| `final-shirt-number` | 20 | NUMBER | بأي رقم قميص لعب ماركوس راشفورد مع مانشستر يونايتد في نهائي كأس الاتحاد الإنجليزي 2023-24؟ | Which shirt number did Marcus Rashford wear for Manchester United in the 2023-24 FA Cup final? |
| `final-winner` | 20 | COUNTRY | أي فريق فاز بنهائي كوبا أمريكا في 2021؟ | Which team won the final of the Copa América in 2021? |
| `final-winning-goal` | 20 | PLAYER | من سجّل هدف الفوز لصالح ريال مدريد في نهائي كأس ملك إسبانيا 2013-14؟ | Who scored the winning goal for Real Madrid in the 2013-14 Copa del Rey final? |
| `first-club` | 20 | CLUB | في أي نادٍ بدأ ديفيد بيكهام مسيرته مع الفريق الأول؟ | At which club did David Beckham start his senior career? |
| `joined-club-year` | 20 | NUMBER | في أي عام انضم جوزيه مورينيو إلى ريو أفي؟ | In which year did José Mourinho join Rio Ave? |
| `joined-in-year` | 20 | CLUB | أي نادٍ انضم إليه يوهان كرويف قادمًا من أياكس أمستردام عام 1983؟ | Which club did Johan Cruyff join from AFC Ajax in 1983? |
| `knocked-out` | 20 | COUNTRY | أي فريق أخرج منتخب إنجلترا من ربع النهائي في كأس العالم 2002؟ | Which team knocked England out in the quarter-final of the 2002 FIFA World Cup? |
| `league-champion` | 20 | CLUB | أي نادٍ فاز بلقب الدوري الإيطالي موسم 2018-19؟ | Which club won the Serie A title in the 2018-19 season? |
| `league-points` | 20 | NUMBER | كم نقطة جمعها بايرن ميونخ للفوز بلقب الدوري الألماني موسم 2013-14؟ | How many points did FC Bayern Munich collect to win the Bundesliga in the 2013-14 season? |
| `league-runner-up` | 20 | CLUB | أي نادٍ حلّ ثانيًا في الدوري الإيطالي موسم 2013-14 خلف يوفنتوس؟ | Which club finished second in the Serie A in the 2013-14 season behind Juventus? |
| `loan-club` | 20 | CLUB | أي نادٍ انضم إليه كاكا على سبيل الإعارة عام 2014؟ | Which club did Kaká join on loan in 2014? |
| `longest-spell-club` | 20 | CLUB | في أي نادٍ قضى حسام حسن أطول فترة في مسيرته؟ | At which club did Hossam Hassan spend the longest spell of his career? |
| `nationality` | 20 | COUNTRY | ما الدولة التي يحمل فرانشيسكو توتي جنسيتها؟ | Which country's citizenship does Francesco Totti hold? |
| `previous-club` | 20 | CLUB | أي نادٍ غادره باتريك كلايفرت للانضمام إلى ليل عام 2007؟ | Which club did Patrick Kluivert leave to join Lille OSC in 2007? |
| `top-scorer` | 20 | PLAYER | من هو هدّاف كوبا أمريكا عام 2024؟ | Who was the top scorer of the Copa América in 2024? |
| `top-scorer-club` | 20 | CLUB | أي نادٍ لعب له تشيرو إيموبيلي حين كان هدّاف الدوري الإيطالي موسم 2013-14؟ | Which club did Ciro Immobile play for when he was top scorer of the Serie A in the 2013-14 season? |
| `top-scorer-goals` | 20 | NUMBER | كم هدفًا سجّل برونو فرنانديز كهدّاف في الدوري الأوروبي موسم 2019-20؟ | How many goals did Bruno Fernandes score as the top scorer of the UEFA Europa League in the 2019-20 season? |
| `transfer-buyer` | 20 | CLUB | أي نادٍ ضمّ ليوناردو بونوتشي من إيه سي ميلان مقابل 35 مليون يورو حسب التقارير عام 2018؟ | Which club signed Leonardo Bonucci from AC Milan for a reported €35 million in 2018? |
| `transfer-fee` | 20 | NUMBER | كم مليون يورو دفع برشلونة حسب التقارير مقابل رافينيا دياز عام 2022؟ | How many million euros did FC Barcelona reportedly pay for Raphinha in 2022? |
| `transfer-seller` | 20 | CLUB | من أي نادٍ ضمّ مانشستر يونايتد اللاعب ألكس سانشيز مقابل 34 مليون يورو حسب التقارير عام 2018؟ | From which club did Manchester United sign Alexis Sánchez for a reported €34 million in 2018? |
| `world-cup-best-young-player` | 5 | PLAYER | من اختير أفضل لاعب شاب في كأس العالم 2018؟ | Who was named the best young player at the 2018 FIFA World Cup? |
| `world-cup-golden-ball` | 7 | PLAYER | من فاز بجائزة الكرة الذهبية في كأس العالم 1998؟ | Who won the Golden Ball at the 1998 FIFA World Cup? |
| `world-cup-golden-boot` | 7 | PLAYER | من فاز بجائزة الحذاء الذهبي في كأس العالم 2014؟ | Who won the Golden Boot at the 2014 FIFA World Cup? |
| `world-cup-golden-glove` | 7 | PLAYER | من فاز بجائزة القفاز الذهبي في كأس العالم 2006؟ | Who won the Golden Glove at the 2006 FIFA World Cup? |

## 2) مين اللاعب WHO_IS_PLAYER — 120 لاعب
لاعب واحد وتلميحات بتنكشف من الأصعب للأسهل (حتى 10 تلميحات: 7 من المسيرة + 3 إضافية بتتغير من لاعب للتاني).

| نوع التلميح | العدد | مثال (عربي) | مثال (English) |
|---|---|---|---|
| `BIRTH_YEAR` | 120 | من مواليد 1978 | Born in 1978 |
| `CLUB_COUNT` | 120 | عدد أنديته: 9 | Senior clubs: 9 |
| `NATIONALITY` | 120 | الجنسية: إنجلترا | Nationality: England |
| `LONGEST_SPELL` | 120 | في بوروسيا دورتموند من 2012 إلى 2024 | At Borussia Dortmund from 2012 to 2024 |
| `LAST_CLUB` | 93 | ناديه الحالي: نادي سانتوس | Current club: Santos F.C. |
| `FIRST_CLUB` | 86 | بدأ مسيرته مع نادي ساو باولو | Started his senior career at São Paulo FC |
| `POSITION` | 66 | يلعب في مركز هجوم | Plays as a forward |
| `HEIGHT` | 52 | الطول: 185 سم | Height: 185 cm |
| `FOOT` | 51 | يلعب بالقدم اليمنى | Right-footed |
| `LOAN` | 39 | انتقل معارًا إلى نادي برشلونة عام 2005 | Was loaned to FC Barcelona in 2005 |
| `TRANSFER_FEE` | 24 | انضم إلى النادي الأهلي مقابل 35 مليون يورو حسب التقارير عام 2023 | Joined Al Ahli for a reported €35 million in 2023 |
| `WON_WORLD_CUP` | 21 | بطل كأس العالم عام 2018 | World Cup winner in 2018 |
| `BALLON_DOR` | 20 | فاز بالكرة الذهبية عام 2007 | Won the Ballon d'Or in 2007 |
| `WON_CHAMPIONS_LEAGUE` | 19 | فاز بدوري أبطال أوروبا 4 مرات، آخرها عام 2017-18 | Won the Champions League 4 times, last in 2017-18 |
| `SCORED_IN_FINAL` | 10 | سجّل في نهائي دوري أبطال أوروبا 2012-13 | Scored in the 2012-13 UEFA Champions League final |
| `TOP_SCORER` | 9 | هدّاف الدوري الفرنسي الدرجة الأولى موسم 2017-18 | Top scorer of the Ligue 1 in 2017-18 |
| `CAPTAIN_IN_FINAL` | 3 | قاد فريقه كقائد في نهائي دوري أبطال أوروبا 2017-18 | Captained his team in the 2017-18 UEFA Champions League final |

## 3) الخزنة VAULT — 300 خزنة × 4 أسئلة رقمية
الإجابة دايمًا **رقم**. الأربعة لازم يتجابوا مع بعض.

| القالب | العدد | مثال (عربي) | مثال (English) |
|---|---|---|---|
| `SHIRT_NUMBER` | 217 | بأي رقم قميص لعب نيكولاس أوتامندي مع منتخب الأرجنتين في دور الـ16 كأس العالم 2018؟ | Which shirt number did Nicolás Otamendi wear for Argentina in the round of 16 of the 2018 FIFA World Cup? |
| `TEAM_GOALS` | 159 | كم هدفًا سجل منتخب إيطاليا في مرمى منتخب فرنسا في نهائي كأس العالم 2006؟ | How many goals did Italy score against France in the final of the 2006 FIFA World Cup? |
| `TRANSFER_FEE` | 118 | كم مليون يورو دفع مانشستر سيتي حسب التقارير مقابل جانلويجي دوناروما عام 2025؟ | How many million euros did Manchester City reportedly pay for Gianluigi Donnarumma in 2025? |
| `PLAYER_GOALS` | 115 | كم هدفًا سجل لويس سواريز في مرمى باريس سان جيرمان في ذهاب ربع نهائي دوري أبطال أوروبا 2014-15؟ | How many goals did Luis Suárez score against Paris Saint-Germain in the first leg of the quarter-final of the 2014-15 UEFA Champions League? |
| `FINAL_TOTAL_GOALS` | 107 | كم هدفًا سُجل في نهائي كأس السوبر الألماني 2015-16 دون احتساب ركلات الترجيح؟ | How many goals were scored in the 2015-16 DFL-Supercup final, not counting the shootout? |
| `SHOOTOUT_SCORED` | 94 | كم ركلة ترجيح سجل منتخب باراغواي في دور الـ16 كأس العالم 2010؟ | How many penalties did Paraguay score in the shootout of the round of 16 of the 2010 FIFA World Cup? |
| `BIRTH_YEAR` | 53 | في أي عام وُلد لويس سواريز؟ | In which year was Luis Suárez born? |
| `PLAYER_SEASON_GOALS` | 52 | كم هدفًا سجل ثيو والكوت في الدوري الإنجليزي الممتاز موسم 2012-13؟ | How many goals did Theo Walcott score in the 2012-13 Premier League? |
| `TEAM_TOURNAMENT_GOALS` | 52 | كم هدفًا سجل منتخب ألمانيا في بطولة أمم أوروبا 2008؟ | How many goals did Germany score at the 2008 UEFA European Championship? |
| `TEAM_SEASON_GOALS` | 52 | كم هدفًا سجل إيفرتون في الدوري الإنجليزي الممتاز موسم 2012-13؟ | How many goals did Everton score in the 2012-13 Premier League? |
| `TEAM_SEASON_WINS` | 52 | كم مباراة فاز بها هرتا برلين في الدوري الألماني موسم 2013-14؟ | How many matches did Hertha BSC win in the 2013-14 Bundesliga? |
| `LEAGUE_POINTS` | 32 | كم نقطة جمع ريال مدريد للفوز بلقب الدوري الإسباني موسم 2023-24؟ | How many points did Real Madrid win the La Liga with in 2023-24? |
| `FIRST_GOAL_MINUTE` | 28 | في أي دقيقة سجل ألكس سانشيز الهدف الأول في نهائي كأس الاتحاد الإنجليزي 2016-17؟ | In which minute did Alexis Sánchez score the first goal of the 2016-17 FA Cup final? |
| `BALLON_DOR_COUNT` | 22 | كم مرة فاز كيفن كيغان بالكرة الذهبية (بالون دور) حتى عام 2025؟ | How many Ballon d'Or awards did Kevin Keegan win up to 2025? |
| `EUROPEAN_CUP_TITLES` | 22 | كم لقبًا في كأس أوروبا ودوري الأبطال فاز به أولمبيك مرسيليا حتى عام 2026؟ | How many European Cup and Champions League titles had Olympique de Marseille won up to 2026? |
| `TITLES_SINCE_2000` | 15 | كم مرة فاز منتخب فرنسا بلقب كأس العالم منذ 2000؟ | How many FIFA World Cup titles have France won since 2000? |
| `TOURNAMENT_TOTAL_GOALS` | 10 | كم هدفًا سُجل في بطولة أمم أوروبا 2008 كله؟ | How many goals were scored in the whole 2008 UEFA European Championship? |

## 4) الخيط THREAD — 100 خيط × 5 غرف متسلسلة
كل غرفة سؤالها بيشاور على إجابة اللي قبلها. هنا «أول من سجل في النهائي».

| نوع القفزة | العدد | الإجابة | مثال (عربي) | مثال (English) |
|---|---|---|---|---|
| `FINAL_WINNER` | 100 | CLUB | من فاز بنهائي كأس السوبر الألماني 2012-13؟ | Who won the 2012-13 DFL-Supercup final? |
| `SCORED_IN_FINAL_AGAINST` | 95 | CLUB | ضد أي فريق سجّل في نهائي دوري أبطال أوروبا 2014-15؟ | Which team did he score against in the 2014-15 UEFA Champions League final? |
| `FIRST_SCORER` | 85 | PLAYER | من سجّل أول أهدافهم في ذلك النهائي؟ | Who scored their first goal in that final? |
| `CAPTAIN` | 61 | PLAYER | من كان قائدهم في ذلك النهائي؟ | Who captained them in that final? |
| `FINAL_OPPONENT` | 60 | CLUB | من واجههم في ذلك النهائي؟ | Who did they face in that final? |
| `LAST_SCORER` | 34 | PLAYER | من سجّل آخر أهدافهم في ذلك النهائي؟ | Who scored their last goal in that final? |
| `FIRST_CLUB` | 20 | CLUB | في أي نادٍ بدأ مسيرته مع الفريق الأول؟ | Which club did he start his senior career at? |
| `ASSIST` | 17 | PLAYER | من صنع ذلك الهدف؟ | Who set up that goal? |
| `BIGGEST_FEE_BUYER` | 16 | CLUB | أي نادٍ دفع أعلى مبلغ مسجّل مقابل ضمه؟ | Which club paid the highest reported fee for him? |
| `NATIONALITY` | 12 | COUNTRY | ما جنسيته؟ | Which country is he from? |

## المزاد AUCTION — 120 لعبة
قائمة بعنوان وعدد إجاباتها، وبتزايد على كام اسم تقدر تقوله.

| نوع القائمة | العدد | مثال (عربي) | عدد الإجابات | مثال (English) |
|---|---|---|---|---|
| `SHARED_CLUBS` | 92 | لاعبون لعبوا لـبورتو وإنتر ميلان معًا | 14 | Players who played for both FC Porto and Inter Milan |
| `ASSISTERS` | 81 | صانعو أهداف ليفربول في الدوري الإنجليزي الممتاز 2018-19 | 14 | Liverpool assist providers in the 2018-19 Premier League |
| `SCORERS` | 77 | هدافو ليفربول في كأس الاتحاد الإنجليزي 2021-22 | 8 | Liverpool scorers in the 2021-22 FA Cup |
| `HONOUR_WINNERS` | 66 | الفائزون بالكرة الذهبية 1991–2005 | 14 | Ballon d'Or winners 1991–2005 |
| `SCORERS_OVER` | 24 | لاعبون سجلوا 12 أهداف أو أكثر في الدوري الإنجليزي الممتاز موسم 2022-23 | 13 | Players with 12 or more goals in the 2022-23 Premier League |
| `TOURNAMENT_SQUAD` | 19 | قائمة هولندا في كأس العالم 1998 | 22 | Netherlands squad at the 1998 World Cup |
| `FINAL_SCORERS` | 1 | لاعبون سجلوا في نهائي كأس إيطاليا بين 2013 و2025 | 25 | Players who scored in a Coppa Italia final, 2013-2025 |

## انفرادة EXCLUSIVE — 120 لعبة
في الأوض بس (3+ لاعبين): تكتب أسماء من القائمة ومحدش غيرك كتبها فتاخد النقطة.

| نوع القائمة | العدد | مثال (عربي) | عدد الإجابات | مثال (English) |
|---|---|---|---|---|
| `ASSISTERS` | 120 | صانعو أهداف إيه سي ميلان في الدوري الإيطالي 2014-15 | 13 | AC Milan assist providers in the 2014-15 Serie A |
| `SCORERS` | 108 | هدافو فالنسيا في الدوري الإسباني 2018-19 | 15 | Valencia scorers in the 2018-19 La Liga |
| `SHARED_CLUBS` | 58 | لاعبون لعبوا لـليفربول وبرشلونة معًا | 13 | Players who played for both Liverpool and FC Barcelona |
| `HONOUR_WINNERS` | 30 | تشكيلة بوروسيا دورتموند في نهائي كأس ألمانيا 2016-17 | 18 | Borussia Dortmund squad in the 2016-17 DFB-Pokal final |
| `SCORERS_OVER` | 24 | لاعبون سجلوا 12 أهداف أو أكثر في الدوري الإسباني موسم 2014-15 | 17 | Players with 12 or more goals in the 2014-15 La Liga |
| `TOURNAMENT_SQUAD` | 19 | قائمة إيطاليا في كأس العالم 2006 | 23 | Italy squad at the 2006 World Cup |
| `FINAL_SCORERS` | 1 | لاعبون سجلوا في نهائي كأس إيطاليا بين 2013 و2025 | 25 | Players who scored in a Coppa Italia final, 2013-2025 |

## الهجمة HEX — 60 لوحة
لوحة حروف سداسية، كل خلية فيها 3 أسئلة من نفس أنواع القوائم اللي فوق، والإجابة اسم بيبدأ بحرف الخلية.

| نوع السؤال | العدد | مثال (عربي) | مثال (English) |
|---|---|---|---|
| `SCORERS` | 1932 | هدافو فياريال في الدوري الأوروبي 2016-17 | Villarreal scorers in the 2016-17 UEFA Europa League |
| `ASSISTERS` | 1521 | صانعو أهداف إنتر ميلان في الدوري الإيطالي 2024-25 | Inter Milan assist providers in the 2024-25 Serie A |
| `SHARED_CLUBS` | 661 | لاعبون لعبوا لـروما وبرشلونة معًا | Players who played for both AS Roma and FC Barcelona |
| `HONOUR_WINNERS` | 240 | تشكيلة إيه سي ميلان في نهائي كأس السوبر الإيطالي 2016-17 | AC Milan squad in the 2016-17 Supercoppa Italiana final |
| `SCORERS_OVER` | 76 | لاعبون سجلوا 12 أهداف أو أكثر في الدوري الإسباني موسم 2019-20 | Players with 12 or more goals in the 2019-20 La Liga |
| `TOURNAMENT_SQUAD` | 67 | قائمة فرنسا في كأس العالم 1998 | France squad at the 1998 World Cup |
| `FINAL_SCORERS` | 3 | لاعبون سجلوا في نهائي كأس إيطاليا بين 2013 و2025 | Players who scored in a Coppa Italia final, 2013-2025 |

## ألعاب مش أسئلة نصية

| اللعبة | العدد | الفكرة |
|---|---|---|
| MINES (لغم) | 40 | فئة (نادي + جنسية أو نادي + عقد) وتجاوب أسماء من الفئة من غير تكرار وتدفن ألغام. |
| GRID (تيكي تاكا تو) | 19 | لوحة 3×3 صفوف وأعمدة شروط (نادي × جنسية)، تكتب لاعب يحقق الشرطين. |
| LINEUP (التشكيلة) | 60 | تشكيلة ماتش مشهور فيها 3 أسماء ظاهرة (واحد مزيف)، تكمل الـ11 وتكشف المزيف. |
| ONE_TWO (وان تو) | 60 | اسم لاعب بدايةً، الخصم يختار نوع التمريرة (واجهه في نهائي / سجل معاه في نفس الماتش / صنع له هدف...) وإنت ترد باسم مرتبط. |
| BRIDGE (الكوبري) | 40 | لوحة أندية 4×4، تختار خط بين ناديين وتكتب لاعب سجّل ضد الاتنين. |
| HIGH_PRESS (الضغط العالي) | 80 | بطاقات شروط (لعب في نادي / الجنسية / فاز بـ... / المركز / سنة الميلاد) بتتراكم، والكل لازم يطلع لاعب يحقق كل البطاقات. |
| RADAR (الرادار) | 10 | كل واحد يخبي لاعب والتاني يخمّنه، وكل تخمين بيطلّع 6 بلاطات (الجنسية، القارة، المركز، السن، أبطال أوروبا، الكرة الذهبية) ملونة بالقرب. |
| IMPOSTER (المندس) | 40 | كلمة سرية (اسم لاعب) لكل اللاعبين ما عدا المندس. كل واحد يقول تلميح ويصوّتوا على المندس (في الأوض 4+). |
| CAREER (المسيرة) | 60 | أندية لاعب بالترتيب. **مقفولة** (DEC-88). |

## الملخص

- الـ bundle فيه **2000** سؤال من 16 لعبة.
- قوالب أسئلة نصية حقيقية: البازر 42 + تلميحات مين اللاعب 17 + الخزنة 17 + الخيط 10 + قوائم المزاد/انفرادة/الهجمة 7 = **93 قالب**.
- تتولّد بـ: `cd data && .venv/bin/python -m kb bundle ...` (الأمر الكامل في CLAUDE.md §6)، والتفاصيل في `docs/architecture/07-football-data-and-questions.md` §5.8.
