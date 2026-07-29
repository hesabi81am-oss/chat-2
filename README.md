# چت‌بات هوشمند بارسان — نسخه ۵

چت‌بات پشتیبانی فارسی بارسان با پنل کاربر/مدیر/ادمین، RAG مبتنی بر فایل،
Gemini، API سروربه‌سرور و ویجت قابل نصب در سایت است.

## اصلاحات اصلی نسخه ۵

- Migration امن فایل‌های هم‌نام قدیمی به یک خانواده نسخه و فقط یک نسخه فعال
- قید یکتای `(document_key, version)` و قفل تراکنشی آپلود هم‌زمان PostgreSQL
- آپلود و حذف قابل‌بازیابی با وضعیت‌های Storage و Cleanup خودکار
- Worker دارای Lease، Heartbeat، مالک Job، Backoff، سقف تلاش و Dead-letter
- جلوگیری از ترکیب بردارهای ساخته‌شده با مدل‌ها یا ابعاد متفاوت
- مدل پاسخ پیش‌فرض `gemini-3.6-flash` و Embedding پایدار
  `gemini-embedding-001`
- Readiness مستقل از سرویس خارجی و سلامت عمیق Gemini در `/health/deep`
- بودجه روزانه اتمیک Redis برای Generation و Embedding
- Circuit Breaker مشترک میان Replicaها
- سؤال ادامه‌دار، تنوع منبع و اعتبارسنجی شماره ارجاع‌ها
- بازیابی تاریخچه مهمان پس از Refresh و صفحه‌بندی پیام‌ها
- ارجاع سؤال بدون پاسخ به پشتیبان انسانی و صف پیگیری مدیر
- کلید API مستقل و قابل لغو برای هر سایت
- جلوگیری از بازخورد تکراری هم‌زمان در سطح دیتابیس
- Streaming واقعی CSV بدون نگه‌داشتن ۱۰هزار ردیف در حافظه
- سیاست حذف دوره‌ای مکالمات، گزارش‌ها و Audit Log
- حذف خودکار کلید، Token، Password و Private Key پیش از Embedding
- پشتیبانی اختیاری از اسکن ClamAV
- Backup/Restore، قفل سراسری Migration و Dependency Lock دارای Hash
- Quality Gate داخل Docker، CI، SBOM و اسکن آسیب‌پذیری Image

## نقش‌ها

- `user`: چت، تاریخچه، بازخورد و منابع عمومی/کاربری
- `manager`: گزارش‌ها، مکالمات، صف پشتیبانی انسانی و منابع داخلی
- `admin`: همه دسترسی‌های مدیر + فایل‌ها، نسخه‌ها، کاربران و Audit Log

## نصب روی Railway

1. همه فایل‌های پروژه را در ریشه Repository قرار دهید.
2. PostgreSQL و Redis به پروژه Railway اضافه کنید.
3. برای یک Replica، Volume را روی `/data` متصل کنید. برای چند Replica از
   R2/S3 استفاده کنید.
4. Variables فایل `.env.example` را کامل کنید.
5. Deploy کنید. EntryPoint با قفل سراسری Migration را اجرا می‌کند و سپس حساب
   ادمین اولیه را در صورت نبودن می‌سازد.
6. دامنه عمومی بسازید. `/readyz` باید ۲۰۰ باشد.
7. `/health/deep` را برای صحت کلید و هر دو مدل Gemini بررسی کنید.
8. وارد پنل ادمین شوید، یک فایل آزمایشی آپلود کنید و تا وضعیت «آماده» صبر کنید.
9. یک سؤال دارای پاسخ و یک سؤال بدون پاسخ آزمایش کنید؛ دومی باید دکمه ارجاع به
   پشتیبان داشته باشد.

Variables ضروری Production:

```env
ENVIRONMENT=production
DATABASE_URL=${{Postgres.DATABASE_URL}}
REDIS_URL=${{Redis.REDIS_URL}}
GEMINI_API_KEY=...
GEMINI_MODEL=gemini-3.6-flash
GEMINI_EMBEDDING_MODEL=gemini-embedding-001
GEMINI_EMBEDDING_DIMENSION=768
JWT_SECRET=...
INITIAL_ADMIN_EMAIL=...
INITIAL_ADMIN_PASSWORD=...
INTEGRATION_API_KEYS={"barsan-main":"کلید-تصادفی-حداقل-۳۲-کاراکتر"}
ALLOWED_ORIGINS=https://domain.example,https://service.up.railway.app
```

`JWT_SECRET` و هر کلید Integration باید مستقل و حداقل ۳۲ کاراکتر باشند.
کلید واقعی را داخل GitHub یا ZIP نگذارید.

## فایل و مقیاس

فرمت‌ها: PDF، DOCX، XLSX، CSV، TXT، Markdown، JSON و HTML.

Storage محلی:

```env
STORAGE_BACKEND=local
UPLOAD_DIR=/data/uploads
```

R2/S3 برای چند Replica:

```env
STORAGE_BACKEND=s3
S3_BUCKET=...
S3_ENDPOINT_URL=...
S3_REGION=auto
S3_ACCESS_KEY_ID=...
S3_SECRET_ACCESS_KEY=...
```

PDF اسکن‌شده باید قبل از آپلود OCR شود. برای اسکن بدافزار اجباری:

```env
CLAMAV_HOST=clamav.internal
CLAMAV_PORT=3310
MALWARE_SCAN_REQUIRED=true
```

## Backup و Restore

یک Railway Cron Service از همین Repository بسازید و دستور زیر را روزانه اجرا
کنید:

```bash
scripts/backup.sh
```

Volume پشتیبان باید روی `/data/backups` متصل باشد یا خروجی به فضای جداگانه منتقل
شود. بازیابی فقط با تأیید صریح انجام می‌شود:

```bash
RESTORE_FILE=/data/backups/barsan-TIMESTAMP.dump \
CONFIRM_RESTORE=YES scripts/restore.sh
```

بازیابی را ابتدا روی دیتابیس آزمایشی اجرا کنید.

## اجرای محلی

```bash
python -m venv .venv
source .venv/bin/activate
pip install --require-hashes -r requirements-dev.lock.txt
cp .env.example .env
python -m scripts.migrate
python -m app.bootstrap
uvicorn app.main:app --reload --port 8000
```

SQLite و Rate Limit حافظه‌ای فقط برای توسعه هستند؛ Production به PostgreSQL و
Redis نیاز دارد.

## ارزیابی کیفیت RAG

فایل نمونه `evaluation/golden_questions.example.jsonl` را با سؤال‌های واقعی و
پاسخ‌های مورد انتظار تکمیل کنید:

```bash
python -m scripts.evaluate_rag evaluation/golden_questions.jsonl --minimum-recall 0.8
```

بعد از تغییر مدل Embedding، همه فایل‌ها باید دوباره ایندکس شوند؛ تا قبل از آن
بردارهای ناسازگار عمداً وارد نتیجه نمی‌شوند.

## کنترل کیفیت

```bash
pytest
ruff check app tests migrations scripts
ruff format --check app tests migrations scripts
node --check app/static/app.js
node --check app/static/widget.js
docker build --no-cache -t barsan-chatbot .
```

Docker Build خودش همین تست‌ها را در Stage کیفیت اجرا می‌کند. Workflow گیت‌هاب
علاوه بر Build، SBOM می‌سازد و Image را برای آسیب‌پذیری‌های High/Critical اسکن
می‌کند.

راهنمای اتصال سایت در `API_INTEGRATION.md` و چک‌لیست انتشار در
`PRODUCTION_CHECKLIST.md` است.
