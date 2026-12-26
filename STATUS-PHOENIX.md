# Phoenix — حالة تجهيز بناء GitHub Actions (2026-12-26)

## ما تم
- فُكّ `Phoenix-Browser-v0.1.zip` (33.8MB) — 3371 ملفًا، 54MB، فورك
  Zen على Firefox 162.0.2، هوية Phoenix في `surfer.json` و
  `configs/branding/` (شعارات وICO)، إعدادات رام في
  `prefs/phoenix/ram.yaml` و`services.yaml` موجودة فعلًا.
- لا أسرار في المشروع: لا مفاتيح خاصة ولا توكنات (ملفات .pem
  الموجودة تجهيزات اختبار موروثة، و`build/signing/public_key.der`
  مفتاح عام؛ المفتاح الخاص يُولَّد وقت البناء و`.gitignore` يستثنيه).
- الـworkflow `.github/workflows/build-windows.yml`: تشغيل يدوي
  `workflow_dispatch` أو دفع على `main` أو وسم `v*` (انظر قسم
  الرفع تحت)، بناء تصالبي على `ubuntu-latest`
  (مثل Zen الأصلي لكن Zen يستخدم Blacksmith 16 نواة)، مهلة 350
  دقيقة، بلا PGO، ينزّل سورس Firefox (`npm run download`) وسلسلة
  win-cross (Wine + VS2026) أثناء البناء، والناتج artifact باسم
  `phoenix-windows-x64` فيه `Phoenix-Setup.exe` ونسخة محمولة.
  لا أسرار GitHub مطلوبة؛ التوقيع الرقمي غير موجود (SmartScreen).
- إصلاحات قبل الرفع: تفعيل sccache بخطوتيه من upstream (إعادة
  التشغيل بعد فشل/مهلة تستفيد من الكاش)، حذف 18 workflow موروثة
  من Zen (مجدولة وإصدارات Blacksmith لا تعمل على حساب عادي وتستهلك
  دقائق)، تقوية خطوة التغليف للبحث عن المثبّت بأي اسم، و
  `if-no-files-found: error` على رفع الـartifact.
- جُهّز git محلي بكوميت أول، ولم يُرفع لأي مكان.

## التوقع بصراحة
- زمن أول بناء على runner قياسي 4 أنوية/16GB: تقدير 3–5 ساعات،
  قريب من حد 6 ساعات للـjob؛ إن تجاوزه فإعادة التشغيل مع sccache
  أسرع بكثير. لا ضمان نجاح من أول مرة.
- مستودع خاص يكفي: الـrunner Ubuntu فيُحسب 1×، وبناء ~300 دقيقة
  داخل 2000 دقيقة مجانية شهريًا. العام دقائقه غير محدودة لكن
  الكود يصير مكشوفًا (رخصته MPL أصلًا).
- بعد أول نسخة: اختبار بحث/إعدادات/يوتيوب وقياس رام ضد Brave
  على جهاز المستخدم، وكلها لم تتم بعد.

## الرفع إلى GitHub (staging، 2026-12-26)
- أداة الرفع (snapshot) تقبل نص UTF-8 فقط، بحد 2000 ملف و16MiB
  لكل دفعة، وبلا ثنائيات وبلا أذونات تنفيذ. لذلك جُهّزت نسخة
  staging بجانب المشروع (`phoenix-upload/`) من كل الملفات
  المتعقَّبة (`git ls-files`): النصية كما هي، والثنائية (غير
  UTF-8) مشفّرة base64 بأسطر ملفوفة باسم `<path>.b64`، دون حذف
  أي ملف.
- استثناء واحد: `src/zen/welcome/welcome-background.mp4`
  (15.4MB) يصير بعد base64 نحو 20.9MB، فوق حد الدفعة، فقُسّم
  إلى `<path>.b64.part-001` و`.part-002`.
- قُسّمت ملفات staging إلى دفعات manifests (NUL-delimited) في
  `batches/` بجانب المشروع، كل دفعة ≤1900 ملف و≤15MiB، وملف
  `.github/workflows/build-windows.yml` في الدفعة الأخيرة وحدها
  حتى لا يبدأ البناء قبل اكتمال الرفع. ملخص الدفعات في
  `batches/SUMMARY.md`.
- الـworkflow بعد Checkout مباشرة يعيد تجميع أجزاء `.b64.part-*`
  ثم يفك كل `*.b64` إلى اسمه الأصلي ويحذف الـ`.b64`، ويعيد
  `chmod +x` للسكريبتات التنفيذية المعروفة
  (`locales/update-supported-languages.sh` و`scripts/*.sh` و
  `src/browser/themes/shared/zen-icons/update-resources.sh` و
  `src/zen/tests/mochitests/shell/mac_desktop_image.py`) لأن
  snapshot لا يحفظ الأذونات.
- التشغيل: `workflow_dispatch` + دفع على `main` + وسم `v*`.
  أدوات الرفع لا تشغّل `workflow_dispatch`، فالدفعة الأخيرة
  (التي تحوي الـworkflow) بدفعها على `main` تبدأ أول بناء.
- صلاحيات الـworkflow: `contents: write` و`issues: write`.
  أول خطوة تنشئ Issue بدء بناء برقم الـrun ورابطه، وآخر خطوة
  (`if: always()`) تنشئ Issue انتهاء بحالة `job.status` ورابط
  الـrun، عبر `gh` CLI؛ وكلتاهما `continue-on-error` فلا تُفشلان
  البناء.
- عند النجاح، بعد رفع الـartifact، تُنشأ Release بوسم
  `build-<run_number>` وتُرفع إليها `out/Phoenix-Setup.exe` و
  `out/Phoenix-portable-win64.zip` كأصول (`gh release create`،
  وإن وُجدت `gh release upload --clobber`)، أيضًا
  `continue-on-error`.
