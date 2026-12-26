# PS4 Exploit Host (TANIN)

فریمورهای پشتیبانی‌شده: `5.05` `6.72` `7.XX` `8.XX` `9.XX` `10.XX` `11.XX` `12.XX` `13.XX` `14.00` `14.02` `14.04` `14.05`

---

## ۱. استفاده آنلاین (سریع‌ترین روش)

1. در مرورگر PS4 این آدرس را باز کنید: `https://taninbabol1.github.io/`
2. فریمور کنسول خود را انتخاب کنید.
3. پس از پایان نصب آفلاین (`نصب آفلاین با موفقیت انجام شد`)، مرورگر را ببندید و اینترنت را قطع کنید.
4. دوباره مرورگر PS4 را باز کنید و به‌صورت آفلاین استفاده کنید.

---

## ۲. اجرای لوکال با وای‌فای مشترک (بدون نیاز به اینترنت)

> PS4 و دستگاه میزبان (کامپیوتر یا موبایل) باید به **یک وای‌فای یا هات‌اسپات مشترک** وصل باشند. اتصال به سرور لوکال فقط **بار اول** برای نصب کش آفلاین لازم است.

### ویندوز (Windows)
1. پروژه را دانلود/اکسترکت یا `git clone` کنید.
2. روی **`start-windows.bat`** دابل‌کلیک کنید *(هیچ پیش‌نیازی لازم ندارد — اگر Node.js یا Python نصب نباشد، خودکار با PowerShell داخلی ویندوز بدون نیاز به اینترنت و بدون نیاز به Admin اجرا می‌شود)*.
3. بار اول در پنجره **Windows Firewall** گزینه **Allow access (Private networks)** را بزنید.
4. آدرس **`PS4 URL`** نمایش‌داده‌شده در ترمینال (مثلاً `http://192.168.1.10:8080/`) را در مرورگر PS4 وارد کنید.
- **آپدیت:** دستور `git pull` (یا دانلود مجدد ZIP).

### لینوکس (Linux)
1. فایل **`start-linux.sh`** را اجرا کنید (دابل‌کلیک یا `./start-linux.sh`) *(اگر نه Node نصب باشد نه Python 3، خودش پیشنهاد نصب خودکار Python 3 می‌دهد)*.
2. اگر فایروال فعال است، یک‌بار پورت را باز کنید: `sudo ufw allow 8080/tcp`
3. آدرس **`PS4 URL`** چاپ‌شده در ترمینال را در مرورگر PS4 وارد کنید.
- **آپدیت:** دستور `git pull`.

### اندروید (Android — دکمه ۱‌کلیکی + آپدیت خودکار)
1. اپلیکیشن‌های **Termux** و **Termux:Widget** را از **F-Droid** نصب کنید *(نسخه گوگل‌پلی قدیمی است)*.
2. برنامه **Termux** را باز کنید و فقط یک‌بار این دستور را بزنید:
   ```bash
   pkg update -y && pkg install -y curl && curl -fsSL https://raw.githubusercontent.com/taninbabol1/taninbabol1.github.io/main/scripts/setup-termux.sh | bash
   ```
3. ویجت **Termux:Widget** را به صفحه اصلی گوشی اضافه کنید. ۲ دکمه ساخته می‌شود:
   - **`Start-PS4-Host`**: اجرای ۱‌کلیکی سرور و نمایش `PS4 URL`.
   - **`Update-PS4-Host`**: آپدیت ۱‌کلیکی پروژه از گیت‌هاب.
4. **بدون مودم:** می‌توانید **Hotspot گوشی** را (حتی بدون اینترنت سیم‌کارت) روشن کنید، PS4 را وصل کنید و `PS4 URL` چاپ‌شده را در PS4 بزنید.

### آیفون (iPhone — با `a-Shell`)
1. برنامه رایگان **a-Shell** (یا **a-Shell mini**) را از App Store نصب کنید.
2. نصب اولیه (فقط یک‌بار — هر دستور را **جداگانه** بزنید؛ `a-Shell` دستورهای `git`، `unzip` و `&&` را پشتیبانی نمی‌کند):
   ```bash
   curl -L -o p4jb.zip https://github.com/taninbabol1/taninbabol1.github.io/archive/refs/heads/main.zip
   ```
   ```bash
   python3 -m zipfile -e p4jb.zip .
   ```
3. اجرای تک‌دستوری سرور (بدون نیاز به `cd`):
   ```bash
   python3 taninbabol1.github.io-main/server.py
   ```
   *(در طول ۱–۲ دقیقه نصب کش روی PS4 صفحه آیفون روشن و اپ `a-Shell` باز بماند. اگر از هات‌اسپات خود آیفون استفاده می‌کنید، آدرس `http://172.20.10.1:8080/` را در PS4 بزنید.)*
4. **ساخت دکمه ۱‌کلیکی روی صفحه اصلی (Apple Shortcuts):**
   - در برنامه **Shortcuts** روی **`+`** بزنید ← اکشن **`a-Shell: Execute Command`** را اضافه کنید ← گزینه **Open a-Shell** / **Show When Run** را روشن بگذارید ← نام بگذارید و **Add to Home Screen** بزنید:
     - **`PS4 Host`** (اجرا):
       ```text
       python3 taninbabol1.github.io-main/server.py
       ```
     - **`Update PS4 Host`** (آپدیت ۱‌کلیکی):
       ```text
       python3 -c "import urllib.request,zipfile,shutil,os; urllib.request.urlretrieve('https://github.com/taninbabol1/taninbabol1.github.io/archive/refs/heads/main.zip','p4jb.zip'); shutil.rmtree('taninbabol1.github.io-main',ignore_errors=True); zipfile.ZipFile('p4jb.zip').extractall('.'); os.remove('p4jb.zip'); print('Updated OK!')"
       ```

---

## ۳. عیب‌یابی سریع

1. **صفحه روی PS4 باز نمی‌شود:** فایروال ویندوز (`Private networks`) یا لینوکس (`sudo ufw allow 8080/tcp`) را چک کنید و از خاموش بودن VPN روی سیستم مطمئن شوید.
2. **هر دو به وای‌فای وصل‌اند ولی ارتباط قطع است:** گزینه **AP Isolation / Client Isolation** را روی مودم خاموش کنید.
3. **نسخه قدیمی نمایش داده می‌شود:** در مرورگر PS4 گزینه **Delete Cookies** و **Clear Website Data** را بزنید و دوباره آدرس را باز کنید.
