# اتصال چت‌بات بارسان به سایت اصلی

دو روش اتصال وجود دارد.

## روش ۱: ویجت آماده گوشه سایت

دامنه سایت اصلی را در `ALLOWED_ORIGINS` قرار دهید و این کد را پیش از `</body>`
سایت اضافه کنید:

```html
<script
  src="https://YOUR-RAILWAY-DOMAIN/widget.js"
  data-title="پشتیبانی هوشمند بارسان"
  data-color="#a78335"
  data-position="left"
  defer>
</script>
```

ویجت از چت مهمان استفاده می‌کند، برای هر مرورگر شناسه نشست جدا می‌سازد و همه
سؤال‌وجواب‌ها در پنل مدیر ثبت می‌شوند.

برای نمایش ویجت در سمت راست، `data-position="right"` بگذارید.

## روش ۲: اتصال سرور به سرور

این روش برای زمانی است که ظاهر چت را خود سایت اصلی می‌سازد. برای هر سایت یک
کلید مستقل در `INTEGRATION_API_KEYS` بسازید. کلید فقط باید روی سرور همان سایت
نگهداری شود و هرگز داخل JavaScript مرورگر قرار نگیرد. حذف نام کلاینت از
Variable، کلید آن را لغو می‌کند. برای انقضای خودکار، تاریخ همان نام را در
`INTEGRATION_API_KEY_EXPIRATIONS` با فرمت ISO-8601 قرار دهید.

```http
POST /api/v1/integration/chat
X-API-Key: YOUR_INTEGRATION_API_KEY
Content-Type: application/json

{
  "external_user_id": "site-user-123",
  "conversation_id": null,
  "message": "شرایط استفاده از خدمات چیست؟"
}
```

نمونه پاسخ:

```json
{
  "conversation_id": "uuid",
  "assistant_message_id": "uuid",
  "answer": "پاسخ مستند...",
  "sources": [
    {
      "document_id": "uuid",
      "file_name": "rules.pdf",
      "chunk_index": 2,
      "page_number": 4,
      "score": 0.82,
      "excerpt": "..."
    }
  ],
  "model": "gemini-3.6-flash",
  "latency_ms": 1240,
  "status": "success"
}
```

در پیام بعدی، همان `conversation_id` را بفرستید تا تاریخچه گفت‌وگو حفظ شود.
این API روی Redis برای هر `external_user_id` به‌صورت دقیقه‌ای و روزانه مستقل
محدود می‌شود. مقادیر پیش‌فرض با `INTEGRATION_REQUESTS_PER_MINUTE` و
`INTEGRATION_REQUESTS_PER_DAY` قابل تغییرند. شناسه خارجی باید پایدار و غیرقابل
حدس باشد و اطلاعات شخصی مستقیم مانند شماره تلفن داخل آن قرار نگیرد.

علاوه بر سهمیه هر کاربر، `INTEGRATION_TOTAL_REQUESTS_PER_MINUTE` و
`INTEGRATION_TOTAL_REQUESTS_PER_DAY` سقف کلی هر کلید اتصال را تعیین می‌کنند.

API اتصال فقط از منابع با سطح «عمومی» پاسخ می‌دهد. فایل‌های «کاربران واردشده»
و «داخلی» از این مسیر قابل بازیابی نیستند.

## احراز هویت پنل

- `POST /api/v1/auth/register`
- `POST /api/v1/auth/login`
- `GET /api/v1/auth/me`
- `POST /api/v1/auth/logout`

ورود هم Cookie امن می‌سازد و هم توکن Bearer برمی‌گرداند. برای کلاینت‌های API:

```http
Authorization: Bearer ACCESS_TOKEN
```

مستندات تعاملی همه مسیرها پس از اجرا در `/docs` قابل مشاهده است.
