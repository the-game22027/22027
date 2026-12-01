# كل أشكال الأسئلة في اللعبة (bundle `dev-0018`)

مولَّد من الـ bundle نفسه، فالأمثلة حقيقية. الإجابة دايمًا **نص مكتوب** والسيرفر بيحكم عليها (typo tolerance)، مفيش اختيار من متعدد. كل سؤال عن لاعبين وأندية مشهورة بس (`data/config/fame.toml`: 60 لغة على ويكيبيديا للاعب، 40 للنادي، وقائمة يدوية للنجوم المصريين والعرب).

الرقم بجانب كل قالب = عدد الأسئلة في الـ bundle. ده عدد العينة اللي اتولّدت، مش الحد الأقصى المتاح (`--buzzers` = عدد لكل قالب).

## 1) البازر BUZZER — 711 سؤال، 39 قالب
السؤال بيظهر قطعة قطعة وإنت بتضغط وتجاوب. الإجابة: نادي أو دولة أو لاعب أو **رقم**.

| القالب | العدد | الإجابة | مثال (عربي) | مثال (English) |
|---|---|---|---|---|
| `ballon-dor-count` | 20 | NUMBER | كم مرة فاز رودري بجائزة الكرة الذهبية (بالون دور) حتى عام 2025؟ | How many times did Rodri win the Ballon d'Or up to 2025? |
| `ballon-dor-winner` | 20 | PLAYER | من فاز بجائزة الكرة الذهبية (بالون دور) عام 1978؟ | Who won the Ballon d'Or in 1978? |
| `between-clubs` | 20 | CLUB | أي نادٍ لعب له فرانك لامبارد بعد تشيلسي وقبل نيويورك سيتي؟ | Which club did Frank Lampard play for after Chelsea and before New York City? |
| `career-ended-at` | 20 | CLUB | في أي نادٍ أنهى إيكر كاسياس مسيرته كلاعب؟ | At which club did Iker Casillas end his playing career? |
| `european-cup-titles` | 20 | NUMBER | كم مرة فاز بورتو بكأس أوروبا للأندية أو دوري أبطال أوروبا حتى عام 2026؟ | How many times have FC Porto won the European Cup or the Champions League up to 2026? |
| `european-cup-winner` | 20 | CLUB | أي نادٍ فاز ببطولة دوري أبطال أوروبا عام 2009؟ | Which club won the Champions League in 2009? |
| `final-assist` | 20 | PLAYER | من صنع الهدف الذي سجّله ألكس سانشيز لصالح إنتر ميلان في نهائي كأس السوبر الإيطالي 2021-22؟ | Who provided the assist for Alexis Sánchez's goal for Inter Milan in the 2021-22 Supercoppa Italiana final? |
| `final-brace` | 20 | PLAYER | أي لاعب سجّل هدفين لصالح ريال مدريد في نهائي دوري أبطال أوروبا 2016-17؟ | Which player scored two goals for Real Madrid in the final of the UEFA Champions League in 2016-17? |
| `final-captain` | 20 | PLAYER | من كان قائد منتخب كولومبيا في نهائي كوبا أمريكا 2024؟ | Who was the captain of Colombia in the final of the Copa América in 2024? |
| `final-first-scorer` | 20 | PLAYER | من سجّل الهدف الأول في نهائي كأس السوبر الألماني 2023-24 بين بايرن ميونخ وآر بي لايبزيغ؟ | Who scored the first goal of the 2023-24 DFL-Supercup final between FC Bayern Munich and RB Leipzig? |
| `final-goals-scored` | 20 | NUMBER | كم هدفًا سجّل منتخب الأرجنتين في مرمى منتخب كولومبيا في نهائي كوبا أمريكا 2024؟ | How many goals did Argentina score against Colombia in the 2024 Copa América final? |
| `final-hat-trick` | 5 | PLAYER | أي لاعب سجّل هاتريك لصالح آر بي لايبزيغ في نهائي كأس السوبر الألماني 2023-24؟ | Which player scored a hat-trick for RB Leipzig in the final of the DFL-Supercup in 2023-24? |
| `final-last-goal` | 20 | PLAYER | من سجّل آخر هدف في نهائي الدوري الأوروبي 2020-21 بين فياريال ومانشستر يونايتد؟ | Who scored the last goal of the 2020-21 UEFA Europa League final between Villarreal and Manchester United? |
| `final-loser` | 20 | COUNTRY | أي فريق خسر نهائي بطولة أمم أوروبا 2012 أمام منتخب إسبانيا؟ | Which team lost the 2012 UEFA European Championship final to Spain? |
| `final-on-penalties` | 20 | COUNTRY | أي فريق فاز بنهائي كأس العالم 2022 بركلات الترجيح على منتخب فرنسا؟ | Which team won the 2022 FIFA World Cup final on penalties against France? |
| `final-penalty-scorer` | 20 | PLAYER | من سجّل ركلة جزاء لصالح بوروسيا دورتموند في نهائي دوري أبطال أوروبا 2012-13؟ | Who scored a penalty for Borussia Dortmund in the final of the UEFA Champions League in 2012-13? |
| `final-shirt-number` | 20 | NUMBER | بأي رقم قميص لعب ماركوس راشفورد مع مانشستر يونايتد في نهائي كأس الاتحاد الإنجليزي 2023-24؟ | Which shirt number did Marcus Rashford wear for Manchester United in the 2023-24 FA Cup final? |
| `final-winner` | 20 | CLUB | أي فريق فاز بنهائي كأس السوبر الإيطالي في 2017-18؟ | Which team won the final of the Supercoppa Italiana in 2017-18? |
| `final-winning-goal` | 20 | PLAYER | من سجّل هدف الفوز لصالح أتلتيكو مدريد في نهائي الدوري الأوروبي 2017-18؟ | Who scored the winning goal for Atlético Madrid in the 2017-18 UEFA Europa League final? |
| `first-club` | 20 | CLUB | في أي نادٍ بدأ كاكا مسيرته مع الفريق الأول؟ | At which club did Kaká start his senior career? |
| `joined-club-year` | 20 | NUMBER | في أي عام انضم أحمد المحمدي إلى أستون فيلا؟ | In which year did Ahmed Elmohamady join Aston Villa? |
| `joined-in-year` | 20 | CLUB | أي نادٍ انضم إليه برناردو سيلفا قادمًا من مانشستر سيتي عام 2026؟ | Which club did Bernardo Silva join from Manchester City F.C. in 2026? |
| `knocked-out` | 20 | COUNTRY | أي فريق أخرج منتخب تايلاند من دور الـ16 في كأس آسيا 2023؟ | Which team knocked Thailand out in the round of 16 of the 2023 AFC Asian Cup? |
| `league-champion` | 20 | CLUB | أي نادٍ فاز بلقب الدوري الألماني موسم 2020-21؟ | Which club won the Bundesliga title in the 2020-21 season? |
| `league-runner-up` | 20 | CLUB | أي نادٍ حلّ ثانيًا في الدوري الإسباني موسم 2024-25 خلف برشلونة؟ | Which club finished second in the La Liga in the 2024-25 season behind FC Barcelona? |
| `loan-club` | 20 | CLUB | أي نادٍ انضم إليه كاكا على سبيل الإعارة عام 2014؟ | Which club did Kaká join on loan in 2014? |
| `longest-spell-club` | 20 | CLUB | في أي نادٍ قضى إيكر كاسياس أطول فترة في مسيرته؟ | At which club did Iker Casillas spend the longest spell of his career? |
| `nationality` | 20 | COUNTRY | ما الدولة التي يحمل جوزيه مورينيو جنسيتها؟ | Which country's citizenship does José Mourinho hold? |
| `previous-club` | 20 | CLUB | أي نادٍ غادره كاكا للانضمام إلى إيه سي ميلان عام 2013؟ | Which club did Kaká leave to join AC Milan in 2013? |
| `top-scorer` | 20 | PLAYER | من هو هدّاف الدوري الإنجليزي الممتاز موسم 2017-18؟ | Who was the top scorer of the Premier League in the 2017-18 season? |
| `top-scorer-club` | 20 | CLUB | أي نادٍ لعب له روبرت ليفاندوفسكي حين كان هدّاف الدوري الألماني موسم 2017-18؟ | Which club did Robert Lewandowski play for when he was top scorer of the Bundesliga in the 2017-18 season? |
| `top-scorer-goals` | 20 | NUMBER | كم هدفًا سجّل زلاتان إبراهيموفيتش كهدّاف في الدوري الفرنسي الدرجة الأولى موسم 2015-16؟ | How many goals did Zlatan Ibrahimović score as the top scorer of the Ligue 1 in the 2015-16 season? |
| `transfer-buyer` | 20 | CLUB | أي نادٍ ضمّ راداميل فالكاو من أتلتيكو مدريد مقابل 43 مليون يورو حسب التقارير عام 2013؟ | Which club signed Radamel Falcao from Atlético Madrid for a reported €43 million in 2013? |
| `transfer-fee` | 20 | NUMBER | كم مليون يورو دفع تشيلسي حسب التقارير مقابل حكيم زياش عام 2020؟ | How many million euros did Chelsea reportedly pay for Hakim Ziyech in 2020? |
| `transfer-seller` | 20 | CLUB | من أي نادٍ ضمّ مانشستر يونايتد اللاعب ألكس سانشيز مقابل 34 مليون يورو حسب التقارير عام 2018؟ | From which club did Manchester United sign Alexis Sánchez for a reported €34 million in 2018? |
| `world-cup-best-young-player` | 5 | PLAYER | من اختير أفضل لاعب شاب في كأس العالم 2010؟ | Who was named the best young player at the 2010 FIFA World Cup? |
| `world-cup-golden-ball` | 7 | PLAYER | من فاز بجائزة الكرة الذهبية في كأس العالم 2010؟ | Who won the Golden Ball at the 2010 FIFA World Cup? |
| `world-cup-golden-boot` | 7 | PLAYER | من فاز بجائزة الحذاء الذهبي في كأس العالم 2002؟ | Who won the Golden Boot at the 2002 FIFA World Cup? |
| `world-cup-golden-glove` | 7 | PLAYER | من فاز بجائزة القفاز الذهبي في كأس العالم 2014؟ | Who won the Golden Glove at the 2014 FIFA World Cup? |

## 2) مين اللاعب WHO_IS_PLAYER — 120 لاعب
لاعب واحد وتلميحات بتنكشف من الأصعب للأسهل (حتى 10 تلميحات: 7 من المسيرة + 3 إضافية بتتغير من لاعب للتاني).

| نوع التلميح | العدد | مثال (عربي) | مثال (English) |
|---|---|---|---|
| `BIRTH_YEAR` | 120 | من مواليد 1990 | Born in 1990 |
| `CLUB_COUNT` | 120 | عدد أنديته: 4 | Senior clubs: 4 |
| `NATIONALITY` | 120 | الجنسية: إسبانيا | Nationality: Spain |
| `LONGEST_SPELL` | 120 | في نادي تشيلسي من 2001 إلى 2014 | At Chelsea F.C. from 2001 to 2014 |
| `LAST_CLUB` | 93 | آخر أنديته: نادي لاتسيو | Last club: SS Lazio |
| `FIRST_CLUB` | 86 | بدأ مسيرته مع أياكس أمستردام | Started his senior career at AFC Ajax |
| `POSITION` | 66 | يلعب في مركز دفاع | Plays as a defender |
| `HEIGHT` | 52 | الطول: 185 سم | Height: 185 cm |
| `FOOT` | 51 | يلعب بالقدم اليسرى | Left-footed |
| `LOAN` | 39 | انتقل معارًا إلى باريس سان جيرمان عام 2017 | Was loaned to Paris Saint-Germain FC in 2017 |
| `TRANSFER_FEE` | 24 | انضم إلى إنتر ميلان مقابل 74 مليون يورو حسب التقارير عام 2019 | Joined Inter Milan for a reported €74 million in 2019 |
| `WON_WORLD_CUP` | 21 | بطل كأس العالم عام 2022 | World Cup winner in 2022 |
| `BALLON_DOR` | 20 | فاز بالكرة الذهبية 2 مرات | Won the Ballon d'Or 2 times |
| `WON_CHAMPIONS_LEAGUE` | 19 | فاز بدوري أبطال أوروبا عام 2013-14 | Won the Champions League in 2013-14 |
| `SCORED_IN_FINAL` | 10 | سجّل في نهائي دوري أبطال أوروبا 2012-13 | Scored in the 2012-13 UEFA Champions League final |
| `TOP_SCORER` | 9 | هدّاف الدوري الإيطالي موسم 2020-21 | Top scorer of the Serie A in 2020-21 |
| `CAPTAIN_IN_FINAL` | 3 | قاد فريقه كقائد في نهائي دوري أبطال أوروبا 2016-17 | Captained his team in the 2016-17 UEFA Champions League final |

## 3) الخزنة VAULT — 300 خزنة × 4 أسئلة رقمية
الإجابة دايمًا **رقم**. الأربعة لازم يتجابوا مع بعض.

| القالب | العدد | مثال (عربي) | مثال (English) |
|---|---|---|---|
| `TEAM_GOALS` | 231 | كم هدفًا سجل منتخب إيطاليا في مرمى منتخب إسبانيا في نصف نهائي بطولة أمم أوروبا 2020؟ | How many goals did Italy score against Spain in the semi-final of the 2020 UEFA European Championship? |
| `SHIRT_NUMBER` | 214 | بأي رقم قميص لعب جيرارد بيكيه مع برشلونة في نهائي دوري أبطال أوروبا 2014-15؟ | Which shirt number did Gerard Piqué wear for FC Barcelona in the final of the 2014-15 UEFA Champions League? |
| `PLAYER_GOALS` | 161 | كم هدفًا سجل تياغو ألكانتارا في مرمى آرسنال في ذهاب دور الـ16 دوري أبطال أوروبا 2016-17؟ | How many goals did Thiago Alcântara score against Arsenal in the first leg of the round of 16 of the 2016-17 UEFA Champions League? |
| `FINAL_TOTAL_GOALS` | 131 | كم هدفًا سُجل في نهائي دوري أبطال أوروبا 2013-14 دون احتساب ركلات الترجيح؟ | How many goals were scored in the 2013-14 UEFA Champions League final, not counting the shootout? |
| `SHOOTOUT_SCORED` | 122 | كم ركلة ترجيح سجل منتخب إيطاليا في نصف نهائي بطولة أمم أوروبا 2020؟ | How many penalties did Italy score in the shootout of the semi-final of the 2020 UEFA European Championship? |
| `PLAYER_SEASON_GOALS` | 96 | كم هدفًا سجل كريستيانو رونالدو في الدوري الإسباني موسم 2012-13؟ | How many goals did Cristiano Ronaldo score in the 2012-13 La Liga? |
| `TEAM_TOURNAMENT_GOALS` | 96 | كم هدفًا سجل منتخب البرتغال في بطولة أمم أوروبا 2008؟ | How many goals did Portugal score at the 2008 UEFA European Championship? |
| `BIRTH_YEAR` | 69 | في أي عام وُلد مسعود أوزيل؟ | In which year was Mesut Özil born? |
| `BALLON_DOR_COUNT` | 32 | كم مرة فاز فرانز بكنباور بالكرة الذهبية (بالون دور) حتى عام 2025؟ | How many Ballon d'Or awards did Franz Beckenbauer win up to 2025? |
| `EUROPEAN_CUP_TITLES` | 23 | كم لقبًا في كأس أوروبا ودوري الأبطال فاز به بنفيكا حتى عام 2026؟ | How many European Cup and Champions League titles had S.L. Benfica won up to 2026? |
| `TITLES_SINCE_2000` | 15 | كم مرة فاز منتخب ألمانيا بلقب كأس العالم منذ 2000؟ | How many FIFA World Cup titles have Germany won since 2000? |
| `TOURNAMENT_TOTAL_GOALS` | 10 | كم هدفًا سُجل في بطولة أمم أوروبا 2016 كله؟ | How many goals were scored in the whole 2016 UEFA European Championship? |

## 4) الخيط THREAD — 100 خيط × 5 غرف متسلسلة
كل غرفة سؤالها بيشاور على إجابة اللي قبلها. هنا «أول من سجل في النهائي».

| نوع القفزة | العدد | الإجابة | مثال (عربي) | مثال (English) |
|---|---|---|---|---|
| `FINAL_WINNER` | 100 | CLUB | من فاز بنهائي كأس إيطاليا 2022-23؟ | Who won the 2022-23 Coppa Italia final? |
| `SCORED_IN_FINAL_AGAINST` | 95 | CLUB | ضد أي فريق سجّل في نهائي كأس السوبر الألماني 2020-21؟ | Which team did he score against in the 2020-21 DFL-Supercup final? |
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
| `SHARED_CLUBS` | 92 | لاعبون لعبوا لـمانشستر يونايتد وباريس سان جيرمان معًا | 8 | Players who played for both Manchester United and Paris Saint-Germain |
| `ASSISTERS` | 81 | صانعو أهداف ليفربول في دوري أبطال أوروبا 2018-19 | 12 | Liverpool assist providers in the 2018-19 UEFA Champions League |
| `SCORERS` | 77 | هدافو إشبيلية في الدوري الأوروبي 2013-14 | 10 | Sevilla scorers in the 2013-14 UEFA Europa League |
| `HONOUR_WINNERS` | 66 | تشكيلة ريال مدريد في نهائي دوري أبطال أوروبا 2023-24 | 23 | Real Madrid squad in the 2023-24 UEFA Champions League final |
| `SCORERS_OVER` | 24 | لاعبون سجلوا 10 أهداف أو أكثر في الدوري الفرنسي الدرجة الأولى موسم 2023-24 | 10 | Players with 10 or more goals in the 2023-24 Ligue 1 |
| `TOURNAMENT_SQUAD` | 19 | قائمة فرنسا في كأس العالم 2014 | 23 | France squad at the 2014 World Cup |
| `FINAL_SCORERS` | 1 | لاعبون سجلوا في نهائي كأس إيطاليا بين 2013 و2025 | 25 | Players who scored in a Coppa Italia final, 2013-2025 |

## انفرادة EXCLUSIVE — 120 لعبة
في الأوض بس (3+ لاعبين): تكتب أسماء من القائمة ومحدش غيرك كتبها فتاخد النقطة.

| نوع القائمة | العدد | مثال (عربي) | عدد الإجابات | مثال (English) |
|---|---|---|---|---|
| `ASSISTERS` | 120 | صانعو أهداف بايرن ميونخ في كأس ألمانيا 2017-18 | 13 | FC Bayern Munich assist providers in the 2017-18 DFB-Pokal |
| `SCORERS` | 108 | هدافو يوفنتوس في دوري أبطال أوروبا 2015-16 | 8 | Juventus scorers in the 2015-16 UEFA Champions League |
| `SHARED_CLUBS` | 58 | لاعبون لعبوا لـبنفيكا وأتلتيكو مدريد معًا | 25 | Players who played for both S.L. Benfica and Atlético Madrid |
| `HONOUR_WINNERS` | 30 | تشكيلة ليفربول في نهائي كأس الاتحاد الإنجليزي 2021-22 | 20 | Liverpool squad in the 2021-22 FA Cup final |
| `SCORERS_OVER` | 24 | لاعبون سجلوا 12 أهداف أو أكثر في الدوري الإنجليزي الممتاز موسم 2022-23 | 13 | Players with 12 or more goals in the 2022-23 Premier League |
| `TOURNAMENT_SQUAD` | 19 | قائمة فرنسا في كأس العالم 2006 | 23 | France squad at the 2006 World Cup |
| `FINAL_SCORERS` | 1 | لاعبون سجلوا في نهائي كأس إيطاليا بين 2013 و2025 | 25 | Players who scored in a Coppa Italia final, 2013-2025 |

## الهجمة HEX — 60 لوحة
لوحة حروف سداسية، كل خلية فيها 3 أسئلة من نفس أنواع القوائم اللي فوق، والإجابة اسم بيبدأ بحرف الخلية.

| نوع السؤال | العدد | مثال (عربي) | مثال (English) |
|---|---|---|---|
| `SCORERS` | 1932 | هدافو بايرن ميونخ في دوري أبطال أوروبا 2017-18 | FC Bayern Munich scorers in the 2017-18 UEFA Champions League |
| `ASSISTERS` | 1521 | صانعو أهداف توتنهام هوتسبير في الدوري الإنجليزي الممتاز 2021-22 | Tottenham Hotspur assist providers in the 2021-22 Premier League |
| `SHARED_CLUBS` | 661 | لاعبون لعبوا لـباريس سان جيرمان وتشيلسي معًا | Players who played for both Paris Saint-Germain and Chelsea |
| `HONOUR_WINNERS` | 240 | تشكيلة باريس سان جيرمان في نهائي كأس الأبطال الفرنسي 2013-14 | Paris Saint-Germain squad in the 2013-14 Trophée des Champions final |
| `SCORERS_OVER` | 76 | لاعبون سجلوا 12 أهداف أو أكثر في الدوري الإسباني موسم 2017-18 | Players with 12 or more goals in the 2017-18 La Liga |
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

- الـ bundle فيه **1940** سؤال من 16 لعبة.
- قوالب أسئلة نصية حقيقية: البازر 39 + تلميحات مين اللاعب 17 + الخزنة 12 + الخيط 10 + قوائم المزاد/انفرادة/الهجمة 7 = **85 قالب**.
- تتولّد بـ: `cd data && .venv/bin/python -m kb bundle ...` (الأمر الكامل في CLAUDE.md §6)، والتفاصيل في `docs/architecture/07-football-data-and-questions.md` §5.8.
