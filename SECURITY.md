# Безпека · Security

**Українською**

**Як повідомити про вразливість.** Приватно, через GitHub: вкладка Security → «Report a vulnerability» у цьому репозиторії. Будь ласка, не пишіть про вразливість у звичайних Issues, поки її не виправлено.

**Строки.**
- Підтвердження, що звіт отримано, — протягом 3 днів.
- Критичну вразливість (доступ до чужих даних, обхід захисту, підроблене оновлення) виправляю протягом 7 днів.
- Решту — у найближчому випуску.

**Що підтримується.** Лише остання версія з [Releases](https://github.com/marybezuhla/osnova/releases/latest). Виправлення виходять новою версією; старі не оновлюються.

**Мінімальна версія Android — 8** (API 26), щоб Основу можна було встановити й на старі шкільні планшети та телефони. На старих версіях Android, які вже не отримують оновлень безпеки, слабший захист самого телефона; Основа ж не має доступу до інтернету, а від інших застосунків приймає лише вибраний вами файл голосу, і то тільки точний (за розміром і SHA-256).

**Як перевірити, що APK справжній.** Сертифікат підпису має SHA-256 `6F:49:52:46:34:98:17:B9:60:BF:82:14:AC:4A:B3:83:19:35:CA:BE:6E:C3:81:B7:99:D7:60:D9:40:85:22:4A`. Перевірка: `apksigner verify --print-certs osnova-<версія>.apk` (apksigner є в Android SDK Build Tools).

**Помилка в тексті Конституції** теж повідомляється так: текст має бути слово в слово з офіційним.

---

**In English**

**How to report a vulnerability.** Privately, through GitHub: the Security tab → Report a vulnerability in this repository. Please do not describe it in public Issues until it is fixed.

**Timelines.**
- Receipt is confirmed within 3 days.
- A critical vulnerability (access to someone's data, bypassing protection, a forged update) is fixed within 7 days.
- Others in the next release.

**Supported versions.** Only the latest one in [Releases](https://github.com/marybezuhla/osnova/releases/latest). Fixes come as a new version; older ones are not updated.

**Minimum Android version: 8** (API 26), so that Osnova also installs on old school tablets and phones. On old Android versions that no longer get security updates the phone itself is less protected; Osnova has no internet access, and from other apps it takes only a voice file you pick, and only the exact one (by size and SHA-256).

**How to check that an APK is genuine.** The signing certificate's SHA-256 is `6F:49:52:46:34:98:17:B9:60:BF:82:14:AC:4A:B3:83:19:35:CA:BE:6E:C3:81:B7:99:D7:60:D9:40:85:22:4A`. Check: `apksigner verify --print-certs osnova-<version>.apk` (apksigner comes with the Android SDK Build Tools).

**A mistake in the Constitution's text** can be reported the same way: the text must match the official one word for word.
