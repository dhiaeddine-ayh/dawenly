# خريطة مطابقة وظائف دوّنلي بين الباكند وتطبيق فلاتر
# Flutter Dawenli Complete Functionality Parity Map

> **تاريخ التوثيق:** 16 سبتمبر 2026  
> **الإصدار:** 2.0  
> **القاعدة الحاكمة:**  
> 1. **الواجهة المعتمدة (Approved UI):** واجهة تطبيق فلاتر الحالية معتمدة شكلياً بنسبة 100% (ألوان، خطوط، بطاقات سكتش، مسافات، هوية عربية RTL) ولا يجوز المساس بها أو إعادة تصميمها.  
> 2. **عقل التطبيق الأصلي (Authoritative Brain):** مستودع دوّنلي الأصلي وخادم Node.js مع SQLite وOpenAI Agent يمثل المصدر الوحيد للحقيقة في قواعد الأعمال، استدعاء الأدوات، الذاكرة، والاستعلام. لا يُعاد كتابة الـ Agent داخل فلاتر، بل يتم ربطه بالكامل عبر HTTPS API.

---

## 1. جدول المطابقة الشامل للوظائف (Complete Parity Matrix)

| # | الميزة (Feature) | المصدر الأصلي (Original Source) | مسار الـ API (Endpoint) | الدالة/الكلاس في فلاتر (Flutter Implementation) | الحالة الحالية (Status) | العمل الناقص المطلوب (Missing Work) |
|---|---|---|---|---|---|---|
| **1** | **التسجيل النصي للوكيل (Text Agent Logging)** | `src/agent.js` (`runAgent`), `src/server.js` | `POST /api/log` | `DataProvider.runAgentLog()`, `ComposerCard` | جزئي (Partial) | ربط عرض الإيصالات (`receipts`) المنفصلة وتنبيهات المعالجة وتحديث كافة التابات فور الرد |
| **2** | **التسجيل الصوتي ومعالجة الوكيل (Voice Logging & Agent)** | `src/server.js` (L1110), `src/openai.js` (`transcribe`), `src/agent.js` | `POST /api/voice` | `VoiceProvider.stopAndSend()`, `VoiceModal` | جزئي (Partial) | إرسال `audio/m4a` للباكند، استلام `{ transcript, reply, receipts }` وتحديث بيانات التطبيق |
| **3** | **حماية تكرار الصوت (Voice Duplicate Protection)** | `src/server.js` (L1125 `recentIdenticalConversation`) | `POST /api/voice` | يعتمد على رد الباكند | جزئي (Partial) | التعامل مع حقل `duplicate: true` وتنبيه المستخدم بأن التسجيل مسجل مسبقاً |
| **4** | **حفظ الصوت التلقائي باليوميات (Voice Journal Fallback)** | `src/agent.js` (L901 `voice-autosave`) | `POST /api/voice` | يُدار بالكامل عبر السيرفر | جاهز (Complete) | السيرفر يحفظ التسجيلات الصوتية الطويلة تلقائياً في اليوميات |
| **5** | **استدعاء الأدوات المتعددة (Multi-Tool Calling)** | `src/agent.js` (L851 `TOOLS`) | `POST /api/log`, `POST /api/voice` | يُدار بالكامل عبر السيرفر | جاهز (Complete) | السيرفر ينفذ الأدوات المتعددة؛ فلاتر يستقبل النتائج ويعرض الإيصالات |
| **6** | **فهم وحساب التواريخ الطبيعية (Natural Date Resolution)** | `src/agent.js` (L723 `buildSnapshot`, `past_days`, `next_days`) | `POST /api/log`, `POST /api/voice` | يُدار بالكامل عبر السيرفر | جاهز (Complete) | السيرفر يحلل "امبارح"، "الأسبوع اللي فات"، "الخميس" ويربطها بالتواريخ |
| **7** | **الذاكرة قصيرة المدى (Short-Term Conversation Memory)** | `src/agent.js` (L831 `recentConversations`), `src/db.js` | `POST /api/log`, `POST /api/voice` | يُدار بالكامل عبر السيرفر | جاهز (Complete) | السيرفر يمرر آخر 8 محادثات للموديل تلقائياً في كل استدعاء |
| **8** | **الذاكرة التوضيحية (Clarification Dialogues)** | `src/agent.js` (L802 `SYSTEM_PROMPT`) | `POST /api/log` | `ComposerCard`, `ChatScreen` | جزئي (Partial) | إرسال رد المستخدم التوضيحي للباكند ليكمل العملية التلقائية بدون تشويش |
| **9** | **الذاكرة الدائمة للمستخدم (Long-Term Profile Memory)** | `src/agent.js` (`remember`), `src/db.js` (`profile_facts`), `src/server.js` | `GET/POST/DELETE /api/profile` | لا يوجد واجهة منفصلة في فلاتر حالياً | مفقود (Missing) | إضافة مودال أو شاشة "دوّنلي يعرف عنك إيه" لعرض وتعديل حقائق البروفايل |
| **10** | **حماية تكرار العمليات المالية (Finance Duplicate Protection)** | `src/agent.js` (L436 `seenFinance`, `normNote`), `src/db.js` | `POST /api/log`, `POST /api/finance` | يُدار بالكامل عبر السيرفر | جاهز (Complete) | السيرفر يمنع تكرار نفس القيد المالي في نفس الرسالة أو آخر 3 أيام |
| **11** | **تصحيح العمليات المالية (Finance Correction & Deletion)** | `src/agent.js` (`delete_finance`, `log_finance`) | `POST /api/log` | يُدار بالكامل عبر السيرفر | جاهز (Complete) | الوكيل يجلب القيد القديم ويحذفه ثم يسجل القيد الجديد دون تكرار |
| **12** | **إدارة المعاملات المالية (Finance CRUD)** | `src/server.js` (L784, 1352, 1072, 1236), `src/db.js` | `GET /api/finance`, `POST /api/finance`, `PUT /api/finance/:id`, `DELETE /api/finance/:id` | `DataProvider` (add/update/delete/load) | مكتمل (Complete) | تم تحويل العملات إلى الدينار الجزائري `د.ج` ومطابقة الواجهة 1-إلى-1 |
| **13** | **ميزانية وهدف الشهر (Finance Budget & Goal)** | `src/server.js` (L1269, 1275), `src/db.js` (`finance_budget`) | `GET /api/finance-budget`, `PUT /api/finance-budget` | `DataProvider.saveFinanceBudget()`, `FinancesTab` | مكتمل (Complete) | تم ربطه بنقطة النهاية وعرض أشرطة التقدم والتنبيهات بالدينار |
| **14** | **الأصول وصافي الثروة (Assets & Net Worth)** | `src/server.js` (L1284, 1295, 1342, 1348), `src/db.js` | `GET /api/assets`, `POST /api/assets`, `PUT /api/assets/:id`, `DELETE /api/assets/:id` | `DataProvider`, `AssetsTab` | مكتمل (Complete) | إدارة الذهب والسيولة والالتزامات وعرض صافي الثروة |
| **15** | **أسعار السوق الحية للذهب والعملات (Market Rates)** | `src/server.js` (L1290, 1303, 1332), `src/db.js` (`asset_market`) | `GET /api/market`, `POST /api/assets/refresh-prices`, `PUT /api/assets/market` | `DataProvider.refreshMarketRates()`, `AssetsTab` | مكتمل (Complete) | تحديث الأسعار الحية مع دعم القيمة المرجعية بالدينار الجزائري |
| **16** | **إدارة السجلات الصحية (Health Records CRUD)** | `src/server.js` (L789, 1371, 1073, 1237), `src/db.js` | `GET /api/health`, `POST /api/health`, `PUT /api/health/:id`, `DELETE /api/health/:id` | `DataProvider.addHealth()`, `HealthTab` | جزئي (Partial) | إضافة التعديل والحذف المباشر للسجلات الصحية من قائمة الأعراض |
| **17** | **خريطة الجسم التفاعلية (Interactive Body Map)** | `public/app.js` (`#bodySvg`), `src/agent.js` (`REGIONS`) | `GET /api/health` | `DaftarBodyMap`, `HealthTab` | مكتمل (Complete) | رسم تفاعلي متجاوب يدعم مناطق: راس، صدر، معدة، بطن، ذراعين، ساقين |
| **18** | **متابعة الحالات الصحية المزمنة (Conditions Tracking)** | `src/agent.js` (`track_condition`), `src/server.js` (L804, 1256, 1240) | `GET /api/conditions`, `PUT /api/conditions/:id/close`, `DELETE /api/conditions/:id` | غير موجود في `HealthTab` حالياً | مفقود (Missing) | إضافة قسم متابعة الحالات (الحالات النشطة، تاريخ البداية والنهاية، زر الإغلاق) |
| **19** | **تقرير الطبيب للأعراض (Doctor Condition Report)** | `src/server.js` (L1218), `src/openai.js` (`doctorReport`) | `GET /api/conditions/:id/report` | غير مربوط في فلاتر | مفقود (Missing) | عرض التقرير الملخص للطبيب والخط الزمني للأعراض في دايلوج مخصص |
| **20** | **إدارة العادات والستريك (Habits Tracking & Streaks)** | `src/server.js` (L814, 1381, 1080, 1242), `src/db.js` | `GET /api/habits`, `POST /api/habits`, `PUT /api/habits/:id`, `DELETE /api/habits/:id` | `DataProvider.addHabit()`, `HabitsTab` | مكتمل (Complete) | إنشاء وتعديل وحذف العادات مع دعم النوعين (do / quit) |
| **21** | **تسجيل وإلغاء إنجاز العادة (Log/Unlog Habit Day)** | `src/server.js` (L1389, 1395), `src/db.js` (`habit_logs`) | `POST /api/habits/:id/log`, `DELETE /api/habits/:id/log` | `DataProvider.toggleHabit()`, `HabitsTab` | مكتمل (Complete) | تبديل إنجاز العادة وحساب الستريك وإرسال التاريخ للسيرفر |
| **22** | **إدارة الأهداف (Goals CRUD)** | `src/server.js` (L794, 1403, 1077, 1238), `src/db.js` | `GET /api/goals`, `POST /api/goals`, `PUT /api/goals/:id`, `DELETE /api/goals/:id` | `DataProvider.addGoal()`, `GoalsTab` | مكتمل (Complete) | إنشاء وتعديل وحذف الأهداف والوحدات والمواعيد النهائية |
| **23** | **تحديث تقدم الهدف (Goal Current Progress & Add Amount)** | `src/agent.js` (`upsert_goal`), `src/server.js` (L1419) | `PUT /api/goals/:id/current` | `DataProvider`, `GoalsTab` | مكتمل (Complete) | تحديث نسبة الإنجاز والفرق بين الزيادة وتعيين الإجمالي |
| **24** | **سجل تقدم الهدف (Goal Progress Log)** | `src/server.js` (L1427, 1433, 1439), `src/db.js` (`goal_log`) | `GET /api/goals/:id/log`, `DELETE /api/goals/log/:logId`, `PUT /api/goals/log/:logId` | غير معروض في مودال الهدف | مفقود (Missing) | إمكانية عرض سجل الزيادات وحذف أو تعديل بند في سجل الهدف |
| **25** | **المتتبعات الرقمية اليومية (Daily Numerical Metrics)** | `src/agent.js` (`log_metric`), `src/server.js` (L1447, 1452, 1465, 1471), `src/db.js` | `GET/POST /api/metrics`, `POST /api/metrics/:id/day`, `GET /api/metrics/:id/history` | غير مدمج في فلاتر حالياً | مفقود (Missing) | إضافة كروت المتتبعات (ساعات العمل، الخطوات، المياه) وتسجيل أرقام اليوم |
| **26** | **إدارة المهام والتقويم (Tasks CRUD & Due Times)** | `src/server.js` (L840, 847, 1075, 865), `src/db.js` | `GET /api/tasks`, `POST /api/tasks`, `PUT /api/tasks/:id`, `DELETE /api/tasks/:id` | `DataProvider.addTask()`, `TasksTab` | مكتمل (Complete) | دعم المهام العامة والمهام المجدولة بتاريخ ووقت وملاحظات |
| **27** | **إتمام وإعادة فتح المهام (Task Done / Reopen)** | `src/server.js` (L855, 860), `src/db.js` | `PUT /api/tasks/:id/done`, `PUT /api/tasks/:id/reopen` | `DataProvider.toggleTask()`, `TasksTab` | مكتمل (Complete) | تبديل حالة المهمة وتحديث التقويم والمهام المعلقة فورياً |
| **28** | **اليوميات وسجل الدفتر (Journal Entries)** | `src/server.js` (L779, 1074, 1235), `src/db.js` (`entries`) | `GET /api/entries`, `PUT /api/entries/:id`, `DELETE /api/entries/:id` | `DataProvider`, `DafterTab` | مكتمل (Complete) | عرض اليوميات، الملخص، المزاج، التاجز، والنص الكامل |
| **29** | **عصف الخواطر (Thoughts / Free Flow)** | `src/server.js` (L1142, 1147, 1154, 1159), `src/db.js` | `GET/POST/DELETE /api/thoughts`, `POST /api/thoughts/voice` | `DataProvider`, `DafterTab` (تبويب الخواطر) | مكتمل (Complete) | حفظ النصوص والخواطر الصوتية الخام بدون تفكيك |
| **30** | **الأفكار والخطط (Ideas & Plans)** | `src/server.js` (L872, 877, 884, 1078), `src/db.js` | `GET/POST /api/ideas`, `PUT /api/ideas/:id/status`, `DELETE /api/ideas/:id` | `DataProvider`, `DafterTab` (تبويب الأفكار) | مكتمل (Complete) | إضافة الأفكار ومتابعة حالتها (`inbox` / `planned` / `done`) |
| **31** | **المشاكل والهموم ومتابعتها (Problems Tracking)** | `src/agent.js` (`log_problem`, `resolve_problem`), `src/server.js` (L891) | `GET/POST /api/problems`, `PUT /api/problems/:id/status`, `DELETE /api/problems/:id` | `DataProvider`, `DafterTab` (تبويب المشاكل) | مكتمل (Complete) | تسجيل المشاكل وتحديث حالتها (`active` / `working` / `resolved`) |
| **32** | **الوجبات والأكل (Meals Logging)** | `src/agent.js` (`log_meal`), `src/server.js` (L809, 1076, 1241), `src/db.js` | `GET /api/meals`, `PUT/DELETE /api/meals/:id` | غير معروض في تبويب مستقل | مفقود (Missing) | عرض الوجبات في تبويب الصحة أو الدفتر وإمكانية تعديلها وحذفها |
| **33** | **مركز الملفات وتصنيف الرؤية (Files Center & AI Vision)** | `src/server.js` (L1003, 1045, 1050, 1062), `src/openai.js` | `POST /api/files`, `GET /api/files`, `GET /api/files/:id/raw`, `DELETE /api/files/:id` | يوجد زر في القائمة الجانبية فقط | مفقود (Missing) | شاشة رفع واستعراض وتصنيف المستندات والصور (روشتات، تحاليل، فواتير) |
| **34** | **شات اسأل دوّنلي النصي (Ask Dawenli Text Q&A)** | `src/server.js` (L910 `chatAboutJournal`), `src/openai.js` | `POST /api/ask`, `GET/DELETE /api/ask/history` | `ChatProvider.sendMessage()`, `ChatScreen` | مكتمل (Complete) | بحث سياقي في تدوينات وماليات وصحة وأهداف وعادات المستخدم |
| **35** | **شات اسأل دوّنلي بالصوت (Ask Dawenli Voice Q&A)** | `src/server.js` (L951) | `POST /api/ask/voice` | `ChatScreen` | جزئي (Partial) | إرسال صوت السؤال مباشرة واستلام التفريغ والرد السياقي |
| **36** | **تحويل النص إلى كلام (Text to Speech - TTS)** | `src/server.js` (L983), `src/openai.js` (`textToSpeech`) | `POST /api/tts` | `ChatScreen._speakMessage()` | مكتمل (Complete) | تشغيل الردود الصوتية عبر الباكند باستخدام Deepgram أو OpenAI |
| **37** | **التحليل الأسبوعي لليوميات (Analyze Entries)** | `src/server.js` (L1186), `src/openai.js` (`analyzeEntries`) | `GET /api/analyze?days=7` | غير متصل في `DafterTab` | مفقود (Missing) | زر "حلّلي أيامي" في الدفتر مع عرض التحليل الودود للمزاج والأنماط |
| **38** | **التقرير الشامل الموحد (Unified Comprehensive Report)** | `src/report.js` (`buildReportData`), `src/openai.js` (`unifiedReport`) | `GET /api/report?days=30` | غير متصل في فلاتر | مفقود (Missing) | زر وتوليد التقرير الشامل (النفسية + الصحة + العادات + الفلوس) وعرضه |
| **39** | **الإشعارات والتنبيهات داخل التطبيق (In-App Notifications)** | `src/server.js` (L763, 771), `src/db.js` (`notifications`) | `GET /api/notifications`, `POST /api/notifications/read` | `DataProvider`, `NotifModal` | مكتمل (Complete) | جلب الإشعارات، عداد غير المقروء، وتعليمها كمقروءة |
| **40** | **التذكير اليومي (Daily Check-in)** | `src/scheduler.js` (L44), `src/agent.js` (`composeCheckin`) | السيرفر ينشئ الإشعار في جدول `notifications` | يصل عبر `GET /api/notifications` | مكتمل (Complete) | السيرفر يفحص النواقص ويسأل المستخدم ويخزنها في المحادثات |
| **41** | **تذكير اليوميات 10م (10 PM Journal Reminder)** | `src/scheduler.js` (L65), `src/db.js` (`activeUsersWithoutEntry`) | السيرفر ينشئ الإشعار في جدول `notifications` | يصل عبر `GET /api/notifications` | مكتمل (Complete) | السيرفر يرسل تذكير لمن لم يسجل يومياته بحلول العاشرة مساءً |
| **42** | **تذكير المهام في موعدها (Task Time Reminders)** | `src/scheduler.js` (L23), `src/db.js` (`dueTaskReminders`) | السيرفر ينشئ الإشعار في جدول `notifications` | يصل عبر `GET /api/notifications` | مكتمل (Complete) | السيرفر يفحص كل دقيقة المهام المستحقة وينشئ تنبيهاً |
| **43** | **التأمل الأسبوعي (Weekly Reflection)** | `src/scheduler.js` (L80), `src/openai.js` (`analyzeEntries`) | السيرفر ينشئ الإشعار في جدول `notifications` | يصل عبر `GET /api/notifications` | مكتمل (Complete) | السيرفر يلخص الأسبوع ويرسله كإشعار تأمل أسبوعي |
| **44** | **المصادقة وإدارة الجلسات (Auth & Session Isolation)** | `src/server.js` (L351, 704, 387), `src/db.js` | `POST /api/login`, `GET /api/me`, `POST /api/logout` | `AuthProvider`, `ApiClient` | مكتمل (Complete) | دعم Bearer Token وعزل بيانات المستخدم بالكامل |
| **45** | **تتبع تكلفة الذكاء الاصطناعي (AI Usage Tracking)** | `src/server.js` (L715, 721), `src/db.js` (`ai_usage`) | `GET /api/my-usage`, `GET /api/my-usage/details` | غير معروض في فلاتر | مفقود (Missing) | إظهار التكلفة التقديرية واستخدام التوكنز في الإعدادات أو القائمة |
| **46** | **الإبلاغ عن المشاكل (Bug Reporting)** | `src/server.js` (L1485), `src/config.js` | `POST /api/report` | `DataProvider.reportIssue()` | مكتمل (Complete) | إرسال البلاغ ورقم الإصدار واسم الصفحة إلى نظام البلاغات بالسيرفر |

---

## 2. تقرير التدقيق الفني (Detailed Technical Audit)

### أ. ما يعمل حالياً في فلاتر (Current Flutter Functionality)
1. **واجهة المستخدم المعتمدة (Approved Visual Presentation)**:
   - كافة الشاشات والتابات التسعة مكتملة التصميم وتطابق الهوية السكتش بالألوان والخطوط (`Lemonada` و `Tajawal`) وكروت الرسم اليدوي (`SketchCard`, `SketchButton`, `SketchChip`).
2. **إدارة الماليات والميزانية والأصول**:
   - مطابقة تامة 1-إلى-1 لصفحة الماليات بالويب مع التحويل الكامل للدينار الجزائري (`د.ج` / `DZD`).
   - بطاقات إحصائيات 4، رسم شريطي لـ 6 شهور، بطاقات التصنيفات التفاعلية، بطاقة الميزانية مع التنبيهات، والأصول وصافي الثروة.
3. **المهام والعادات والأهداف**:
   - شاشات المهام والتقويم، العادات والستريك، والأهداف وتقدمها متصلة بنقاط النهاية المقابلة في السيرفر مع التحديث اللحظي.
4. **شات "اسأل دوّنلي" والنطق الصوتي (TTS)**:
   - يتصل بـ `/api/ask` ويبحث في سياق اليوميات والماليات والأهداف الحقيقية للشخص، مع إمكانية نطق الردود عبر `/api/tts`.
5. **الكومبوزر الصوتي والتسجيل**:
   - تسجيل الميكروفون المباشر وتوليد ملفات `m4a` ورفعها لخادم Node.js.

### ب. ما هو جزئي (Partial Functionality)
1. **عرض الإيصالات (Receipts) في الكومبوزر**:
   - `runAgentLog` و `VoiceProvider` يستقبلان حقل `receipts` (مثل: `📝 يوميات (2026-09-16)`، `💰 ➖ صرف: 500 د.ج`)، لكن الواجهة تعرض فقط الـ `reply` دون عرض قائمة الإيصالات في كارت مستقل كما يفعل الويب.
2. **المكالمة الصوتية المباشرة في الشات (Live Voice Turn-taking)**:
   - واجهة الشات بها زر المايك ومحدد النطاقات، وتحتاج ربط زر التحدث بـ `/api/ask/voice` لتمكين المحادثة الصوتية المستمرة.
3. **حماية التكرار في التسجيل الصوتي**:
   - الباكند يرجع `duplicate: true` إذا كان نفس التسجيل مكرراً، ويجب على الواجهة تنبيه المستخدم بدلاً من المعاملة كخطأ.

### ج. ما هو مفقود ومطلوب تنفيذه (Missing Functionality)
1. **تحليل اليوميات (Analyze / "حلّلي أيامي")**:
   - إضافة زر "حلّلي أيامي" في تبويب اليوميات لاستدعاء `GET /api/analyze?days=7` وعرض تحليل المزاج والأنماط المتكررة.
2. **التقرير الشامل الموحد (Unified Report)**:
   - إتاحة طلب التقرير الشامل لـ 30 يوماً عبر `GET /api/report?days=30` الذي يجمع النفسية، الصحة، العادات، الأهداف، والماليات.
3. **متابعة الحالات الصحية وتقرير الطبيب (Health Conditions & Doctor Report)**:
   - إضافة قسم "متابعة الحالات الصحية" داخل `HealthTab` لعرض الحالات النشطة (`GET /api/conditions`)، وإمكانية إغلاقها (`PUT /api/conditions/:id/close`)، وعرض تقرير الطبيب التلخيصي (`GET /api/conditions/:id/report`).
4. **المتتبعات الرقمية اليومية (Daily Metrics)**:
   - دعم متتبعات الأرقام اليومية (`/api/metrics`) مثل ساعات العمل، لترات المياه، وعدد الخطوات.
5. **ذاكرة دوّنلي الثابتة عن المستخدم (Profile Facts)**:
   - ربط نافذة أو شاشة "دوّنلي يعرف عنك إيه" بـ `/api/profile` لعرض الحقائق الثابتة التي استنتجها الوكيل (هوية، تخصص، أمراض مزمنة، تفضيلات).
6. **مركز الملفات وتصنيف الرؤية (Files Center & Vision)**:
   - تمكين رفع الصور والمستندات (روشتة، تحليل، فاتورة) وعرض تصنيف الذكاء الاصطناعي لها عبر `/api/files`.
7. **تفاصيل تكلفة الذكاء الاصطناعي (AI Usage Tracking)**:
   - عرض استهلاك التوكنز والتكلفة التقديرية عبر `/api/my-usage`.

---

## 3. توافق الـ API واختلافات البيئة (API Compatibility & Nuances)

1. **صيغة وتنسيق الصوت (Audio Format Compatibility)**:
   - تطبيق Flutter يسجل بصيغة `audio/m4a` أو `aac`.
   - خادم Node.js في `src/server.js` (السطور 965 و 1119) يكتشف الامتداد عبر:
     ```javascript
     const ext = ct.includes("ogg") ? "ogg" : ct.includes("m4a") ? "m4a" : ct.includes("wav") ? "wav" : ct.includes("mp4") ? "mp4" : "webm";
     ```
     مما يعني أن إرسال ملفات `m4a` مع هيدر `Content-Type: audio/m4a` مدعوم بالكامل على الخادم ومتوافق مع Whisper دون أي تعديل في الباكند.
2. **عناوين الاتصال بالخادم (Configurable Base URL)**:
   - تجنب الـ Hardcoding لـ `localhost`.
   - على الهاتف الحقيقي (مثل `Infinix X6880` المتصل حالياً)، `localhost` يشير إلى الهاتف نفسه وليس إلى جهاز التطوير.
   - كلاس `ApiClient` يدعم حفظ وتعديل الـ `dawenly_base_url` ليعمل عبر الـ IP المحلي لجهاز الكمبيوتر (مثل `http://192.168.1.x:3000`) أو دومين الإنتاج.
3. **الجلسات والمصادقة (Authentication & Authorization)**:
   - الباكند يعتمد على `extractToken(req, "dawenli_session")` التي تفحص كلاً من الكوكيز وهيدر `Authorization: Bearer <token>`.
   - تطبيق فلاتر يرسل التوكن في هيدر `Authorization: Bearer` في جميع الطلبات، وهو ما يضمن عزل المستخدمين التام في بيئة الإنتاج.
4. **الإشعارات المجدولة (Scheduled Notifications)**:
   - السيرفر يجدول المهام ويفحصها كل 30 ثانية في `src/scheduler.js`.
   - كل تنبيه مجدول (Check-in، تذكير 10م، تذكير مهمة، تأمل أسبوعي) يُحفظ فوراً في جدول `notifications` في SQLite.
   - تطبيق فلاتر يقرأ هذه التنبيهات مباشرة عبر `GET /api/notifications` ويعرضها في أيقونة الجرس ومودال الإشعارات.

---

## 4. هل توجد تعديلات ضرورية على الباكند؟ (Backend Modifications Verdict)

**النتيجة: لا توجد حاجة لأي تعديلات جوهرية على خادم Node.js.**
خادم `src/server.js` و `src/agent.js` و `src/db.js` مكتمل بنسبة 100% ويغطي كافة العمليات المطلوبة من خلال 46 نقطة نهاية (Endpoints) مبنية ومحمية وجاهزة للاستخدام من قبل تطبيق فلاتر.

---

## 5. خطة التنفيذ المرحلية (Execution Roadmap)

وفقاً للتسلسل المنصوص عليه حرفياً في المتطلبات:

- **المرحلة 3:** التحقق من المصادقة وتثبيت الـ API Client على عنوان الخادم الصحيح.
- **المرحلة 4 و 5:** تفعيل الـ Text Agent (`POST /api/log`) وربط الإيصالات (`receipts`) والتحديث الشامل.
- **المرحلة 6 و 8:** ربط شات "اسأل دوّنلي" النصي والصوتي (`/api/ask` و `/api/ask/voice`).
- **المرحلة 7 و 9:** تفعيل التسجيل الصوتي المباشر (`POST /api/voice`) وتشغيل نطق الردود (`POST /api/tts`).
- **المرحلة 10 إلى 14:** تأكيد المزامنة الحية لـ (المالية، الصحة، العادات، الأهداف، المهام والتقويم).
- **المرحلة 15 إلى 17:** تعزيز الدفتر والخواطر والأفكار والمشاكل وربط الوجبات.
- **المرحلة 18:** دمج التحليلات الأسبوعية (`/api/analyze`) والتقرير الشامل (`/api/report`) ومتابعة الحالات الصحية (`/api/conditions`).
- **المرحلة 19:** ربط الإشعارات التلقائية والتنبيهات المجدولة.
- **المرحلة 20:** الفحص الشامل واختبار سيناريوهات الوكيل الـ 15 دون المساس بالواجهة المعتمدة.
