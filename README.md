# OpenCode V2 Manager

پنل خط فرمان برای نصب و مدیریت **OpenCode V2 Server** روی سرورهای Ubuntu و Debian. این پروژه نصب OpenCode، ساخت سرویس دائمی systemd و مدیریت API Providerها را ساده می‌کند.

## امکانات

- نصب خودکار OpenCode V2 در صورت نصب نبودن آن
- ساخت و فعال‌سازی سرویس systemd با اجرای خودکار پس از راه‌اندازی سرور
- نصب دستور مدیریتی `Panel`
- افزودن API سازگار با OpenAI
- دریافت خودکار فهرست مدل‌ها از endpoint استاندارد `/v1/models` یا `/models`
- انتخاب چند مدل یا تمام مدل‌های کشف‌شده
- نمایش Providerها و شناسه مدل‌ها
- حذف Provider و کلید API ذخیره‌شده آن
- تغییر کلید API
- تعیین و تغییر رمز ورود وب
- مشاهده وضعیت و راه‌اندازی مجدد سرویس
- نگهداری نسخه پشتیبان از تنظیمات قبلی

## ساختار مخزن

فایل‌ها باید مستقیماً در ریشه شاخه `main` باشند:

```text
opencode/
├── setup.sh
├── Panel
└── README.md
```

## پیش‌نیازها

- Ubuntu یا Debian (نسخه‌های جدید توصیه می‌شوند)
- دسترسی SSH و کاربر `root` یا `sudo`
- اتصال اینترنت خروجی
- پورت انتخابی (پیش‌فرض `4096`) در Firewall و Security Group باز باشد

## نصب سریع از GitHub

پس از قرار دادن هر سه فایل در ریشه شاخه `main`، روی سرور اجرا کنید:

```bash
curl -fsSL https://raw.githubusercontent.com/IrananCODERS/opencode/main/setup.sh -o /tmp/setup.sh && bash /tmp/setup.sh
```

اجرای نصب با پورت دلخواه:

```bash
OPENCODE_PORT=5000 bash /tmp/setup.sh
```

یا:

```bash
bash /tmp/setup.sh 5000
```

پس از نصب، پنل را اجرا کنید:

```bash
Panel
```

## نصب دستی از فایل‌های مخزن

```bash
git clone https://github.com/IrananCODERS/opencode.git
cd opencode
chmod +x setup.sh
bash setup.sh
```

## راه‌اندازی اولیه

1. دستور `Panel` را اجرا کنید.
2. گزینه `5` را انتخاب و رمز وب را تنظیم کنید.
3. گزینه `1` را برای افزودن API انتخاب کنید.
4. نام نمایشی، شناسه انگلیسی، Base URL و API Key را وارد کنید.
5. پنل تلاش می‌کند مدل‌ها را خودکار دریافت کند.
6. شماره مدل‌های موردنیاز را با کاما وارد کنید یا `all` را برای انتخاب همه بنویسید.
7. پس از ذخیره، از منوی پنل گزینه `7` را برای راه‌اندازی مجدد سرویس انتخاب کنید.

شناسه استفاده از مدل به این شکل است:

```text
provider-id/model-id
```

## منوی Panel

| گزینه | عملکرد |
|---|---|
| 1 | افزودن API و کشف خودکار مدل‌ها |
| 2 | نمایش Providerها و مدل‌ها |
| 3 | حذف Provider و کلید API |
| 4 | تغییر کلید API |
| 5 | تعیین یا تغییر رمز ورود وب |
| 6 | مشاهده وضعیت سرویس |
| 7 | راه‌اندازی مجدد سرویس |
| 0 | خروج |

## آدرس وب و احراز هویت

پس از نصب، آدرس به شکل زیر است:

```text
http://SERVER-IP:4096
```

نام کاربری داخلی Basic Auth در OpenCode ثابت است:

```text
opencode
```

رمز عبور را از گزینه `5` در پنل تنظیم کنید. نام کاربری داخلی OpenCode از طریق این پروژه قابل تغییر نیست. برای نام کاربری دلخواه باید یک لایه احراز هویت جداگانه مانند Nginx در Reverse Proxy تنظیم شود.

## مسیر فایل‌ها

| مورد | مسیر |
|---|---|
| تنظیمات OpenCode | `/root/.config/opencode/opencode.json` |
| متغیرهای محیطی و کلیدها | `/etc/opencode-server.env` |
| دستور پنل | `/usr/local/bin/Panel` |
| سرویس systemd | `/etc/systemd/system/opencode-server.service` |

فایل محیطی حاوی کلیدها با مجوز دسترسی محدود `600` ذخیره می‌شود. پیش از تغییر تنظیمات JSON، نسخه پشتیبان با نام `opencode.json.backup` ساخته می‌شود.

## دستورات مدیریت سرویس

```bash
systemctl status opencode-server
systemctl restart opencode-server
systemctl stop opencode-server
systemctl start opencode-server
journalctl -u opencode-server -n 100 --no-pager
```

## نکات مهم درباره کشف مدل‌ها

کشف خودکار مدل فقط زمانی کار می‌کند که سرویس‌دهنده endpoint سازگار با OpenAI برای فهرست مدل‌ها ارائه کند و پاسخ آن شامل شناسه مدل‌ها (معمولاً `data: [{ "id": "..." }]`) باشد. بعضی ارائه‌دهندگان این endpoint را ندارند، احراز هویت متفاوتی می‌خواهند یا فهرست مدل را پنهان می‌کنند؛ در این حالت افزودن خودکار مدل ممکن نیست و باید از API سازگار دیگری استفاده کنید.

## امنیت

- پورت OpenCode را بدون نیاز عمومی در اینترنت باز نگذارید.
- Basic Auth روی HTTP ساده، رمزنگاری انتقال ایجاد نمی‌کند. برای استفاده عمومی حتماً HTTPS را با Reverse Proxy مانند Nginx فعال کنید.
- دسترسی SSH و حساب root را ایمن نگه دارید.
- کلیدهای API را در مخزن GitHub یا README قرار ندهید.
- در صورت امکان دسترسی پورت را به IPهای مورداعتماد محدود کنید.

## عیب‌یابی

**خطای 404 هنگام دانلود Panel**

بررسی کنید فایل `Panel` دقیقاً با همین حروف و مستقیماً در ریشه شاخه `main` قرار گرفته و Commit شده باشد. سپس این URL را باز کنید:

```text
https://raw.githubusercontent.com/IrananCODERS/opencode/main/Panel
```

**پنل پیدا نمی‌شود**

```bash
ls -l /usr/local/bin/Panel
chmod 700 /usr/local/bin/Panel
Panel
```

**سرویس اجرا نمی‌شود**

```bash
systemctl status opencode-server --no-pager
journalctl -u opencode-server -n 100 --no-pager
```

**مدل‌ها دریافت نمی‌شوند**

Base URL و API Key را بررسی کنید. مطمئن شوید ارائه‌دهنده endpoint `/v1/models` یا `/models` را پشتیبانی می‌کند.

## مجوز

در صورت انتشار عمومی، مجوز پروژه را مطابق سیاست خودتان اضافه کنید.
