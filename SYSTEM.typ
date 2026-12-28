#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
#set document(title: "מערכת ה־Arch שלי", author: "Nadav Hanan")
#set page(paper: "a4", margin: (x: 19mm, y: 18mm), numbering: "1")
#set text(lang: "he", dir: rtl, font: ("Noto Sans Hebrew", "Liberation Sans"), size: 11pt)
#set par(leading: 0.72em)
#show raw: set text(font: "Liberation Mono", size: 10pt, dir: ltr)
#show raw.where(block: false): it => [#sym.lrm#it#sym.lrm]
#show raw.where(block: true): it => align(left, block(width: 100%, inset: 6pt, fill: luma(246), text(dir: ltr, it)))
#let row(a,b) = (text(dir: ltr, raw(a)), b)
#let pairs(..lines) = table(columns: (36%, 64%), inset: 4pt, stroke: 0.35pt + luma(195),
  align: (left, right), ..lines.pos().flatten())
#let chapter(name) = { pagebreak(); heading(name) }

#let flow(..args) = align(center, block(breakable: false, {
  set text(size: 9pt, dir: ltr)
  diagram(node-stroke: 0.6pt, node-inset: 6pt, spacing: (9mm, 7mm), ..args)
}))

= מערכת ה־Arch שלי
המערכת נבנית מפרופיל מינימלי של Arch. את סביבת העבודה מרכיבים הקבצים שבפרויקט. אם קיצור מקשים מפסיק לעבוד, אפשר לעקוב אחריו מהגדרת המקש, דרך הסקריפט שהוא מפעיל ועד לחבילה שמספקת את הפקודה.

*מה המסמך מתאר?* את הפרויקט במצבו ב־24 בדצמבר 2026. זו תכנית ההתקנה לפי הקוד. את המצב בפועל אפשר לבדוק בעזרת הפקודות בפרק האחרון.

== מתי כל חלק נכנס למערכת?
#pairs(
  row("archinstall/config.json", [הדיסק, האתחול, ליבת לינוקס, שירותי הבסיס ומסך הכניסה. המשתמש והסיסמה מגיעים מ־`install.sh`.]),
  row("install/chroot.sh", [עוד לפני האתחול הראשון מותקנות חבילות מ־`install/packages.sh`, נכתבות הגדרות מערכת ומועתקים קובצי המשתמש.]),
  row("dotfiles/uwsm/env", [בכניסה הגרפית נקבעים נתיבי החיפוש. Hyprland טוען את קובצי Lua ומפעיל את תוכנות הרקע.]),
  row("bin/setup", [אחרי הכניסה מפעילים ידנית שלושה שלבים להוספת תוכנות, חיבור חשבונות והגדרת גיבויים.]),
)
#flow(
  node((0,0), [`install.sh`]), edge("->"),
  node((1,0), [`archinstall`]), edge("->"),
  node((2,0), [`chroot.sh`]), edge("->", [reboot]),
  node((3,0), [Ly → Hyprland]), edge("->"),
  node((4,0), [`setup`]),
  node((2,1), [`packages.sh`\ `dotfiles/`, `bin/`]), edge((2,1), (2,0), "->"),
  node((4,1), [`aur`, `personal`,\ `backup`]), edge((4,0), (4,1), "->"),
)
*הקשר לדוטפיילס שלי.* המתקין מעתיק את `dotfiles/` מתוך עותק הפרויקט שממנו הופעל. הוא לא מושך את מאגר הדוטפיילס הנפרד ולא יוצר קישורים אליו. עריכה במאגר אחרי ההתקנה לא משנה את המערכת הפעילה. גם בכיוון ההפוך צריך להחזיר שינויים למאגר במפורש.

#outline(title: [מפת קריאה], depth: 1, indent: 0pt)

#chapter[הדיסק ותהליך האתחול]
== מה נמצא על הדיסק?
המתקין מיועד לדיסק פנימי שלם. הוא מוחק את טבלת המחיצות הקודמת. השם `/dev/vda` בקובץ התבנית מוחלף בדיסק שנבחר. המחיצה הראשונה מתחילה אחרי 1 MiB. השנייה מתחילה ב־1025 MiB וגודלה הוא גודל הדיסק ב־MiB שלמים פחות 1026.

#pairs(
  row("EFI  /boot", [מחיצת FAT32 בגודל 1 GiB עם דגלי אתחול ו־ESP. מחוץ להצפנת LUKS. מכילה את קובצי האתחול.]),
  row("LUKS → Btrfs", [שאר המקום כמעט כולו. בתוך ההצפנה יש מערכת קבצים אחת עם דחיסת `zstd`. ארבעת תתי־הכרכים חולקים מקום פנוי.]),
  row("@  →  /", [השורש, ובו בין היתר תוכנות, ספריות מערכת והגדרות תחת `/etc`.]),
  row("@home  →  /home", [תיקיות המשתמשים, הדוטפיילס והמסמכים. אפשר לצלם את מצבם בנפרד ממערכת ההפעלה.]),
  row("@log  →  /var/log", [יומני מערכת. שחזור תת־הכרך של השורש לבדו משאיר אותם בנפרד.]),
  row("@pkg", [מטמון החבילות ב־`/var/cache/pacman/pkg`. גם הוא מחוץ לצילום השורש.]),
)
#flow(
  node((1.5,0), [Disk (GPT)]),
  node((0,1), [EFI, 1 GiB\ `/boot`]), node((2,1), [LUKS]), node((2,2), [Btrfs]),
  edge((1.5,0), (0,1), "->"), edge((1.5,0), (2,1), "->"), edge((2,1), (2,2), "->"),
  node((0.5,3), [`@`\ `/`]), node((1.5,3), [`@home`\ `/home`]),
  node((2.5,3), [`@log`\ `/var/log`]), node((3.5,3), [`@pkg`\ pacman cache]),
  ..(0.5, 1.5, 2.5, 3.5).map(x => edge((2,2), (x,3), "->")),
)
הגדרת ה־swap פעילה עם `zstd`. אין מחיצת swap בפריסה. אין הגדרת צילומים אוטומטיים בשלב הזה. את הצילומים מוסיף שלב הגיבוי.

== מה קורה בלחיצה על כפתור ההפעלה?
+ הקושחה במצב UEFI מפעילה את systemd-boot ממחיצת האתחול.
+ נבחרה ליבת `linux` עם `uki: true`. תמונת האתחול המאוחדת כוללת את הליבה ואת סביבת האתחול הראשונית. בשלב המוקדם נפתחת הצפנת הדיסק כדי לגשת לשורש.
+ המערכת עולה מהשורש ומחברת את יתר נקודות העיגון. מנהל השירותים systemd מעלה את שירותי המערכת ואת מסך הכניסה Ly.
+ Ly מכניס את המשתמש לבד, בלי סיסמה נוספת, לסשן `Hyprland (uwsm-managed)`. רק אחרי יציאה מהסשן הוא מבקש סיסמה. UWSM מכין את סביבת המשתמש ו־Hyprland מנהל את החלונות.

*שלוש מטרות לסיסמה אחת.* הסקריפט מציב את אותו ערך עבור LUKS, המשתמש בעל הרשאת sudo ו־root. אחרי ההתקנה אלה שלושה מנגנונים נפרדים. שינוי סיסמת המשתמש לבדו לא יעדכן את השניים האחרים.

#chapter[שירותים, הרשאות וקובצי מערכת]
== מה מבקש פרופיל הבסיס?
שם המחשב `arch`, אזור הזמן `Israel`, סנכרון זמן ברשת, שפת מערכת `en_US.UTF-8` ומקלדת קונסולה אמריקאית. עברית מתווספת בתוך Hyprland. מקורות החבילות הם מראות בישראל ובעולם, עם צבע בפלט וחמש הורדות מקבילות. הפרופיל הוא `Minimal`, ללא בחירה של מנהל התקן גרפי בפרופיל.

#pairs(
  row("iwd / iwctl / impala", [ניהול רשת אלחוטית. הכלי הראשון הוא השירות, השני ממשק פקודות והשלישי ממשק אינטראקטיבי שנפתח גם מהסרגל.]),
  row("PipeWire / wiremix", [מערכת השמע וממשק השליטה בה. מקשי השמע מפעילים את `wpctl` באמצעות הסקריפט `volume`.]),
  row("Bluetooth / CUPS", [תמיכה בבלוטות׳ ובהדפסה. בחירת התקן דרך `bluetui`. מדפסת ספציפית אינה מוגדרת בפרויקט.]),
  row("power-profiles-daemon", [בחירת פרופיל ביצועים דרך `powerprofilesctl`. התפריט מציע ביצועים, מצב מאוזן וחיסכון. הזמינות תלויה בחומרה.]),
  row("ufw / openssh", [נבחרה חומת אש. מותקנים כלי SSH. אין ב־`chroot.sh` הפעלה של `sshd` או פתיחת פורט. כדאי לבדוק את הכללים בפועל.]),
)
== מה מוסיף הסקריפט בתוך המערכת החדשה?
- `fstrim.timer` מתזמן שחרור בלוקים באחסון תומך. `plocate-updatedb.timer` מרענן את אינדקס שמות הקבצים.
- `docker.socket` מאפשר הפעלת Docker לפי דרישה. המשתמש מצורף לקבוצת `docker`, שמעניקה בפועל שליטה רחבה במערכת דרך השירות.
- `wob.socket` מופעל כברירת מחדל למשתמשים. מד הבהירות ועוצמת השמע מקבל אחוזים דרך `wob.sock` בסביבת זמן הריצה.
- ב־`/etc/zsh/zshenv` נכתב `ZDOTDIR=$HOME/.config/zsh`. מעטפת המשתמש מוחלפת ב־Zsh וקובצי השלד ששמם מתחיל ב־`.bash` נמחקים מתיקיית הבית החדשה.
- הסקריפט מזהה את מחיצת LUKS ומגדיר `rd.luks.name` עם המזהה שלה. `systemd` ו־`sd-encrypt` מאפשרים אתחול מוקדם של מדידות ה־TPM. לפרמטרים של הליבה ב־`/etc/kernel/cmdline` מתווסף `quiet`, ותמונת האתחול נבנית מחדש. ב־`/etc/ly/config.ini` מוגדרת כניסה אוטומטית. לכן הקירינג לא נפתח לבד: כשמתבקשים ליצור אותו משאירים סיסמה ריקה, והצפנת הדיסק מגינה עליו.
- אם שם מוצר USB מכיל `finger`, `goodix` או `validity`, מתווסף לראש `/etc/pam.d/sudo` הכלל `auth sufficient pam_fprintd.so`. הזיהוי לפי שם אינו בדיקת תאימות. רישום האצבע נעשה ידנית עם `fprintd-enroll`. Hyprlock מבקש תמיכה בטביעה בהגדרה משלו.

#chapter[מלאי החבילות — תשתית ושולחן העבודה]
רשימת `PKGS` ב־`install/packages.sh` מכילה 90 שמות מפורשים. שני פרקי המלאי מכסים את כולם. חלק מהשמות מייצגים קבוצות, ו־pacman פותר גם תלויות. לכן מספר החבילות במחשב יהיה שונה. ההתקנה נעשית בפקודה אחת.

```
pacman -Syu --needed --noconfirm "${PKGS[@]}"
```

== בסיס, חומרה ותקשורת
- `base-devel` מספק כלי בנייה לחבילות מקומיות ול־AUR. ‏`git` מנהל מאגרי קוד ו־`openssh` מספק חיבור מרחוק והעברת נתונים.
- `man-db` מאפשר לחפש ולהציג דפי עזרה. `man-pages` מספק תיעוד לממשקי לינוקס. `less` מדפדף בפלט ארוך, למשל ביומני התקנה.
- `unzip` מחלץ ארכיוני ZIP, ‏`wget` מוריד קבצים ו־`plocate` מחפש שמות קבצים באינדקס.
- `fwupd` משמש לעדכון קושחה, `usbutils` לזיהוי התקני USB ו־`wireless-regdb` מספק את נתוני מגבלות התדרים לרשת אלחוטית.
- `mesa` מספקת את תשתית הגרפיקה. `vulkan-intel` מוסיף Vulkan לכרטיסי Intel ו־`intel-media-driver` מאפשר האצת וידאו בחומרה. הבחירה ב־Intel קבועה ברשימה.

== הסביבה הגרפית
- `uwsm` מנהל את הפעלת סביבת Wayland עם systemd. ‏`hyprland` מנהל תצוגה וחלונות, `hypridle` עוקב אחרי חוסר פעילות ו־`hyprlock` מציג את מסך הנעילה.
- `xdg-desktop-portal-hyprland` מתווך פעולות כמו שיתוף מסך. `xdg-desktop-portal-gtk` משלים ממשקים כמו בורר קבצים. `qt5-wayland` ו־`qt6-wayland` מאפשרים ליישומי Qt לעבוד ישירות מול Wayland.
- `polkit-gnome` מספק חלון לאישור פעולות מיוחסות. `udiskie` מחבר התקני אחסון נשלפים. `swaybg` מציג את הרקע ו־`waybar` את הסרגל.
- `mako` מציג התראות שיישומים שולחים, בין היתר דרך `notify-send` של `libnotify`. ‏`wob` מציג מד זמני ו־`brightnessctl` משנה בהירות.
- `grim` מצלם, `slurp` בוחר אזור ו־`hyprpicker` דוגם צבע. `wl-clipboard` מספק העתקה והדבקה ו־`cliphist` שומר היסטוריה.
- `tesseract` מזהה טקסט מתמונה בעזרת `tesseract-data-eng` ו־`tesseract-data-heb`. ‏`impala`, ‏`bluetui` ו־`wiremix` הם ממשקי המסוף לרשת, לבלוטות׳ ולשמע בהתאמה.
- `quickshell` מציג את חלון המשימות `todo`.

#chapter[מלאי החבילות — יישומים וכלי עבודה]
== יישומים, מסמכים ומראה
- `foot` הוא המסוף. `nautilus` הוא מנהל הקבצים הגרפי, `gvfs` מוסיף גישה למשאבים דרך מערכת הקבצים של GNOME ו־`file-roller` מטפל בארכיונים. `yazi` הוא מנהל קבצים למסוף.
- `zathura` מציגה מסמכים בעזרת מנוע PDF של `zathura-pdf-mupdf`. ‏`imv` מציג תמונות ו־`imagemagick` מספק בין השאר את `mogrify` לסיבוב תמונה בקובץ עצמו.
- `mpv` מנגן מדיה, `yt-dlp` מוריד אותה ו־`chromium` משמש לגלישה ולתצוגה מקדימה של Typst. ‏`libreoffice-fresh` היא חבילת המשרד ו־`anki` מיועדת לכרטיסיות לימוד.
- `rclone` מחבר אחסון ענן. `xdg-utils` מספק כלים כמו `xdg-open`. ‏`xdg-user-dirs` יוצר תיקיות משתמש תקניות כגון תמונות ומסמכים.
- `adwaita-cursors` ו־`adwaita-icon-theme` מספקים סמנים וסמלים. `ttf-cascadia-code` מספק גופן לקוד ו־`otf-font-awesome` גופן סמלים.

== סביבת הפיתוח והמסוף
- `zsh` היא המעטפת, `zsh-syntax-highlighting` צובע פקודות ו־`zsh-completions` מוסיף השלמות. `fzf` מסנן רשימות באופן אינטראקטיבי.
- `neovim` הוא העורך ו־`tmux` מנהל חלונות והפעלות מסוף מתמשכות.
- `eza` מציג תיקיות, `ripgrep` מחפש תוכן, `fd` מאתר קבצים, `bat` מציג אותם בצבע ו־`jq` מעבד JSON, למשל את רשימת החלונות בצילום מסך.
- `btop` מנטר משאבים, `fastfetch` מסכם את פרטי המחשב, `tealdeer` מספק דוגמאות דרך `tldr` ו־`libqalculate` מספק את המחשבון `qalc`.
- `github-cli` מספק את `gh` להזדהות ולעבודה עם GitHub. ‏`typst` מהדר מסמכים, `uv` מנהל סביבות Python ו־`clang` מהדר קוד ממשפחת C.
- `docker` מריץ קונטיינרים ו־`docker-compose` מנהל יישומים מרובי שירותים. `r` משמש לסטטיסטיקה ו־`octave` לחישוב נומרי.
- `pass` מנהל רשומות מוצפנות ב־GPG, ‏`pass-otp` מפיק קודים חד־פעמיים, `gnome-keyring` שומר סודות ליישומים ו־`fprintd` מטפל בטביעות אצבע.

#chapter[מה עולה בכניסה לשולחן העבודה]
== איפה ההגדרות חיות?
המתקין מעתיק את תוכן `dotfiles/` אל `~/.config` ואת כל קובצי `bin/` אל `~/.local/bin` בהרשאות הרצה 755. הוא מוסיף שם ודוא״ל ל־`~/.config/git/config`, מעביר את הבעלות על הבית למשתמש, מריץ `xdg-user-dirs-update` ומשאיר בבית את `POST_INSTALL.md`.

בקובץ `uwsm/env` מתווסף `~/.local/bin` לתחילת `PATH` ונקבע `QT_STYLE_OVERRIDE=Fusion`. זו הסיבה שקיצורים יכולים לקרוא לסקריפטים בשמם. אם פקודה עובדת במסוף אך נכשלת בקיצור, כדאי לבדוק קודם שהכניסה נעשתה דרך UWSM. למסוף יש גם הגדרת נתיב משלו.

== ארבעת הקבצים ש־Hyprland טוען
`hypr/hyprland.lua` בוחר את `foot`, ‏`nautilus`, ‏`app-launcher` ו־`open-browser`, ואז טוען לפי הסדר את `bindings.lua`, ‏`input.lua`, ‏`looknfeel.lua` ו־`autostart.lua`. האחרון רושם פעולות לאירוע תחילת ההפעלה.

#pairs(
  row("hypridle", [מאזין לחוסר פעילות ולאירועי שינה ונעילה. זמני ההמתנה נמצאים ב־`hypr/hypridle.conf`.]),
  row("swaybg", [ממלא את המסך בתמונה `~/.config/hypr/wallpaper.png`. המתקין מנסה להוריד אותה בנפרד. כישלון ההורדה משאיר אזהרה.]),
  row("mako / udiskie", [התראות וחיבור אוטומטי של התקנים נשלפים. Mako מקבץ התראות דומות, מסתיר רגילות אחרי חמש שניות ומשאיר קריטיות מוצגות.]),
  row("wl-paste", [מאזין להעתקות ומפעיל `cliphist store`. בחירת פריט היסטורי נעשית דרך `clipmenu-tofi`.]),
  row("polkit-gnome", [סוכן האימות הגרפי מופעל ישירות מתוך `/usr/lib/polkit-gnome/`.]),
  row("waybar", [מופעים קודמים נסגרים והסרגל מופעל מחדש. הגדרות התוכן ב־`waybar/config.jsonc` והעיצוב ב־`waybar/style.css`.]),
  row("gsettings / Browser", [נבחר מצב כהה ליישומי GTK והדפדפן נפתח אוטומטית. גם `gtk-3.0/settings.ini` מבקש מצב כהה.]),
)
== נעילה ושינה
אחרי 5 דקות נשלחת בקשת נעילה דרך `loginctl`, אחרי 10 דקות המסך נכבה ואחרי 30 דקות מופעלת `systemctl sleep`. לפני שינה נשלחת בקשת נעילה ובחזרה נדלק המסך. פקודת הנעילה מונעת פתיחה כפולה של Hyprlock ומחזירה את המקלדת לפריסה הראשונה אחרי סיום הפקודה. הנעילה מהתפריט מפעילה את Hyprlock ישירות.

#chapter[מקלדת, חלונות ותפריטים]
ב־`hypr/input.lua` מוגדרות הפריסות `us,il`. ‏`Alt+Shift` מחליף שפה ו־Caps Lock ו־Escape מחליפים תפקידים. למשטח המגע יש גלילה טבעית במקדם 1.4. בטבלה S הגדול בעמודת המקשים מציין את מקש Super כאשר הוא מופיע כתחילית.

#pairs(
  row("S+Return / S+X", [פתיחת Foot וסגירת החלון הפעיל בהתאמה.]),
  row("S+B / S+F", [דפדפן ומנהל קבצים. `open-browser` מעדיף את `zen-browser` ועובר ל־Chromium בהיעדרו.]),
  row("S+Space", [משגר יישומים דרך `tofi-drun`. לפני ההתקנה שלו נבחרת פקודה מרשימת `compgen -c` באמצעות `fzf` בתוך Foot.]),
  row("S+Alt+Space", [התפריט `menus`. כל בורר טקסט שקורא ל־`menu-pick` משתמש ב־Tofi אם קיים, אחרת ב־Foot וב־fzf.]),
  row("S+Ctrl+W / B / A", [עם Super ו־Ctrl פותחים בהתאמה רשת, בלוטות׳ ושמע. גם לחיצה על הסמל בסרגל פותחת אותו כלי דרך `tui`.]),
  row("S+T", [חלון המשימות של Todoist. לחיצה נוספת סוגרת אותו.]),
  row("S+C / S+S / S+V", [מחשבון, מסוף נשלף בסביבת `magic`, או החלפת מצב ציפה ושינוי גודל ל־600 על 500.]),
  row("S+H/J/K/L", [מיקוד שמאלה, למטה, למעלה וימינה. הוספת Shift מזיזה את החלון עצמו.]),
  row("S+1…9 / S+0", [מעבר לסביבות 1 עד 10. עם Shift מעבירים אליהן חלון. עם Super וגרירת עכבר מזיזים בשמאלי ומשנים גודל בימני.]),
  row("Print", [הסקריפט `screenshot` בוחר אזור בגרירה. בלחיצה קצרה הוא מחפש חלון מתאים ואז מסך. התמונה נשמרת ב־`~/Pictures` ומועתקת ללוח.]),
)
== מה קובע את פריסת החלונות?
`looknfeel.lua` בוחר Dwindle עם רווח פנימי 1, חיצוני 3 ומסגרת 1. בחלון מרוצף יחיד או במסך מלא הכללים מסירים רווחים ומסגרת. הפינות מרובעות והאנימציות כבויות. שינוי כותרת של חלון Zen שאינו פעיל מעביר אליו את המיקוד.

הסקריפט `tui` פותח Foot עם מזהה יישום. הכללים מציפים וממרכזים את `TUI` בגודל 800 על 600 ואת `TUI-small` בגודל 480 על 300. המסוף הנשלף הוא 900 על 500 ו־LocalSend מקבל 400 על 600.

מקשי המדיה משנים שמע ובהירות בצעדים של 5%. השמע מוגבל ל־100%. יש השתקה נפרדת למיקרופון. מד Wob מוצג לחצי שנייה. מקש `XF86Display` פונה לבקר תאורת המקלדת של ThinkPad במפורש.

#chapter[מה החליף את Omarchy]
בהשוואה לעותק המקומי של `~/.config` נמצאו 12 קבצים זהים ו־24 שונים מתוך 36 קובצי הפרויקט. הקבצים הזהים הם הגדרות Neovim, ‏Tmux, ‏Sioyek, ‏Zathura ו־imv. ההשוואה מתייחסת רק לנתיבים שקיימים בפרויקט. קובץ שונה יכול לכלול גם שינוי קטן בלבד.

#pairs(
  row("omarchy-menu", [הקיצור קורא כעת ל־`menus`. תת־התפריט `system-menu` מציע נעילה, אתחול וכיבוי. שתי פעולות החשמל משתמשות בדגל `-i` שעוקף עיכובים של יישומים.]),
  row("omarchy-capture-\nscreenshot", [הסקריפט המקומי משלב נתוני חלונות מ־`hyprctl` עם `jq`, ‏`slurp`, ‏`grim` ולוח ההעתקה.]),
  row("omarchy-system-lock", [הנעילה וההתעוררות מוגדרות ישירות ב־Hypridle. אין שם הפעלה של שומר המסך הישן או פקודה נפרדת לנעילת 1Password.]),
  row("omarchy/current/theme", [הצבעים נשמרים בקבצים של כל תוכנה. Waybar לבן על שחור. Foot ו־Mako משתמשים בטקסט בגוון `#c0caf5`.]),
  row("omarchy-powerprofiles-init", [בחירה ידנית דרך `power-profile`. אין ב־`autostart.lua` אתחול מקביל של פרופיל או הפעלת מנגנון המעקב הישן אחרי מסכים.]),
)
לא נמצאו הפניות מפורשות ל־Omarchy בתיקיות `bin/` ו־`dotfiles/`. כדי לוודא שהמעבר שלם צריך לבדוק גם את ההתנהגות בחיבור מסך חיצוני, בשינה ובהתעוררות ובהחלפת מקור מתח.

== מעקב אחרי פעולה מהתפריט
- *זיהוי טקסט.* בחירה ב־`ocr` מפעילה את `slurp` לסימון מלבן. `grim` מזרים תמונה ל־Tesseract עם `eng+heb`. התוצאה עוברת ל־`wl-copy` ומתקבלת התראה. בחירת צבע משתמשת ב־`hyprpicker` ומעתיקה ערך הקסדצימלי.
- *קישורים ומוזיקה.* `links` קורא שורות במבנה `label:url` מתוך `~/Documents/md_files/links` ופותח דרך `xdg-open`. ‏`music` בוחר קובץ מתוך `~/Music` ומנגן ב־mpv. אפשר לשנות את המקורות דרך `LINKS_FILE` ו־`MUSIC_DIR`.
- *משימות.* `todo` פותח חלון Quickshell עם כל המשימות הפתוחות ב־Todoist לפי תאריך, ובסוף אלה שבלי תאריך. הקלדה ו־Enter מוסיפות משימה. בחירה בחצים ו־Enter, או לחיצה, מסמנות אותה כבוצעה. לחיצה על ההתראה מבטלת, חוץ ממשימות חוזרות. הקריאות ל־API נמצאות ב־`todoist` והטוקן נשמר ב־GNOME Keyring באמצעות `secret-tool store --label="Todoist API token" service todoist account personal`.
- *לוח ההעתקה.* `clipmenu-tofi` מפענח את הפריט שנבחר ומעתיק אותו בחזרה בלי למחוק אותו מההיסטוריה. `passmenu-tofi` מעתיק כברירת מחדל את כל פלט הרשומה. עם הארגומנט `user` נלקח השדה שאחרי `login:`. ההעתקה מסומנת כרגישה ושתי הבחירות מתנקות אחרי 45 שניות.

#chapter[יישומי ברירת מחדל, עברית ומסוף]
== איזה קובץ נפתח ובאיזה יישום?
`mimeapps.list` משייך טקסט פשוט ל־Neovim, תיקיות ל־Nautilus, קובצי PNG ו־JPEG ל־imv ומסמכי PDF ל־Zathura. עבור HTML וקישורי HTTP ו־HTTPS מופיע תחילה `zen.desktop` ואחריו `chromium.desktop`. שינוי דפדפן דורש בדיקה גם כאן וגם ב־`bin/open-browser`. הראשון בוחר לפי מזהה יישום והשני לפי פקודה זמינה.

- `chromium-flags.conf` בוחר Wayland, מאפשר ניווט בהיסטוריה במחוות ומבטל את `WaylandWpColorManagerV1` כפתרון לקריסה.
- ב־imv הקיצור `Ctrl+P` מדפיס, `Ctrl+R` מסובב את הקובץ עצמו ב־90 מעלות. *שני קיצורי המחיקה מפעילים rm ישירות.* ‏`Ctrl+X` מוחק ויוצא, ועם Shift מוחק וסוגר את התמונה הנוכחית.
- Zathura מעתיקה בחירה ללוח הרגיל. ב־Sioyek גודל הגופן 24, ‏`i` מחליף מצב כהה ו־`L` עובר לראש העמוד ולימין.

== גופנים וכיווניות
פרופיל הבסיס מבקש `noto-fonts`, ‏`noto-fonts-emoji` ו־`ttf-liberation`. הקובץ `fontconfig/fonts.conf` מעדיף Liberation Sans ו־Liberation Serif ולרוחב קבוע את Cascadia Code NF. ‏Foot, ‏Waybar, ‏Tofi, ‏Mako ו־Hyprlock מבקשים `monospace`. כדאי לבדוק עם `fc-match monospace` איזה גופן נבחר בפועל, במיוחד אם חסרים סמלים.

`install_hebrew_fonts` מוריד מתוך Google Fonts את Heebo, Noto Sans Hebrew, Assistant, Frank Ruhl Libre, Rubik, David Libre, Noto Serif Hebrew, Alef, IBM Plex Sans Hebrew, Miriam Libre, Arimo, Varela Round, Tinos, Bona Nova ו־Suez One. היעד הוא `/usr/share/fonts/truetype/google-fonts/hebrew`. אם כבר נמצא שם קובץ TTF, הסקריפט רק מרענן את המטמון. כישלון הורדה אינו עוצר את ההתקנה.

== עבודה במסוף
Foot משתמש בגופן בגודל 12 ו־`F11` למסך מלא. ב־`zsh/.zshrc` מופעלים מצב Vi, השלמה, חיפוש fzf והיסטוריה משותפת של עד 10,000 פקודות ב־`~/.local/state/zsh-history`. ‏Neovim משמש גם לקריאת דפי man. בסוף נטען `secrets.zsh` אם הוא קיים.

הפקודה `t` מתחברת ל־Tmux קיים או יוצרת הפעלה בשם `main` עם Neovim וחלון נוסף. המספור מתחיל ב־1 והסרגל למעלה. `v` פותח את העורך, `o` פותח לפי שיוך, `pfzf` מחפש חבילות מותקנות ו־`mem` מוסיף שורה מתוארכת ל־`~/Documents/md_files/mem.md`. תיקיית `md_files` דורשת יצירה או שחזור.

#chapter[פיתוח, עריכה ותחזוקת חבילות]
== מה Neovim מתקין בעצמו?
`nvim/init.lua` קובע את מקש הרווח בתור Leader וטוען את האפשרויות, התוספים, הקיצורים והאירועים. `nvim/lua/plugins.lua` משתמש ב־`vim.pack`. רשימת הגרסאות נמצאת ב־`nvim/nvim-pack-lock.json`. פתיחה ראשונה עשויה לדרוש רשת גם אחרי סיום התקנת החבילות.

#pairs(
  row("options.lua", [מספרי שורות יחסיים, הזחה בשני רווחים, חיפוש שמתחשב באותיות גדולות, לוח משותף עם המערכת והצגת אבחנות בתוך הטקסט.]),
  row("plugins.lua", [Treesitter לניתוח תחביר, Autopairs לסגירת זוגות, Tokyo Night למראה, Mini לכלי עריכה, Oil לקבצים, Devicons לסמלים, Marks לסימניות ו־FzfLua לחיפוש.]),
  row("Mason / LSP", [דרך `mason-lspconfig` מתבקשים `ruff`, ‏`ty` ו־`jedi_language_server` לפייתון, `tinymist` ל־Typst ו־`clangd` למשפחת C. ‏Blink מספק השלמה ו־`uv.nvim` מחבר את סביבת Python.]),
  row("keymaps.lua", [מינוס פותח את Oil. אחרי רווח, `ff` מחפש קבצים, `fg` מחפש תוכן, `fr` מציג אחרונים ו־`rn` משנה שם. `gd` עובר להגדרה.]),
  row("autocmd.lua", [לפני שמירה נשלחת בקשת עיצוב ל־LSP. בפייתון מבוטל מידע בריחוף מ־Ruff ומ־ty כדי להשאיר את Jedi כמקור.]),
)
בפתיחת קובץ Typst הראשון בהפעלת העורך מופעל `typst watch` ונפתח PDF באותו שם ב־Zathura ברגע שהקובץ קיים. בנפרד, תוסף `typst-preview.nvim` מוגדר לפתוח תצוגה דרך Chromium. כך אפשר לדעת מי פתח כל חלון.

== ניהול הקוד והמערכת
- בקובץ `git/config` ענף ברירת המחדל הוא `master`, משיכה משתמשת ב־rebase, והזדהות HTTPS ב־GitHub וב־Gist עוברת דרך `gh`. הקיצורים הם `co`, ‏`br`, ‏`ci` ו־`st`.
- `pkg install` מציע חבילות מהמאגרים עם תצוגת פרטים. `pkg remove` מציג חבילות שהותקנו במפורש ומריץ `pacman -Rns`. כדאי לעבור על רשימת ההסרה המלאה לפני אישור.
- `update` מריץ `pacman -Syu`, אחריו `yay -Sua` אם זמין, ולבסוף מנסה להסיר תלויות יתומות. `update -y` מדלג על אישורים. שגיאות בשלב הניקוי מושתקות. עדכון כזה אינו מעתיק מחדש את הדוטפיילס.
- ב־btop מופעלים מקשי Vim. ‏Tealdeer מציג דוגמאות בתצוגה קומפקטית ומוגדר לעדכן את המטמון אחרי 720 שעות.


#chapter[מה מתווסף אחרי הכניסה הראשונה]
הפקודה `setup` מריצה שלושה שלבים לפי הסדר. שלב שנכשל לא עוצר את הבאים, ובסוף מודפסת הפקודה להרצה חוזרת שלו. אפשר להריץ שלב יחיד עם `--aur`, ‏`--personal` או `--backup`. מריצים כמשתמש רגיל, בלי sudo.

== תוכנות מ־AUR
הסקריפט `setup-aur` בונה את `yay` אם הוא חסר ומתקין עשר חבילות בנפרד. בשני השלבים `--noconfirm` מאשר את ברירות המחדל. ייתכן ש־`sudo` יבקש אימות.
- `zen-browser-bin` הוא הדפדפן הראשי, `tofi` הוא התפריט הגרפי ו־`ttf-ms-fonts` מוסיף את הגופנים של Microsoft.
- `rstudio-desktop-bin` היא סביבת עבודה ל־R, ‏`pandoc-bin` ממיר בין פורמטים של מסמכים, `sioyek-appimage` הוא קורא PDF למאמרים ו־`localsend-bin` מעביר קבצים ברשת המקומית.
- `claude-code`, ‏`t3code-bin` ו־`pi` הם כלי ה־AI. כל אחד מבקש התחברות בהפעלה הראשונה.

== חשבונות וקבצים אישיים
הסקריפט `setup-personal` מבצע לפי הסדר:
+ מתקין את `tailscale`, ‏`rclone`, ‏`fuse3` ו־`rsync`, מפעיל את השירות `tailscaled` ומבקש התחברות.
+ יוצר מפתח SSH ב־`~/.ssh/id_ed25519` אם אין, ומעתיק אותו לשרת הבית.
+ מעתיק מהשרת קבצים נבחרים: `secrets.zsh`, ההגדרות של rclone והגדרות של Claude, ‏pi ו־T3 Code. *קובץ שכבר קיים במחשב לא נדרס.*
+ מתחבר ל־GitHub דרך `gh`, מוסיף ל־Claude את שרת alphaxiv ומגדיר את rclone. אם קיים חיבור בשם `gdrive`, הוא מעוגן ב־`~/GoogleDrive` בכל כניסה.

*לפני שמוחקים את המחשב הישן* צריך להריץ בו `setup-personal push`, שמעתיק לשרת רק את הרשימה הזו. פרויקטים, מסמכים, מפתחות GPG, מאגר הסיסמאות והיסטוריית השיחות אינם כלולים בה.

== מה נשאר ידני?
- רישום טביעת אצבע עם `fprintd-enroll`.
- שחזור מפתח ה־GPG ומאגר הסיסמאות לפי הפרק האחרון, או יצירת מפתח חדש ואז `pass init`. בלי גיבוי של המפתח הפרטי אין דרך לשחזר את הסיסמאות.
- הפעלת `sshd` ופתיחת חומת האש, אם רוצים להתחבר למחשב מבחוץ.

#chapter[גיבוי, שחזור ובדיקה]
== איך הגיבוי עובד?
*עד שמריצים את `setup-backup` אין שום גיבוי.* הסקריפט מתקין `btrbk`, כותב את `/etc/btrbk/btrbk.conf`, מפעיל את `btrbk.timer` לריצה יומית ומבצע גיבוי ראשון.

#flow(
  node((0,0), [`@`]), node((0,1), [`@home`]),
  node((1,0.5), [`/.snapshots`]),
  node((2,0.5), [server (SSH)\ or Btrfs disk]),
  edge((0,0), (1,0.5), "->"), edge((0,1), (1,0.5), "->"),
  edge((1,0.5), (2,0.5), "-->", [optional]),
)

#pairs(
  row("/.snapshots", [צילומים מקומיים: 3 יומיים, שבועי אחד וחודשי אחד. מגינים מטעויות, לא מתקלה בדיסק.]),
  row("target", [עותק ביעד חיצוני: 3 יומיים, שבועי אחד, 3 חודשיים ושנתי אחד. היעד חייב להיות Btrfs. תשובה ריקה בסקריפט משאירה צילומים מקומיים בלבד.]),
)
לא נכללים בגיבוי: `/boot`, ‏`/var/log` ומטמון החבילות.

== שחזור
*קובץ בודד* פשוט מעתיקים מתוך הצילום. השם כולל תאריך ושעה:

```
sudo btrbk list snapshots
cp -a /.snapshots/home.<DATE>/<USER>/<FILE> ~/
```

*החזרת כל המערכת* נעשית מתוך Arch live. מזהים את מחיצת LUKS עם `lsblk`, ואז:

```
cryptsetup open <LUKS_PARTITION> root
mount -o subvolid=5 /dev/mapper/root /mnt
mv /mnt/@ /mnt/@old
btrfs subvolume snapshot /mnt/@old/.snapshots/root.<DATE> /mnt/@
```

הפעולה לא נוגעת ב־`@home`. היא גם לא מחזירה את `/boot`: אם הליבה עודכנה מאז הצילום, צריך להיכנס למערכת עם `arch-chroot` ולהתקין מחדש את `linux` לפני האתחול. הצילומים הישנים נשארים בתוך `@old`, ולכן לא מוחקים אותו לפני שבודקים שהכול עובד. הנוהל הזה לא נוסה על ההתקנה, וכדאי לתרגל אותו פעם אחת במכונה הווירטואלית.

== מה המתקין בודק לפני המחיקה?
`install.sh` דורש Arch live במצב UEFI עם archinstall 4.5, ומוודא שכל החבילות קיימות במאגרים. הוא מסרב לדיסק USB, לדיסק קטן מ־32 GiB ולדיסק שנמצא בשימוש. `install.sh --check` מריץ את הבדיקות בלי לשנות את הדיסק. בהתקנה אמיתית המחיקה מתחילה רק אחרי הקלדת `WIPE` ושם הדיסק. היומן נשמר ב־`/var/log/arch-setup.log`.

== איך בודקים מה קיים בפועל?
```
lsblk -f                               # disk, encryption, filesystems
findmnt -t btrfs                       # subvolumes and mount points
bootctl status                         # bootloader
swapon --show                          # swap
pacman -Qeq                            # explicitly installed packages
pacman -Qm                             # AUR / foreign packages
systemctl list-unit-files --state=enabled
systemctl --user list-unit-files --state=enabled
systemctl --failed                     # what is broken
sudo ufw status verbose                # firewall
sudo pacman -Qkk 2>/dev/null | grep -i modified    # edited package files
diff -r <REPO>/dotfiles ~/.config | grep -v '^Only in'   # drift from the repo
```

#chapter[השלמת השחזור האישי אחרי ההתקנה]
הפקודה `setup --personal` מחזירה הגדרות בלבד. את הפרויקטים, המסמכים, הסיסמאות ופרופיל הדפדפן מעתיקים ידנית מהגיבוי בשרת. כדאי לבחור בהתקנה את אותו שם משתמש, `nadav`, כי חלק מההגדרות מכילות נתיבים מלאים.

*1. חיבור לשרת.* מריצים את שני השלבים הראשונים. בפעם הראשונה תידרש סיסמת המשתמש בשרת. את הגיבוי מפעילים רק אחרי השחזור.

```
setup --aur
setup --personal
```

*2. בחירת הגיבוי.* אם נוצר גיבוי חדש יותר, מעדכנים את הנתיב. את כל השלבים הבאים מריצים באותו חלון מסוף.

```
HOST=nadavh@100.84.192.71
SRC=/backup/laptop/reinstall-20261223/home.20261223T2210/nadav
ssh $HOST ls -A $SRC
```

*3. פרויקטים ומסמכים.* אפשר להוסיף באותה צורה תיקיות נוספות מהרשימה, למשל `Pictures` או `Work`. הרצה חוזרת ממשיכה העתקה שנקטעה, אבל דורסת קבצים שנערכו בינתיים. סביבות Python לא מועתקות, ויוצרים אותן מחדש בכל פרויקט, למשל עם `uv sync`.

```
rsync -a --info=progress2 --exclude=.venv \
    $HOST:$SRC/Projects $HOST:$SRC/Documents ~/
```

*4. מפתח GPG וסיסמאות.* עושים זאת לפני שיוצרים מפתח חדש. אין צורך ב־`pass init`. הפקודה האחרונה צריכה להציג סיסמה.

```
gpgconf --kill all
rsync -a $HOST:$SRC/.gnupg $HOST:$SRC/.password-store ~/
gpg -K
pass show <ENTRY>
```

*5. פרופיל Zen.* סוגרים קודם את כל חלונות Zen, שנפתח לבד בכניסה. הפרופיל הריק נשמר בצד.

```
mv ~/.config/zen ~/.config/zen.new
rsync -a --info=progress2 $HOST:$SRC/.config/zen ~/.config/
```

*6. סיום.* פותחים את Zen, כמה מסמכים ופרויקט אחד. אם הכול במקום, מפעילים את הגיבוי. את הגיבוי הישן בשרת לא מוחקים עד שעובדים כמה שבועות עם המערכת החדשה.

```
setup --backup
```

== פתיחת USB הסיסמאות
ה־USB מוצפן ב־LUKS ומכיל עותק של המפתחות והסיסמאות. קובץ `README.txt` שבתוכו מסביר לאן להחזיר כל דבר. במערכת רגילה פותחים את מנהל הקבצים, לוחצים על `KEYS` ומקלידים את סיסמת ה־USB. מתוך Arch live מזהים אותו לפי הגודל עם `lsblk`, ואז:

```
cryptsetup open <USB_PARTITION> keys
mount --mkdir /dev/mapper/keys /run/keys
ls /run/keys
umount /run/keys && cryptsetup close keys
```

שולפים אותו לפני שמריצים את `install.sh`.
