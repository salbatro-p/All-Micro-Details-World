# Quartz Lookout — مسار اختياري، ومعرفة كتبان فالعالم

هادي نتيجة تطبيق [مراجعة عالم Palworld](PALWORLD_SURVIVAL_WORLD_REVIEW_AR.md) بلا تبديل فلسفة WILDHAVEN. المسافة بوحدها ماشي التطوّر: حاجة كتجيبها فالخرجة كتردك لطاولة الخدمة، وكتعطيك قدرة كتبان فالخرجة الموالية.

## شنو يقدر يدير اللاعب؟
- من بعد الفانوس والجسر كاينة **Shore Lookout**. عندها طريق تحتاني محمي وطريق فوقاني أسرع ومعرّض لهبّات خفيفة. العلامات كاينة فالعالم، واللاعب ما محتاجش يسجّل مهمة أو يشعل التوجيه.
- عرق كوارتز فالمسار الساحلي كيتجمع بنفس نظام ضربة المطرقة والرصيد الموجود. رجع لطاولة الخدمة وصنع العدسة من خلال Field Kit باستعمال وصفة اللعبة الحالية (2 كوارتز + 2 خشب، طاولة، وعينة معروفة).
- من نفس حامل العدسة، قارن **Unaided view** و **Fit the quartz lens**. الكاميرا ما تحركتش: غير زاوية الرؤية تضييقات من 61° لـ23°. هذا تقريب بصري داخل اللعبة، ماشي محاكاة لصناعة العدسات أو تجربة مخبرية.
- الأثر كيبان أوضح بالعدسة، ولكن المدخل مفتوح وتقدر تمشي ليه من الطريقين بلا عدسة ولا شرط مخفي. أنفا كيلقى أثر موجة محفورة فالمدخل؛ ما كاين لا حوار مفروض، لا شخص جديد، لا كشف لسر البوابة. الفحص ما كيعطيش علم أو زجاج مجاناً وما كيعوّضش تجربة ASAG.

## صور فعلية من Godot
- [من نفس البلاصة قبل العدسة](evidence/quartz-lookout-before.jpg)
- [من بعد تركيب العدسة](evidence/quartz-lookout-after.jpg)
- [عرق الكوارتز فالمسار](evidence/quartz-lookout-sample.jpg)
- [قرب المدخل بلا عدسة](evidence/quartz-inlet-on-foot.jpg)

المراجعة التصويرية الأولى بينات أن عدسة الحامل نفسها كانت كتحجب الكاميرا على الرغم من مرور اختبار التصادم. تصلّح موضع الكاميرا قدّام الحامل، وتعاود تصوّر المشهدين من نقطة موحّدة. كما تفتح المسار المحمي حول شجرة كانت كتحبسو. هاد الشغل كيزيد خرجة واحدة، ماشي قارة جديدة أو تقييم نهائي للفصل.

## Technical verification
Godot 4.7.2 Windows: 17/17 native expedition checks, 21/21 with actual OpenGL images on Quadro P1000, and 256/256 regression assertions (139 Chapter, 14 Controls, 7 Headland, 14 Span, 34 Fieldcraft, 48 Relay Chart). The test walks both coastal routes at the default seed, acquires legitimate materials and the sample, returns to the existing crafting workflow, and checks same camera transform, narrower FOV, frozen world during inspection, no lens requirement at the ruin and no gateway or ASAG experiment promotion. The fixture repositions the player between the camp and the expedition area; it does not measure the full round-trip time. Pack cold-boot SHA-256 `9234265f18a6d5f06ea041988fb232cc1e5ff693e012b7dd8613d636c524f3ab`.

Existing save schema and input bindings are unchanged. Position and prior-building guards omit this optional fixture where it would conflict; unsupported wet layouts are omitted. No human playtest or Android support proof and no gate promoted. All artifacts are procedural runtime code or QA images; no new external runtime asset, private Drive or registry change. Rollback by reverting the commit/restoring the previous scripts; old player profiles are retained.

[Follow-up: continuous no-hints replay and clearer trail split](SHORE_LOOKOUT_READABILITY.md).
