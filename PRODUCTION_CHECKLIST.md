# چک‌لیست فعال‌سازی Production

## قبل از Deploy

- PostgreSQL، Redis و R2/S3 یا Volume ساخته شده‌اند.
- از دیتابیس و فایل‌های نسخه فعلی Backup گرفته شده است.
- `JWT_SECRET` و کلیدهای Integration مستقل و حداقل ۳۲ کاراکترند.
- `ALLOWED_ORIGINS` فقط دامنه‌های HTTPS واقعی را دارد.
- ایمیل و رمز اولیه ادمین قوی است.
- `GEMINI_MODEL=gemini-3.6-flash` و مدل Embedding روی ۷۶۸ تنظیم شده‌اند.
- برای چند Replica حتماً `STORAGE_BACKEND=s3` استفاده می‌شود.
- در محیط عمومی ClamAV یا اسکن معادل فعال است.

## پس از Deploy

- `/healthz` پاسخ ۲۰۰ می‌دهد.
- `/readyz` پاسخ ۲۰۰ و Database/Redis/Storage همگی `true` هستند.
- `/health/deep` پاسخ ۲۰۰ و هر دو مدل Gemini سالم‌اند.
- Migration روی Revision `20260729_0003` است.
- ورود ادمین، آپلود، آماده‌شدن فایل، Preview و Download آزمایش شده‌اند.
- پاسخ دارای منبع و سؤال بدون پاسخ آزمایش شده‌اند.
- ارجاع به پشتیبان در پنل مدیر دیده و وضعیت آن قابل تغییر است.
- کلید هر Integration جداگانه آزمایش شده است.
- حذف یک کلید از Variable واقعاً دسترسی همان کلاینت را قطع می‌کند.
- Backup ساخته شده، Hash آن سالم است و Restore در محیط آزمایشی موفق شده است.

## پایش دوره‌ای

- Ticketهای باز، Dead-letterها و فایل‌های `storage_failed` بررسی شوند.
- مصرف Token، 429ها، Latency و پاسخ‌های بدون منبع پایش شوند.
- Golden Dataset پس از تغییر سند یا مدل دوباره اجرا شود.
- آسیب‌پذیری Image و Dependency Lock در هر Release بررسی شود.
- تاریخ خاموشی مدل‌ها ماهانه از مستندات رسمی Gemini کنترل شود.
