--!nonstrict
-- CoyameUI: biblioteca de interface. Coloque como ModuleScript e use require() num LocalScript.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")

local CoyameUI = {}
CoyameUI.__index = CoyameUI
CoyameUI.Version = "1.3.0"

-- Vazio mostra o cenário animado; um ID de imagem cobre o cenário.
CoyameUI.DefaultBackground = ""

local Theme = {
	Base = Color3.fromRGB(2, 22, 24),
	Panel = Color3.fromRGB(0, 8, 10),
	Accent = Color3.fromRGB(0, 90, 96),
	AccentHover = Color3.fromRGB(0, 114, 121),
	Element = Color3.fromRGB(14, 38, 41),
	ElementHover = Color3.fromRGB(22, 52, 56),
	Field = Color3.fromRGB(62, 70, 70),
	Text = Color3.fromRGB(245, 250, 250),
	SubText = Color3.fromRGB(150, 175, 176),
}

-- Idiomas: cada linha segue a ordem de TEXT_KEYS.
local TEXT_KEYS = {
	"settings",
	"config",
	"search",
	"custom",
	"bgcolor",
	"btncolor",
	"txtcolor",
	"font",
	"imageid",
	"imagealpha",
	"restore",
	"interface",
	"menukey",
	"animspeed",
	"language",
	"notifications",
	"testnotif",
	"testmsg",
	"info",
	"nickname",
	"version",
	"copy",
	"copied",
	"presscopy",
	"configs",
	"cfgname",
	"create",
	"save",
	"saved_list",
	"load",
	"autosave",
	"join_section",
	"placeid",
	"jobid_dest",
	"paste_job",
	"join",
	"teleporting",
	"created",
	"saved",
	"loaded",
	"failed",
	"invalid_name",
	"exists",
	"notfound",
	"invalid_id",
	"invalid_place",
	"invalid_job",
	"select",
	"none",
	"session_only",
}

local LANGUAGE_NAMES = {
	"Português",
	"English",
	"Español",
	"Français",
	"Deutsch",
	"Italiano",
	"Русский",
	"日本語",
	"中文",
	"한국어",
	"العربية",
	"हिन्दी",
	"Türkçe",
	"Polski",
	"Nederlands",
	"Bahasa Indonesia",
	"Tiếng Việt",
	"ไทย",
	"Українська",
	"Svenska",
}

local STRINGS = {}
for language, row in {
	["Português"] = [=[Settings|Config|Buscar...|Personalização|Cor do fundo|Cor dos botões|Cor das letras|Fonte das letras|ID da imagem de fundo|Transparência da imagem|Restaurar aparência|Interface|Tecla do menu|Velocidade das animações|Idioma|Ativar notificações|Testar notificação|As notificações estão funcionando.|Informações|Nickname|Versão da UI|Copiar|Copiado.|Aperte Ctrl+C.|Configs|Nome do config|Criar config|Salvar config|Configs salvos|Carregar config|Salvar automático|Entrar em servidor|Place ID de destino|Job ID de destino|Cole o Job ID|Entrar no servidor|Teleportando...|Config criado.|Config salvo.|Config carregado.|Algo falhou.|Nome inválido: use .txt ou .lua|Esse arquivo já existe.|Config não encontrado.|ID inválido.|Place ID inválido.|Job ID inválido.|Selecionar|Nenhuma|Salvo só nesta sessão.]=],
	["English"] = [=[Settings|Config|Search...|Customization|Background color|Button color|Text color|Text font|Background image ID|Image transparency|Restore appearance|Interface|Menu key|Animation speed|Language|Enable notifications|Test notification|Notifications are working.|Information|Nickname|UI version|Copy|Copied.|Press Ctrl+C.|Configs|Config name|Create config|Save config|Saved configs|Load config|Auto save|Join a server|Target Place ID|Target Job ID|Paste the Job ID|Join server|Teleporting...|Config created.|Config saved.|Config loaded.|Something failed.|Invalid name: use .txt or .lua|That file already exists.|Config not found.|Invalid ID.|Invalid Place ID.|Invalid Job ID.|Select|None|Saved for this session only.]=],
	["Español"] = [=[Ajustes|Config|Buscar...|Personalización|Color de fondo|Color de botones|Color del texto|Fuente del texto|ID de imagen de fondo|Transparencia de imagen|Restaurar apariencia|Interfaz|Tecla del menú|Velocidad de animación|Idioma|Activar notificaciones|Probar notificación|Las notificaciones funcionan.|Información|Apodo|Versión de la UI|Copiar|Copiado.|Pulsa Ctrl+C.|Configs|Nombre del config|Crear config|Guardar config|Configs guardados|Cargar config|Guardado automático|Entrar a un servidor|Place ID de destino|Job ID de destino|Pega el Job ID|Entrar al servidor|Teletransportando...|Config creado.|Config guardado.|Config cargado.|Algo falló.|Nombre inválido: usa .txt o .lua|Ese archivo ya existe.|Config no encontrado.|ID inválido.|Place ID inválido.|Job ID inválido.|Seleccionar|Ninguna|Guardado solo en esta sesión.]=],
	["Français"] = [=[Paramètres|Config|Rechercher...|Personnalisation|Couleur du fond|Couleur des boutons|Couleur du texte|Police du texte|ID de l'image de fond|Transparence de l'image|Restaurer l'apparence|Interface|Touche du menu|Vitesse des animations|Langue|Activer les notifications|Tester la notification|Les notifications fonctionnent.|Informations|Pseudo|Version de l'UI|Copier|Copié.|Appuyez sur Ctrl+C.|Configs|Nom de la config|Créer la config|Enregistrer la config|Configs enregistrées|Charger la config|Sauvegarde auto|Rejoindre un serveur|Place ID cible|Job ID cible|Collez le Job ID|Rejoindre|Téléportation...|Config créée.|Config enregistrée.|Config chargée.|Une erreur est survenue.|Nom invalide : .txt ou .lua|Ce fichier existe déjà.|Config introuvable.|ID invalide.|Place ID invalide.|Job ID invalide.|Choisir|Aucune|Enregistré pour cette session.]=],
	["Deutsch"] = [=[Einstellungen|Config|Suchen...|Anpassung|Hintergrundfarbe|Button-Farbe|Textfarbe|Schriftart|Hintergrundbild-ID|Bildtransparenz|Aussehen zurücksetzen|Oberfläche|Menütaste|Animationstempo|Sprache|Benachrichtigungen aktivieren|Benachrichtigung testen|Benachrichtigungen funktionieren.|Informationen|Nickname|UI-Version|Kopieren|Kopiert.|Drücke Strg+C.|Configs|Config-Name|Config erstellen|Config speichern|Gespeicherte Configs|Config laden|Automatisch speichern|Server beitreten|Ziel-Place-ID|Ziel-Job-ID|Job ID einfügen|Beitreten|Teleportiere...|Config erstellt.|Config gespeichert.|Config geladen.|Etwas ist schiefgelaufen.|Ungültiger Name: .txt oder .lua|Datei existiert bereits.|Config nicht gefunden.|Ungültige ID.|Ungültige Place ID.|Ungültige Job ID.|Auswählen|Keine|Nur für diese Sitzung gespeichert.]=],
	["Italiano"] = [=[Impostazioni|Config|Cerca...|Personalizzazione|Colore di sfondo|Colore dei pulsanti|Colore del testo|Font del testo|ID immagine di sfondo|Trasparenza immagine|Ripristina aspetto|Interfaccia|Tasto del menu|Velocità animazioni|Lingua|Attiva notifiche|Prova notifica|Le notifiche funzionano.|Informazioni|Nickname|Versione UI|Copia|Copiato.|Premi Ctrl+C.|Configs|Nome config|Crea config|Salva config|Config salvate|Carica config|Salvataggio automatico|Entra in un server|Place ID di destinazione|Job ID di destinazione|Incolla il Job ID|Entra nel server|Teletrasporto...|Config creata.|Config salvata.|Config caricata.|Qualcosa è andato storto.|Nome non valido: .txt o .lua|Il file esiste già.|Config non trovata.|ID non valido.|Place ID non valido.|Job ID non valido.|Seleziona|Nessuno|Salvato solo per questa sessione.]=],
	["Русский"] = [=[Настройки|Конфиг|Поиск...|Персонализация|Цвет фона|Цвет кнопок|Цвет текста|Шрифт|ID фонового изображения|Прозрачность изображения|Сбросить внешний вид|Интерфейс|Клавиша меню|Скорость анимаций|Язык|Включить уведомления|Проверить уведомление|Уведомления работают.|Информация|Никнейм|Версия UI|Копировать|Скопировано.|Нажмите Ctrl+C.|Конфиги|Имя конфига|Создать конфиг|Сохранить конфиг|Сохранённые конфиги|Загрузить конфиг|Автосохранение|Вход на сервер|Place ID сервера|Job ID сервера|Вставьте Job ID|Подключиться|Телепортация...|Конфиг создан.|Конфиг сохранён.|Конфиг загружен.|Что-то пошло не так.|Неверное имя: .txt или .lua|Такой файл уже есть.|Конфиг не найден.|Неверный ID.|Неверный Place ID.|Неверный Job ID.|Выбрать|Нет|Сохранено только на эту сессию.]=],
	["日本語"] = [=[設定|コンフィグ|検索...|カスタマイズ|背景色|ボタンの色|文字の色|フォント|背景画像ID|画像の透明度|外観を元に戻す|インターフェース|メニューキー|アニメーション速度|言語|通知を有効にする|通知をテスト|通知は正常に動作しています。|情報|ニックネーム|UIバージョン|コピー|コピーしました。|Ctrl+Cを押してください。|コンフィグ一覧|コンフィグ名|コンフィグを作成|コンフィグを保存|保存済みコンフィグ|コンフィグを読み込む|自動保存|サーバーに参加|参加先のPlace ID|参加先のJob ID|Job IDを貼り付け|参加する|テレポート中...|作成しました。|保存しました。|読み込みました。|失敗しました。|無効な名前です。.txtか.luaのみ|そのファイルは既にあります。|コンフィグが見つかりません。|無効なIDです。|無効なPlace IDです。|無効なJob IDです。|選択|なし|このセッションのみ保存しました。]=],
	["中文"] = [=[设置|配置|搜索...|个性化|背景颜色|按钮颜色|文字颜色|字体|背景图片ID|图片透明度|恢复外观|界面|菜单按键|动画速度|语言|启用通知|测试通知|通知功能正常。|信息|昵称|界面版本|复制|已复制。|请按 Ctrl+C。|配置文件|配置名称|新建配置|保存配置|已保存的配置|加载配置|自动保存|加入服务器|目标 Place ID|目标 Job ID|粘贴 Job ID|加入|传送中...|配置已创建。|配置已保存。|配置已加载。|操作失败。|名称无效：仅限 .txt 或 .lua|该文件已存在。|未找到配置。|ID 无效。|Place ID 无效。|Job ID 无效。|请选择|无|仅在本次会话中保存。]=],
	["한국어"] = [=[설정|구성|검색...|사용자 지정|배경 색상|버튼 색상|글자 색상|글꼴|배경 이미지 ID|이미지 투명도|모양 초기화|인터페이스|메뉴 키|애니메이션 속도|언어|알림 켜기|알림 테스트|알림이 작동합니다.|정보|닉네임|UI 버전|복사|복사했습니다.|Ctrl+C를 누르세요.|구성 파일|구성 이름|구성 만들기|구성 저장|저장된 구성|구성 불러오기|자동 저장|서버 참가|대상 Place ID|대상 Job ID|Job ID 붙여넣기|참가하기|이동 중...|구성을 만들었습니다.|구성을 저장했습니다.|구성을 불러왔습니다.|실패했습니다.|잘못된 이름: .txt 또는 .lua|이미 있는 파일입니다.|구성을 찾을 수 없습니다.|잘못된 ID입니다.|잘못된 Place ID입니다.|잘못된 Job ID입니다.|선택|없음|이번 세션에만 저장했습니다.]=],
	["العربية"] = [=[الإعدادات|التهيئة|بحث...|التخصيص|لون الخلفية|لون الأزرار|لون النص|خط النص|معرف صورة الخلفية|شفافية الصورة|استعادة المظهر|الواجهة|زر القائمة|سرعة الحركة|اللغة|تفعيل الإشعارات|اختبار الإشعار|الإشعارات تعمل.|المعلومات|الاسم المستعار|إصدار الواجهة|نسخ|تم النسخ.|اضغط Ctrl+C.|ملفات التهيئة|اسم الملف|إنشاء ملف|حفظ الملف|الملفات المحفوظة|تحميل الملف|الحفظ التلقائي|الانضمام إلى خادم|معرف المكان المطلوب|معرف الخادم المطلوب|الصق Job ID|انضمام|جارٍ الانتقال...|تم إنشاء الملف.|تم حفظ الملف.|تم تحميل الملف.|حدث خطأ.|اسم غير صالح: .txt أو .lua|الملف موجود بالفعل.|الملف غير موجود.|معرف غير صالح.|Place ID غير صالح.|Job ID غير صالح.|اختر|لا شيء|محفوظ لهذه الجلسة فقط.]=],
	["हिन्दी"] = [=[सेटिंग्स|कॉन्फ़िग|खोजें...|अनुकूलन|पृष्ठभूमि रंग|बटन का रंग|अक्षरों का रंग|फ़ॉन्ट|पृष्ठभूमि चित्र ID|चित्र पारदर्शिता|रूप पहले जैसा करें|इंटरफ़ेस|मेनू कुंजी|एनिमेशन गति|भाषा|सूचनाएँ चालू करें|सूचना जाँचें|सूचनाएँ काम कर रही हैं।|जानकारी|उपनाम|UI संस्करण|कॉपी|कॉपी हो गया।|Ctrl+C दबाएँ।|कॉन्फ़िग फ़ाइलें|कॉन्फ़िग नाम|कॉन्फ़िग बनाएँ|कॉन्फ़िग सहेजें|सहेजे गए कॉन्फ़िग|कॉन्फ़िग लोड करें|स्वतः सहेजें|सर्वर से जुड़ें|लक्ष्य Place ID|लक्ष्य Job ID|Job ID चिपकाएँ|जुड़ें|भेजा जा रहा है...|कॉन्फ़िग बन गया।|कॉन्फ़िग सहेजा गया।|कॉन्फ़िग लोड हुआ।|कुछ गलत हुआ।|अमान्य नाम: .txt या .lua|फ़ाइल पहले से मौजूद है।|कॉन्फ़िग नहीं मिला।|अमान्य ID।|अमान्य Place ID।|अमान्य Job ID।|चुनें|कोई नहीं|केवल इस सत्र के लिए सहेजा गया।]=],
	["Türkçe"] = [=[Ayarlar|Yapılandırma|Ara...|Kişiselleştirme|Arka plan rengi|Düğme rengi|Yazı rengi|Yazı tipi|Arka plan resmi ID|Resim saydamlığı|Görünümü sıfırla|Arayüz|Menü tuşu|Animasyon hızı|Dil|Bildirimleri aç|Bildirimi dene|Bildirimler çalışıyor.|Bilgiler|Takma ad|Arayüz sürümü|Kopyala|Kopyalandı.|Ctrl+C tuşlarına bas.|Yapılandırmalar|Yapılandırma adı|Yapılandırma oluştur|Yapılandırmayı kaydet|Kayıtlı yapılandırmalar|Yapılandırmayı yükle|Otomatik kayıt|Sunucuya katıl|Hedef Place ID|Hedef Job ID|Job ID yapıştır|Katıl|Işınlanılıyor...|Yapılandırma oluşturuldu.|Yapılandırma kaydedildi.|Yapılandırma yüklendi.|Bir şeyler ters gitti.|Geçersiz ad: .txt veya .lua|Bu dosya zaten var.|Yapılandırma bulunamadı.|Geçersiz ID.|Geçersiz Place ID.|Geçersiz Job ID.|Seç|Yok|Yalnızca bu oturum için kaydedildi.]=],
	["Polski"] = [=[Ustawienia|Konfiguracja|Szukaj...|Personalizacja|Kolor tła|Kolor przycisków|Kolor tekstu|Czcionka|ID obrazu tła|Przezroczystość obrazu|Przywróć wygląd|Interfejs|Klawisz menu|Szybkość animacji|Język|Włącz powiadomienia|Testuj powiadomienie|Powiadomienia działają.|Informacje|Pseudonim|Wersja UI|Kopiuj|Skopiowano.|Naciśnij Ctrl+C.|Konfiguracje|Nazwa konfiguracji|Utwórz konfigurację|Zapisz konfigurację|Zapisane konfiguracje|Wczytaj konfigurację|Autozapis|Dołącz do serwera|Docelowe Place ID|Docelowe Job ID|Wklej Job ID|Dołącz|Teleportacja...|Utworzono konfigurację.|Zapisano konfigurację.|Wczytano konfigurację.|Coś poszło nie tak.|Zła nazwa: .txt lub .lua|Ten plik już istnieje.|Nie znaleziono konfiguracji.|Nieprawidłowe ID.|Nieprawidłowe Place ID.|Nieprawidłowe Job ID.|Wybierz|Brak|Zapisano tylko na tę sesję.]=],
	["Nederlands"] = [=[Instellingen|Config|Zoeken...|Aanpassen|Achtergrondkleur|Knopkleur|Tekstkleur|Lettertype|ID van achtergrondafbeelding|Transparantie afbeelding|Uiterlijk herstellen|Interface|Menutoets|Animatiesnelheid|Taal|Meldingen inschakelen|Melding testen|Meldingen werken.|Informatie|Bijnaam|UI-versie|Kopiëren|Gekopieerd.|Druk op Ctrl+C.|Configs|Confignaam|Config maken|Config opslaan|Opgeslagen configs|Config laden|Automatisch opslaan|Server joinen|Doel-Place ID|Doel-Job ID|Plak de Job ID|Joinen|Teleporteren...|Config gemaakt.|Config opgeslagen.|Config geladen.|Er ging iets mis.|Ongeldige naam: .txt of .lua|Dat bestand bestaat al.|Config niet gevonden.|Ongeldige ID.|Ongeldige Place ID.|Ongeldige Job ID.|Kiezen|Geen|Alleen voor deze sessie opgeslagen.]=],
	["Bahasa Indonesia"] = [=[Pengaturan|Konfigurasi|Cari...|Kustomisasi|Warna latar|Warna tombol|Warna teks|Jenis huruf|ID gambar latar|Transparansi gambar|Pulihkan tampilan|Antarmuka|Tombol menu|Kecepatan animasi|Bahasa|Aktifkan notifikasi|Uji notifikasi|Notifikasi berfungsi.|Informasi|Nama panggilan|Versi UI|Salin|Tersalin.|Tekan Ctrl+C.|Daftar konfigurasi|Nama konfigurasi|Buat konfigurasi|Simpan konfigurasi|Konfigurasi tersimpan|Muat konfigurasi|Simpan otomatis|Gabung ke server|Place ID tujuan|Job ID tujuan|Tempel Job ID|Gabung|Memindahkan...|Konfigurasi dibuat.|Konfigurasi disimpan.|Konfigurasi dimuat.|Terjadi kesalahan.|Nama tidak valid: .txt atau .lua|File itu sudah ada.|Konfigurasi tidak ditemukan.|ID tidak valid.|Place ID tidak valid.|Job ID tidak valid.|Pilih|Tidak ada|Hanya disimpan untuk sesi ini.]=],
	["Tiếng Việt"] = [=[Cài đặt|Cấu hình|Tìm kiếm...|Tùy chỉnh|Màu nền|Màu nút|Màu chữ|Phông chữ|ID ảnh nền|Độ trong suốt của ảnh|Khôi phục giao diện|Giao diện|Phím menu|Tốc độ hoạt ảnh|Ngôn ngữ|Bật thông báo|Thử thông báo|Thông báo đang hoạt động.|Thông tin|Biệt danh|Phiên bản UI|Sao chép|Đã sao chép.|Nhấn Ctrl+C.|Các cấu hình|Tên cấu hình|Tạo cấu hình|Lưu cấu hình|Cấu hình đã lưu|Tải cấu hình|Tự động lưu|Vào máy chủ|Place ID đích|Job ID đích|Dán Job ID|Tham gia|Đang dịch chuyển...|Đã tạo cấu hình.|Đã lưu cấu hình.|Đã tải cấu hình.|Đã xảy ra lỗi.|Tên không hợp lệ: .txt hoặc .lua|Tệp này đã tồn tại.|Không tìm thấy cấu hình.|ID không hợp lệ.|Place ID không hợp lệ.|Job ID không hợp lệ.|Chọn|Không có|Chỉ lưu trong phiên này.]=],
	["ไทย"] = [=[การตั้งค่า|คอนฟิก|ค้นหา...|ปรับแต่ง|สีพื้นหลัง|สีปุ่ม|สีตัวอักษร|แบบอักษร|ID รูปพื้นหลัง|ความโปร่งใสของรูป|คืนค่ารูปลักษณ์|อินเทอร์เฟซ|ปุ่มเมนู|ความเร็วแอนิเมชัน|ภาษา|เปิดการแจ้งเตือน|ทดสอบการแจ้งเตือน|การแจ้งเตือนทำงานแล้ว|ข้อมูล|ชื่อเล่น|เวอร์ชัน UI|คัดลอก|คัดลอกแล้ว|กด Ctrl+C|คอนฟิกทั้งหมด|ชื่อคอนฟิก|สร้างคอนฟิก|บันทึกคอนฟิก|คอนฟิกที่บันทึก|โหลดคอนฟิก|บันทึกอัตโนมัติ|เข้าเซิร์ฟเวอร์|Place ID ปลายทาง|Job ID ปลายทาง|วาง Job ID|เข้าร่วม|กำลังย้าย...|สร้างคอนฟิกแล้ว|บันทึกคอนฟิกแล้ว|โหลดคอนฟิกแล้ว|เกิดข้อผิดพลาด|ชื่อไม่ถูกต้อง: .txt หรือ .lua|มีไฟล์นี้อยู่แล้ว|ไม่พบคอนฟิก|ID ไม่ถูกต้อง|Place ID ไม่ถูกต้อง|Job ID ไม่ถูกต้อง|เลือก|ไม่มี|บันทึกเฉพาะรอบนี้]=],
	["Українська"] = [=[Налаштування|Конфіг|Пошук...|Персоналізація|Колір фону|Колір кнопок|Колір тексту|Шрифт|ID фонового зображення|Прозорість зображення|Скинути вигляд|Інтерфейс|Клавіша меню|Швидкість анімацій|Мова|Увімкнути сповіщення|Перевірити сповіщення|Сповіщення працюють.|Інформація|Нікнейм|Версія UI|Копіювати|Скопійовано.|Натисніть Ctrl+C.|Конфіги|Назва конфігу|Створити конфіг|Зберегти конфіг|Збережені конфіги|Завантажити конфіг|Автозбереження|Вхід на сервер|Place ID сервера|Job ID сервера|Вставте Job ID|Приєднатися|Телепортація...|Конфіг створено.|Конфіг збережено.|Конфіг завантажено.|Щось пішло не так.|Хибна назва: .txt або .lua|Такий файл уже є.|Конфіг не знайдено.|Хибний ID.|Хибний Place ID.|Хибний Job ID.|Вибрати|Немає|Збережено лише на цю сесію.]=],
	["Svenska"] = [=[Inställningar|Config|Sök...|Anpassning|Bakgrundsfärg|Knappfärg|Textfärg|Typsnitt|ID för bakgrundsbild|Bildens genomskinlighet|Återställ utseende|Gränssnitt|Menytangent|Animationshastighet|Språk|Aktivera aviseringar|Testa avisering|Aviseringarna fungerar.|Information|Smeknamn|UI-version|Kopiera|Kopierat.|Tryck Ctrl+C.|Configs|Confignamn|Skapa config|Spara config|Sparade configs|Ladda config|Spara automatiskt|Gå med i server|Mål-Place ID|Mål-Job ID|Klistra in Job ID|Gå med|Teleporterar...|Config skapad.|Config sparad.|Config laddad.|Något gick fel.|Ogiltigt namn: .txt eller .lua|Filen finns redan.|Config hittades inte.|Ogiltigt ID.|Ogiltigt Place ID.|Ogiltigt Job ID.|Välj|Ingen|Sparat bara för den här sessionen.]=],
} do
	local values = string.split(row, "|")
	STRINGS[language] = {}
	for index, key in TEXT_KEYS do
		STRINGS[language][key] = values[index]
	end
end

local DEFAULT_THEME = table.clone(Theme)

local FONTS = {
	["Josefin Sans"] = "JosefinSans",
	["Gotham"] = "GothamSSm",
	["Source Sans"] = "SourceSansPro",
	["Roboto"] = "Roboto",
	["Ubuntu"] = "Ubuntu",
	["Montserrat"] = "Montserrat",
}
local FONT_NAMES = { "Josefin Sans", "Gotham", "Source Sans", "Roboto", "Ubuntu", "Montserrat" }
local fontName = "Josefin Sans"

-- Propriedades que aceitam "@Chave" para seguir o tema.
local THEMED = {
	BackgroundColor3 = true,
	TextColor3 = true,
	ScrollBarImageColor3 = true,
	Color = true,
	FontFace = true,
}

local function resolve(key)
	if key == "Bold" or key == "Regular" then
		return Font.new("rbxasset://fonts/families/" .. FONTS[fontName] .. ".json", Enum.FontWeight[key])
	end
	return Theme[key]
end

local WINDOW_WIDTH, WINDOW_HEIGHT, HEADER_HEIGHT = 642, 493, 56

local function create(className, props, children)
	local instance = Instance.new(className)
	for key, value in props or {} do
		if key == "Parent" then
			continue
		end
		if THEMED[key] and type(value) == "string" then
			local themeKey = string.sub(value, 2)
			instance:SetAttribute("Theme_" .. key, themeKey)
			instance[key] = resolve(themeKey)
		else
			instance[key] = value
		end
	end
	for _, child in children or {} do
		child.Parent = instance
	end
	if props and props.Parent then
		instance.Parent = props.Parent
	end
	return instance
end

local function corner(radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function tween(instance, duration, goal, style)
	local animation = TweenService:Create(
		instance,
		TweenInfo.new(duration, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		goal
	)
	animation:Play()
	return animation
end

local function label(props)
	local defaults = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = "@Bold",
		TextColor3 = "@Text",
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}
	for key, value in props do
		defaults[key] = value
	end
	return create("TextLabel", defaults)
end

local function button(props, radius)
	local defaults = {
		AutoButtonColor = false,
		BorderSizePixel = 0,
		BackgroundColor3 = "@Accent",
		FontFace = "@Bold",
		TextColor3 = "@Text",
		TextSize = 15,
		Text = "",
	}
	for key, value in props do
		defaults[key] = value
	end
	local instance = create("TextButton", defaults)
	corner(radius or 8).Parent = instance
	return instance
end

local function isPointer(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

-- Funções puras (testáveis fora do jogo)
local function snap(value, minimum, maximum, increment)
	local steps = math.floor((value - minimum) / increment + 0.5)
	local result = minimum + steps * increment
	result = math.floor(result * 1e6 + 0.5) / 1e6
	return math.clamp(result, minimum, maximum)
end

local function isFiniteNumber(value)
	return type(value) == "number" and value == value and math.abs(value) ~= math.huge
end

local fileStorage

local STATE_FILE = "coyame_state.txt"

-- Aceita só .txt e .lua, sem caminhos.
local function normalizeName(name)
	if type(name) ~= "string" then
		return nil
	end
	name = string.match(name, "^%s*(.-)%s*$")
	if not string.find(name, ".", 1, true) then
		name ..= ".txt"
	end
	local base, extension = string.match(name, "^([%w_%- ]+)%.(%a+)$")
	if not base or #base > 40 then
		return nil
	end
	extension = string.lower(extension)
	if extension ~= "txt" and extension ~= "lua" then
		return nil
	end
	local result = base .. "." .. extension
	if string.lower(result) == STATE_FILE then
		return nil
	end
	return result
end

-- Arquivos só existem se o ambiente tiver estas funções; no Studio retorna nil.
function fileStorage()
	if type(writefile) ~= "function" or type(readfile) ~= "function" or type(isfile) ~= "function" then
		return nil
	end
	local folder = ""
	if type(makefolder) == "function" and type(isfolder) == "function" then
		if not isfolder("CoyameUI") then
			makefolder("CoyameUI")
		end
		folder = "CoyameUI/"
	end
	return {
		Save = function(name, content)
			writefile(folder .. name, content)
			return true
		end,
		Load = function(name)
			return isfile(folder .. name) and readfile(folder .. name) or nil
		end,
		List = type(listfiles) == "function" and function()
			local names = {}
			for _, path in listfiles(folder) do
				table.insert(names, string.match(path, "[^/\\]+$"))
			end
			return names
		end or nil,
	}
end

----------------------------------------------------------------------
-- Cenário animado: corredor com névoa e grama, feito só com Frames
----------------------------------------------------------------------

-- As medidas abaixo são em pixels da imagem de referência (1453 x 1083).
local SCENE_WIDTH, SCENE_HEIGHT = 1453, 1083
local SCENE_STEP = 1 / 30

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- Folha presa na base: devolve o centro dela para um ângulo (graus, 0 = em pé).
local function bladeCenter(baseX, baseY, length, degrees)
	local radians = math.rad(degrees)
	return baseX + math.sin(radians) * length / 2, baseY - math.cos(radians) * length / 2
end

local function buildScene(parent)
	local sx, sy = WINDOW_WIDTH / SCENE_WIDTH, WINDOW_HEIGHT / SCENE_HEIGHT
	local random = Random.new(1207)

	local root = Instance.new("CanvasGroup")
	root.Name = "Scene"
	root.Size = UDim2.fromOffset(WINDOW_WIDTH, WINDOW_HEIGHT)
	root.BackgroundColor3 = rgb(40, 41, 42)
	root.BorderSizePixel = 0
	corner(10).Parent = root

	local order = 0
	local function frame(x, y, w, h, color, alpha, holder)
		order = order + 1
		local item = Instance.new("Frame")
		item.Position = UDim2.fromOffset(x * sx, y * sy)
		item.Size = UDim2.fromOffset(w * sx, h * sy)
		item.BackgroundColor3 = color
		item.BackgroundTransparency = alpha or 0
		item.BorderSizePixel = 0
		item.ZIndex = order
		item.Parent = holder or root
		return item
	end

	local function round(item)
		local shape = Instance.new("UICorner")
		shape.CornerRadius = UDim.new(0.5, 0)
		shape.Parent = item
		return item
	end

	-- stops: { {tempo, cor, transparência}, ... }
	local function gradient(item, rotation, stops)
		local colors, alphas = {}, {}
		for index, stop in ipairs(stops) do
			colors[index] = ColorSequenceKeypoint.new(stop[1], stop[2])
			alphas[index] = NumberSequenceKeypoint.new(stop[1], stop[3] or 0)
		end
		item.BackgroundColor3 = Color3.new(1, 1, 1)
		local effect = Instance.new("UIGradient")
		effect.Rotation = rotation
		effect.Color = ColorSequence.new(colors)
		effect.Transparency = NumberSequence.new(alphas)
		effect.Parent = item
		return item
	end

	-- Barra inclinada entre dois pontos (Frame girado).
	local function line(x1, y1, x2, y2, thickness, color, alpha)
		local dx, dy = (x2 - x1) * sx, (y2 - y1) * sy
		local length = math.sqrt(dx * dx + dy * dy)
		local item = frame(0, 0, 0, 0, color, alpha)
		item.AnchorPoint = Vector2.new(0.5, 0.5)
		item.Position = UDim2.fromOffset((x1 + x2) / 2 * sx, (y1 + y2) / 2 * sy)
		item.Size = UDim2.fromOffset(length, thickness * sy)
		item.Rotation = math.deg(math.atan2(dy, dx))
		return item
	end

	-- Paredes e teto
	gradient(frame(0, 0, 1453, 720, rgb(0, 0, 0)), 90, {
		{ 0, rgb(32, 33, 34) }, { 0.45, rgb(52, 53, 55) }, { 1, rgb(92, 94, 96) },
	})

	-- Janelas grandes: o céu é montado em tiras para seguir a perspectiva.
	local clouds = {}
	local function cloudBox(x, y, w, h, count)
		local clip = frame(x, y, w, h, rgb(0, 0, 0), 1)
		clip.ClipsDescendants = true
		for index = 1, count do
			local puff = frame(0, 0, 0, 0, rgb(0, 0, 0), 1, clip)
			local radius = random:NextNumber(26, 46)
			for part = 1, 7 do
				local size = radius * (1.6 - math.abs(part - 4) * 0.22) * random:NextNumber(0.85, 1.15)
				local blob = round(frame(
					(part - 4) * radius * 0.45 - size / 2, -size * random:NextNumber(0.55, 0.75),
					size, size, rgb(0, 0, 0), 0, puff))
				gradient(blob, 90, {
					{ 0, rgb(244, 240, 234), 0.1 }, { 0.6, rgb(186, 188, 194), 0.3 }, { 1, rgb(150, 156, 170), 0.85 },
				})
			end
			table.insert(clouds, {
				frame = puff,
				x = (index - 1) / count * (w + 260),
				y = random:NextNumber(h * 0.25, h),
				speed = random:NextNumber(5, 12),
				span = w + 260,
			})
		end
	end

	-- Cantos em pixels da referência: esquerda (x, topo, base) e direita (x, topo, base).
	local function skyStrips(x1, top1, bottom1, x2, top2, bottom2, color, lower)
		local x = x1
		while x < x2 do
			local t = (x + 4 - x1) / (x2 - x1)
			local top = top1 + (top2 - top1) * t
			local bottom = bottom1 + (bottom2 - bottom1) * t
			gradient(frame(x, top, 9, bottom - top, rgb(0, 0, 0)), 90, { { 0, color }, { 1, lower } })
			x = x + 8
		end
	end

	skyStrips(0, 140, 570, 290, 338, 603, rgb(128, 141, 160), rgb(176, 180, 188))
	cloudBox(0, 345, 286, 225, 6)
	cloudBox(0, 235, 135, 115, 3)
	skyStrips(1118, 345, 608, 1374, 165, 572, rgb(96, 120, 150), rgb(150, 162, 180))
	cloudBox(1122, 345, 250, 225, 5)
	cloudBox(1255, 255, 115, 95, 2)

	local trim, dark = rgb(196, 195, 192), rgb(104, 104, 106)
	-- janela esquerda
	line(6, 138, 300, 342, 24, trim)
	line(-10, 572, 290, 605, 16, trim)
	line(292, 336, 280, 608, 24, trim)
	line(8, 138, -8, 576, 18, dark)
	line(166, 254, 142, 588, 20, trim)
	line(146, 266, 124, 584, 7, dark)
	line(-4, 342, 280, 458, 9, dark)
	-- janela direita
	line(1114, 345, 1374, 164, 24, trim)
	line(1122, 608, 1402, 571, 16, trim)
	line(1120, 340, 1134, 610, 24, trim)
	line(1369, 164, 1399, 574, 18, dark)
	line(1232, 265, 1256, 592, 20, trim)
	line(1250, 270, 1274, 590, 7, dark)
	line(1129, 464, 1384, 340, 9, dark)

	-- Quinas entre teto e paredes
	line(0, 0, 425, 270, 7, rgb(28, 29, 30), 0.3)
	line(1453, 0, 1004, 270, 7, rgb(28, 29, 30), 0.3)

	-- Pórticos do corredor, do mais próximo ao mais distante
	local portals = {
		-- esquerda, topo, direita, base, espessura, cinza
		{ 406, 250, 1004, 695, 34, 166 },
		{ 576, 447, 863, 680, 18, 170 },
		{ 628, 515, 821, 670, 12, 165 },
		{ 653, 549, 796, 664, 9, 172 },
		{ 668, 569, 779, 660, 7, 178 },
		{ 678, 580, 769, 658, 5, 185 },
		{ 689, 592, 758, 655, 4, 192 },
		{ 696, 601, 751, 653, 3, 200 },
		{ 705, 612, 742, 651, 2, 208 },
	}
	for index, portal in ipairs(portals) do
		local left, top, right, bottom, thick, tone = table.unpack(portal)
		local shade = 54 + index * 9
		gradient(frame(left, top, right - left, bottom - top, rgb(0, 0, 0)), 90, {
			{ 0, rgb(shade - 4, shade - 3, shade) },
			{ 0.55, rgb(shade + 12, shade + 14, shade + 17) },
			{ 1, rgb(shade + 34, shade + 36, shade + 38) },
		})
		local concrete = rgb(tone, tone, tone - 3)
		gradient(frame(left, top, thick, bottom - top, concrete), 90, {
			{ 0, rgb(tone - 45, tone - 45, tone - 46) }, { 0.6, concrete }, { 1, concrete },
		})
		gradient(frame(right - thick, top, thick, bottom - top, concrete), 90, {
			{ 0, rgb(tone - 45, tone - 45, tone - 46) }, { 0.6, concrete }, { 1, concrete },
		})
		frame(left, top, right - left, thick, rgb(tone - 30, tone - 30, tone - 30))
	end

	-- Sombra do teto dentro do primeiro pórtico
	gradient(frame(440, 284, 530, 150, rgb(0, 0, 0)), 90, {
		{ 0, rgb(0, 0, 0), 0.55 }, { 1, rgb(0, 0, 0), 1 },
	})

	-- Janelinhas do fundo
	local function farWindow(x, y, w, h)
		gradient(frame(x, y, w, h, rgb(0, 0, 0)), 90, {
			{ 0, rgb(196, 202, 212) }, { 1, rgb(232, 232, 230) },
		})
		frame(x + w / 2 - 1.5, y, 3, h, rgb(105, 107, 110))
		frame(x, y + h * 0.33, w, 3, rgb(105, 107, 110))
		frame(x, y + h * 0.66, w, 3, rgb(105, 107, 110))
	end
	farWindow(503, 496, 34, 138)
	farWindow(898, 498, 32, 138)
	farWindow(605, 562, 13, 78)
	farWindow(834, 562, 13, 78)

	-- Brilho no fim do corredor
	local glow = {}
	for index = 1, 5 do
		local size = 30 + index * 34
		local halo = round(frame(723 - size / 2, 626 - size / 2, size, size, rgb(214, 224, 236), 0.86 + index * 0.02))
		glow[index] = { frame = halo, alpha = halo.BackgroundTransparency }
	end

	-- Raios de luz vindos da janela esquerda
	local rays = {}
	local function ray(x1, y1, x2, y2, thickness, alpha)
		local beam = line(x1, y1, x2, y2, thickness, rgb(255, 250, 235))
		gradient(beam, 90, {
			{ 0, rgb(255, 250, 235), 1 }, { 0.5, rgb(255, 250, 235), alpha }, { 1, rgb(255, 250, 235), 1 },
		})
		table.insert(rays, { frame = beam, phase = #rays * 1.9 })
	end
	ray(150, 290, 640, 560, 90, 0.84)
	ray(230, 420, 620, 660, 60, 0.82)
	ray(100, 500, 520, 720, 75, 0.86)

	-- Névoa junto ao chão
	local fog = {}
	for index = 1, 9 do
		local w, h = random:NextNumber(380, 640), random:NextNumber(70, 130)
		local y = random:NextNumber(600, 690) - h / 2
		local mist = round(frame(0, y, w, h, rgb(0, 0, 0)))
		gradient(mist, 90, {
			{ 0, rgb(190, 196, 204), 1 }, { 0.5, rgb(190, 196, 204), 0.86 }, { 1, rgb(190, 196, 204), 1 },
		})
		table.insert(fog, {
			frame = mist,
			x = (index - 1) / 9 * (SCENE_WIDTH + w),
			y = y,
			width = w,
			speed = random:NextNumber(6, 16) * (index % 2 == 0 and -1 or 1),
		})
	end

	-- Chão
	gradient(frame(0, 660, 1453, 423, rgb(0, 0, 0)), 90, {
		{ 0, rgb(70, 92, 50), 1 }, { 0.08, rgb(38, 55, 23) },
		{ 0.4, rgb(16, 26, 11) }, { 1, rgb(5, 9, 5) },
	})

	-- Grama em fileiras, do fundo para a frente; cada folha escurece na base e afina na ponta.
	local blades = {}
	local function row(baseY, count, minLength, maxLength, width, color, spread)
		for index = 1, count do
			local x = (index - 1 + random:NextNumber(0, 1)) / count * SCENE_WIDTH
			local y = baseY + random:NextNumber(-spread, spread)
			-- manchas de sol perto das janelas
			local light = math.max(0, 1 - math.abs(x - 340) / 270, 1 - math.abs(x - 1190) / 150)
			if baseY > 850 then
				light = light * 0.2
			end
			local tint = random:NextNumber(0.82, 1.18)
			local function shade(scale, boost)
				return rgb(
					math.min(255, math.floor(color[1] * tint * scale + light * 70 * boost)),
					math.min(255, math.floor(color[2] * tint * scale + light * 96 * boost)),
					math.min(255, math.floor(color[3] * tint * scale + light * 20 * boost)))
			end
			local blade = frame(0, 0, width, 0, rgb(0, 0, 0))
			blade.AnchorPoint = Vector2.new(0.5, 0.5)
			gradient(blade, 90, {
				{ 0, shade(1.35, 1.1), 0.75 }, { 0.3, shade(1.1, 0.8), 0.05 }, { 1, shade(0.6, 0.15), 0 },
			})
			table.insert(blades, {
				frame = blade,
				x = x,
				y = y,
				length = random:NextNumber(minLength, maxLength),
				width = width,
				lean = random:NextNumber(-30, 30),
				phase = x * 0.012 + random:NextNumber(0, 1.5),
				sway = random:NextNumber(3, 7),
			})
		end
	end
	row(692, 100, 16, 36, 4, { 48, 68, 30 }, 12)
	row(745, 100, 32, 72, 4, { 40, 60, 24 }, 24)
	row(830, 90, 55, 120, 5, { 30, 47, 19 }, 36)
	row(950, 80, 90, 180, 7, { 23, 37, 15 }, 50)
	row(1100, 60, 140, 280, 10, { 15, 26, 11 }, 30)

	-- Partículas de poeira boiando na luz
	local motes = {}
	for index = 1, 55 do
		local size = random:NextNumber(3, 8)
		local dot = round(frame(0, 0, size, size, rgb(255, 246, 220), 0.5))
		table.insert(motes, {
			frame = dot,
			x = random:NextNumber(0, SCENE_WIDTH),
			y = random:NextNumber(180, 900),
			driftX = random:NextNumber(4, 18),
			driftY = random:NextNumber(-12, -3),
			phase = random:NextNumber(0, math.pi * 2),
		})
	end

	-- Escurecimento nas bordas
	gradient(frame(0, 0, 1453, 230, rgb(0, 0, 0)), 90, {
		{ 0, rgb(0, 0, 0), 0.45 }, { 1, rgb(0, 0, 0), 1 },
	})
	gradient(frame(0, 0, 260, 1083, rgb(0, 0, 0)), 0, {
		{ 0, rgb(0, 0, 0), 0.6 }, { 1, rgb(0, 0, 0), 1 },
	})
	gradient(frame(1193, 0, 260, 1083, rgb(0, 0, 0)), 0, {
		{ 0, rgb(0, 0, 0), 1 }, { 1, rgb(0, 0, 0), 0.6 },
	})
	gradient(frame(0, 860, 1453, 223, rgb(0, 0, 0)), 90, {
		{ 0, rgb(0, 0, 0), 1 }, { 1, rgb(0, 0, 0), 0.35 },
	})

	local half = 0
	local function swayBlade(blade, time)
		local angle = blade.lean + math.sin(time * 1.6 + blade.phase) * blade.sway
		local x, y = bladeCenter(blade.x * sx, blade.y * sy, blade.length * sy, angle)
		blade.frame.Position = UDim2.fromOffset(x, y)
		blade.frame.Size = UDim2.fromOffset(math.max(1, blade.width * sx), blade.length * sy)
		blade.frame.Rotation = angle
	end
	for _, blade in ipairs(blades) do
		swayBlade(blade, 0)
	end

	local function update(time)
		for _, cloud in ipairs(clouds) do
			local x = (cloud.x + time * cloud.speed) % cloud.span - 130
			cloud.frame.Position = UDim2.fromOffset(x * sx, cloud.y * sy)
		end
		for _, mist in ipairs(fog) do
			local x = (mist.x + time * mist.speed) % (SCENE_WIDTH + mist.width) - mist.width
			mist.frame.Position = UDim2.fromOffset(x * sx, mist.y * sy)
		end
		for _, beam in ipairs(rays) do
			beam.frame.BackgroundTransparency = 0.15 + 0.15 * math.sin(time * 0.6 + beam.phase)
		end
		for index, halo in ipairs(glow) do
			halo.frame.BackgroundTransparency = halo.alpha + 0.02 * math.sin(time * 0.9 + index)
		end
		-- metade das folhas por passo, para aliviar o custo
		half = 1 - half
		for index = 1 + half, #blades, 2 do
			swayBlade(blades[index], time)
		end
		for _, mote in ipairs(motes) do
			local x = (mote.x + time * mote.driftX + math.sin(time * 0.8 + mote.phase) * 14) % SCENE_WIDTH
			local y = 180 + (mote.y - 180 + time * mote.driftY) % 720
			mote.frame.Position = UDim2.fromOffset(x * sx, y * sy)
			mote.frame.BackgroundTransparency = 0.6 + 0.35 * math.sin(time * 1.3 + mote.phase)
		end
	end
	update(0)

	root.Parent = parent
	return root, update
end

----------------------------------------------------------------------
-- Janela
----------------------------------------------------------------------

function CoyameUI:CreateWindow(options)
	options = options or {}
	for key, value in DEFAULT_THEME do
		Theme[key] = value
	end
	fontName = "Josefin Sans"
	local window = setmetatable({
		Flags = {},
		Tabs = {},
		_connections = {},
		_keybinds = {},
		_drag = nil,
		_listening = nil,
		_query = "",
		_notifyToken = 0,
		_minimized = false,
		_visible = true,
		_destroyed = false,
		_memory = {},
		_bindings = {},
		_notifications = true,
		Language = STRINGS[options.Language] and options.Language or "Português",
		_profile = "padrao.txt",
		_autoSave = false,
		_saveToken = 0,
		_loading = false,
		_storage = options.Storage or fileStorage(),
		ToggleKey = options.ToggleKey or Enum.KeyCode.RightShift,
		AnimationSpeed = 1,
	}, CoyameUI)

	local parent = options.Parent or Players.LocalPlayer:WaitForChild("PlayerGui")
	local previous = parent:FindFirstChild("CoyameUI")
	if previous then
		previous:Destroy()
	end

	window.Gui = create("ScreenGui", {
		Name = "CoyameUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 100,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = parent,
	})

	window:_connect(window.Gui.Destroying, function()
		window:Destroy()
	end)

	window.Scale = create("UIScale", { Scale = 0.85 })
	window.Root = create("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(WINDOW_WIDTH, WINDOW_HEIGHT),
		BackgroundColor3 = "@Base",
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		Parent = window.Gui,
	}, { corner(10), window.Scale })

	local updateScene
	window.Scene, updateScene = buildScene(window.Root)
	window.Scene.ZIndex = -2

	local sceneTime, sceneDelta = 0, 0
	window:_connect(RunService.RenderStepped, function(delta)
		if not window._visible or window._minimized then
			return
		end
		sceneDelta += delta
		if sceneDelta >= SCENE_STEP then
			sceneTime += math.min(sceneDelta, 0.1) * window.AnimationSpeed
			sceneDelta = 0
			updateScene(sceneTime)
		end
	end)

	window.Background = create("ImageLabel", {
		ZIndex = -1,
		Size = UDim2.fromOffset(WINDOW_WIDTH, WINDOW_HEIGHT),
		BackgroundTransparency = 1,
		Image = options.Background or CoyameUI.DefaultBackground,
		ScaleType = Enum.ScaleType.Crop,
		Parent = window.Root,
	}, { corner(10) })

	local header = create("Frame", {
		Size = UDim2.new(1, 0, 0, HEADER_HEIGHT),
		BackgroundTransparency = 1,
		Active = true,
		Parent = window.Root,
	})
	label({
		Position = UDim2.fromOffset(11, 9),
		Size = UDim2.new(1, -110, 0, 32),
		Text = options.Title or "CoyameUI",
		TextSize = 21,
		Parent = header,
	})

	local function headerButton(text, x, callback)
		local item = button({
			Position = UDim2.new(1, x, 0, 8),
			Size = UDim2.fromOffset(28, 28),
			BackgroundTransparency = 1,
			Text = text,
			TextSize = 26,
			Parent = header,
		})
		window:_hover(item, { BackgroundTransparency = 1 }, { BackgroundTransparency = 0.6 })
		window:_connect(item.Activated, callback)
	end
	headerButton("−", -68, function()
		window:SetMinimized(not window._minimized)
	end)
	headerButton("×", -38, function()
		window:Destroy()
	end)

	local body = create("Frame", {
		Position = UDim2.fromOffset(0, HEADER_HEIGHT),
		Size = UDim2.fromOffset(WINDOW_WIDTH, WINDOW_HEIGHT - HEADER_HEIGHT),
		BackgroundTransparency = 1,
		Parent = window.Root,
	})
	window.Body = body

	local sidebar = create("Frame", {
		Position = UDim2.fromOffset(7, 0),
		Size = UDim2.fromOffset(147, 429),
		BackgroundColor3 = "@Panel",
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		Parent = body,
	}, { corner(8) })

	window.TabList = create("ScrollingFrame", {
		Position = UDim2.fromOffset(7, 12),
		Size = UDim2.fromOffset(133, 368),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = sidebar,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	label({
		Position = UDim2.fromOffset(6, 390),
		Size = UDim2.fromOffset(30, 31),
		Text = "🔎",
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = sidebar,
	})

	window.Search = create("TextBox", {
		Position = UDim2.fromOffset(38, 390),
		Size = UDim2.fromOffset(96, 31),
		BackgroundColor3 = Theme.Field,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		FontFace = "@Bold",
		TextSize = 15,
		TextColor3 = "@Text",
		PlaceholderColor3 = Color3.fromRGB(8, 14, 14),
		Text = "",
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		Parent = sidebar,
	}, { corner(8) })
	window:_connect(window.Search:GetPropertyChangedSignal("Text"), function()
		window._query = string.lower(window.Search.Text)
		window:_applySearch()
	end)

	window:_bind(function()
		window.Search.PlaceholderText = window:_t("search")
	end)

	window.Content = create("Frame", {
		Position = UDim2.fromOffset(164, 0),
		Size = UDim2.fromOffset(469, 429),
		BackgroundColor3 = "@Panel",
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = body,
	}, { corner(8) })

	-- Notificação única: uma nova substitui a anterior, nunca empilha.
	window.Toast = create("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 320, 1, -20),
		Size = UDim2.fromOffset(290, 76),
		BackgroundColor3 = "@Base",
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 10,
		Parent = window.Gui,
	}, { corner(8), create("UIStroke", { Color = "@Accent", Thickness = 1 }) })
	window.ToastTitle = label({
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -24, 0, 20),
		Parent = window.Toast,
	})
	window.ToastContent = label({
		Position = UDim2.fromOffset(12, 30),
		Size = UDim2.new(1, -24, 0, 38),
		FontFace = "@Regular",
		TextColor3 = "@SubText",
		TextSize = 14,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = window.Toast,
	})

	-- Arrastar pela barra de título
	window:_connect(header.InputBegan, function(input)
		if not isPointer(input) then
			return
		end
		local start, origin = input.Position, window.Root.Position
		window._restingPosition = nil
		window:_startDrag(input, function(position)
			local delta = position - start
			window.Root.Position = UDim2.new(
				origin.X.Scale, origin.X.Offset + delta.X,
				origin.Y.Scale, origin.Y.Offset + delta.Y
			)
		end)
	end)

	window:_connect(UserInputService.InputChanged, function(input)
		local drag = window._drag
		if not drag then
			return
		end
		local mouse = drag.input.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement
		if mouse or input == drag.input then
			drag.move(input.Position)
		end
	end)
	window:_connect(UserInputService.InputEnded, function(input)
		local drag = window._drag
		if drag and (input == drag.input or (isPointer(input) and input.UserInputType == drag.input.UserInputType)) then
			window._drag = nil
		end
	end)
	window:_connect(UserInputService.WindowFocusReleased, function()
		window._drag = nil
	end)

	window:_connect(UserInputService.InputBegan, function(input, processed)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		local listening = window._listening
		if listening then
			window._listening = nil
			listening(input.KeyCode)
			return
		end
		if processed then
			return
		end
		if input.KeyCode == window.ToggleKey then
			window:Toggle()
			return
		end
		for _, element in window._keybinds do
			if element.Value == input.KeyCode and element.OnPress then
				task.spawn(element.OnPress, element.Value)
			end
		end
	end)

	local camera = workspace.CurrentCamera
	if camera then
		window:_connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
			window:_fit()
		end)
	end
	tween(window.Scale, 0.45, { Scale = window:_targetScale() }, Enum.EasingStyle.Back)

	-- Settings e Config são obrigatórias em toda janela.
	window:CreateSettingsTab()
	window:CreateConfigTab()

	return window
end

function CoyameUI:_t(key)
	return STRINGS[self.Language][key]
end

-- Guarda como redesenhar um texto quando o idioma muda.
function CoyameUI:_bind(update)
	table.insert(self._bindings, update)
	update()
end

function CoyameUI:SetLanguage(language)
	if not STRINGS[language] then
		return false
	end
	self.Language = language
	for _, update in self._bindings do
		update()
	end
	self:_applySearch()
	return true
end

function CoyameUI:SetNotifications(enabled)
	self._notifications = enabled == true
	if not self._notifications then
		self._notifyToken += 1
		self.Toast.Visible = false
	end
end

function CoyameUI:_connect(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(self._connections, connection)
	return connection
end

function CoyameUI:_tween(instance, duration, goal)
	local resolved = {}
	for property, value in goal do
		if THEMED[property] then
			local themed = type(value) == "string"
			local themeKey = themed and string.sub(value, 2) or nil
			instance:SetAttribute("Theme_" .. property, themeKey)
			resolved[property] = themed and resolve(themeKey) or value
		else
			resolved[property] = value
		end
	end
	return tween(instance, duration / self.AnimationSpeed, resolved)
end

function CoyameUI:_hover(instance, normal, over)
	self:_connect(instance.MouseEnter, function()
		self:_tween(instance, 0.2, over)
	end)
	self:_connect(instance.MouseLeave, function()
		self:_tween(instance, 0.25, normal)
	end)
end

function CoyameUI:_startDrag(input, move)
	self._drag = { input = input, move = move }
end

function CoyameUI:_targetScale()
	local camera = workspace.CurrentCamera
	if not camera then
		return 1
	end
	local size = camera.ViewportSize
	if size.X <= 0 or size.Y <= 0 then
		return 1
	end
	return math.min(1, (size.X - 20) / WINDOW_WIDTH, (size.Y - 20) / WINDOW_HEIGHT)
end

function CoyameUI:_fit()
	if self._visible then
		self.Scale.Scale = self:_targetScale()
	end
end

function CoyameUI:SetMinimized(minimized)
	if self._destroyed or minimized == self._minimized then
		return
	end
	self._minimized = minimized
	local height = minimized and 46 or WINDOW_HEIGHT
	local shift = (WINDOW_HEIGHT - 46) / 2 * self:_targetScale() * (minimized and -1 or 1)
	local position = self._restingPosition or self.Root.Position
	self._restingPosition = position + UDim2.fromOffset(0, shift)
	self:_tween(self.Root, 0.35, {
		Size = UDim2.fromOffset(WINDOW_WIDTH, height),
		Position = self._restingPosition,
	})
end

function CoyameUI:SetVisible(visible)
	if self._destroyed or visible == self._visible then
		return
	end
	self._visible = visible
	self._drag = nil
	if visible then
		self.Root.Visible = true
		self:_tween(self.Scale, 0.3, { Scale = self:_targetScale() })
	else
		local animation = self:_tween(self.Scale, 0.2, { Scale = 0 })
		animation.Completed:Once(function()
			if not self._visible and not self._destroyed then
				self.Root.Visible = false
			end
		end)
	end
end

function CoyameUI:Toggle()
	self:SetVisible(not self._visible)
end

function CoyameUI:Destroy()
	if self._destroyed then
		return
	end
	if self._autoSave then
		self:SaveConfig(self._profile)
	end
	self._destroyed = true
	self._drag, self._listening = nil, nil
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self.Toast.Visible = false
	tween(self.Scale, 0.2, { Scale = 0 })
	task.delay(0.22, function()
		self.Gui:Destroy()
	end)
end

function CoyameUI:Notify(options)
	if self._destroyed or not self._notifications then
		return
	end
	self._notifyToken += 1
	local token = self._notifyToken
	self.ToastTitle.Text = options.Title or "CoyameUI"
	self.ToastContent.Text = options.Content or ""
	self.Toast.Visible = true
	self.Toast.Position = UDim2.new(1, 320, 1, -20)
	self:_tween(self.Toast, 0.4, { Position = UDim2.new(1, -20, 1, -20) })
	task.delay(options.Duration or 3, function()
		if token ~= self._notifyToken or self._destroyed then
			return
		end
		local animation = self:_tween(self.Toast, 0.3, { Position = UDim2.new(1, 320, 1, -20) })
		animation.Completed:Once(function()
			if token == self._notifyToken then
				self.Toast.Visible = false
			end
		end)
	end)
end

----------------------------------------------------------------------
-- Abas
----------------------------------------------------------------------

local Tab = {}
Tab.__index = Tab

function CoyameUI:CreateTab(name)
	local tab = setmetatable({ Window = self, Name = name, _items = {} }, Tab)

	tab.Button = button({
		Size = UDim2.new(1, 0, 0, 31),
		Text = name,
		LayoutOrder = #self.Tabs + 1,
		Parent = self.TabList,
	})
	tab.Page = create("ScrollingFrame", {
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -16, 1, -16),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = "@AccentHover",
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = self.Content,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		create("UIPadding", { PaddingRight = UDim.new(0, 7) }),
	})

	self:_connect(tab.Button.MouseEnter, function()
		self:_tween(tab.Button, 0.2, { BackgroundColor3 = "@AccentHover" })
	end)
	self:_connect(tab.Button.MouseLeave, function()
		self:_tween(tab.Button, 0.25, { BackgroundColor3 = "@Accent" })
	end)
	self:_connect(tab.Button.Activated, function()
		self:SelectTab(tab)
	end)

	table.insert(self.Tabs, tab)
	-- Como na imagem, a janela abre com o conteúdo vazio até uma aba ser escolhida.
	return tab
end

function CoyameUI:SelectTab(tab)
	if self.Selected == tab then
		return
	end
	self.Selected = tab
	for _, other in self.Tabs do
		other.Page.Visible = other == tab
	end
	tab.Page.Position = UDim2.fromOffset(34, 8)
	self:_tween(tab.Page, 0.35, { Position = UDim2.fromOffset(8, 8) })
	self:_applySearch()
end

function CoyameUI:_applySearch()
	local tab = self.Selected
	if not tab then
		return
	end
	local query = self._query
	local section, sectionMatches = nil, false
	local shownInSection = {}
	for _, item in tab._items do
		if item.IsSection then
			section = item
			sectionMatches = string.find(string.lower(item.Name), query, 1, true) ~= nil
		else
			local matches = query == "" or sectionMatches
				or string.find(string.lower(item.Name), query, 1, true) ~= nil
			item.Frame.Visible = item.UserVisible and matches
			if section and item.Frame.Visible then
				shownInSection[section] = true
			end
		end
	end
	for _, item in tab._items do
		if item.IsSection then
			item.Frame.Visible = item.UserVisible and (query == "" or shownInSection[item] == true)
		end
	end
end

----------------------------------------------------------------------
-- Elementos
----------------------------------------------------------------------

local Element = {}
Element.__index = Element

function Element:Get()
	return self.Value
end

function Element:SetVisible(visible)
	self.UserVisible = visible
	self.Frame.Visible = visible
	self.Window:_applySearch()
end

function Element:Destroy()
	self.Frame:Destroy()
	local bound = table.find(self.Window._keybinds, self)
	if bound then
		table.remove(self.Window._keybinds, bound)
	end
	local index = table.find(self.Tab._items, self)
	if index then
		table.remove(self.Tab._items, index)
	end
	if self.Flag and self.Window.Flags[self.Flag] == self then
		self.Window.Flags[self.Flag] = nil
	end
end

function Tab:_element(kind, options, height)
	local window = self.Window
	local element = setmetatable({
		Type = kind,
		Name = options.Name or kind,
		Tab = self,
		Window = window,
		UserVisible = true,
		Callback = options.Callback,
		Flag = options.Flag,
	}, Element)
	element.Frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = Theme.Element,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = #self._items + 1,
		Parent = self.Page,
	}, { corner(8) })
	table.insert(self._items, element)
	if element.Flag then
		assert(window.Flags[element.Flag] == nil, "CoyameUI: Flag repetida: " .. element.Flag)
		window.Flags[element.Flag] = element
	end
	return element
end

local function title(element, rightSpace)
	element.TitleLabel = label({
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -(rightSpace + 20), 0, 36),
		Text = element.Name,
		Parent = element.Frame,
	})
	return element.TitleLabel
end

local function localize(element, key)
	local window = element.Window
	window:_bind(function()
		element.Name = window:_t(key)
		element.TitleLabel.Text = element.Name
	end)
	return element
end

local function fire(element, silent)
	if not silent and element.Flag then
		element.Window:_markDirty()
	end
	if not silent and element.Callback then
		task.spawn(element.Callback, element.Value)
	end
end

function Tab:AddSection(name)
	local element = self:_element("Section", { Name = name }, 24)
	element.IsSection = true
	element.Frame.BackgroundTransparency = 1
	element.TitleLabel = label({
		Position = UDim2.fromOffset(4, 0),
		Size = UDim2.new(1, -8, 1, 0),
		Text = name,
		TextColor3 = "@SubText",
		Parent = element.Frame,
	})
	self.Window:_applySearch()
	return element
end

function Tab:AddLabel(text)
	local element = self:_element("Label", { Name = text }, 36)
	local textLabel = title(element, 0)
	function element:Set(value)
		self.Name = value
		textLabel.Text = value
		self.Window:_applySearch()
	end
	self.Window:_applySearch()
	return element
end

function Tab:AddParagraph(options)
	local element = self:_element("Paragraph", options, 36)
	element.Frame.AutomaticSize = Enum.AutomaticSize.Y
	element.Frame.Size = UDim2.new(1, 0, 0, 0)
	title(element, 0)
	local content = label({
		Position = UDim2.fromOffset(12, 32),
		Size = UDim2.new(1, -24, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		FontFace = "@Regular",
		TextColor3 = "@SubText",
		TextSize = 14,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.None,
		Text = options.Content or "",
		Parent = element.Frame,
	})
	create("UIPadding", { PaddingBottom = UDim.new(0, 10), Parent = element.Frame })
	function element:Set(value)
		content.Text = value
	end
	self.Window:_applySearch()
	return element
end

function Tab:AddDivider()
	local element = self:_element("Divider", { Name = "" }, 1)
	element.Frame.BackgroundColor3 = Theme.SubText
	element.Frame.BackgroundTransparency = 0.7
	self.Window:_applySearch()
	return element
end

function Tab:AddButton(options)
	local window = self.Window
	local element = self:_element("Button", options, 36)
	local hit = button({
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = element.Frame,
	})
	title(element, 0)
	window:_hover(element.Frame, { BackgroundColor3 = Theme.Element }, { BackgroundColor3 = Theme.ElementHover })
	window:_connect(hit.Activated, function()
		element.Frame.BackgroundColor3 = Theme.Accent
		window:_tween(element.Frame, 0.4, { BackgroundColor3 = Theme.Element })
		if element.Callback then
			task.spawn(element.Callback)
		end
	end)
	window:_applySearch()
	return element
end

function Tab:AddToggle(options)
	local window = self.Window
	local element = self:_element("Toggle", options, 36)
	title(element, 50)
	local track = button({
		Position = UDim2.new(1, -52, 0, 8),
		Size = UDim2.fromOffset(40, 20),
		BackgroundColor3 = Theme.Field,
		Parent = element.Frame,
	}, 10)
	local knob = create("Frame", {
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = "@Text",
		BorderSizePixel = 0,
		Parent = track,
	}, { corner(8) })

	function element:Set(value, silent)
		self.Value = value == true
		window:_tween(knob, 0.25, { Position = UDim2.fromOffset(self.Value and 22 or 2, 2) })
		window:_tween(track, 0.25, { BackgroundColor3 = self.Value and "@AccentHover" or Theme.Field })
		fire(self, silent)
	end
	window:_connect(track.Activated, function()
		element:Set(not element.Value)
	end)
	element:Set(options.Default, true)
	window:_applySearch()
	return element
end

function Tab:AddSlider(options)
	local window = self.Window
	local minimum, maximum = options.Min or 0, options.Max or 100
	local increment = options.Increment or 1
	assert(maximum > minimum and increment > 0, "CoyameUI: Slider exige Max > Min e Increment > 0")
	local element = self:_element("Slider", options, 52)
	title(element, 70)
	local valueLabel = label({
		Position = UDim2.new(1, -82, 0, 0),
		Size = UDim2.fromOffset(70, 36),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = "@SubText",
		Parent = element.Frame,
	})
	local bar = button({
		Position = UDim2.fromOffset(12, 36),
		Size = UDim2.new(1, -24, 0, 8),
		BackgroundColor3 = Theme.Field,
		Parent = element.Frame,
	}, 4)
	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = "@AccentHover",
		BorderSizePixel = 0,
		Parent = bar,
	}, { corner(4) })

	function element:Set(value, silent)
		if not isFiniteNumber(value) then
			return
		end
		local snapped = snap(value, minimum, maximum, increment)
		local changed = snapped ~= self.Value
		self.Value = snapped
		valueLabel.Text = tostring(snapped) .. (options.Suffix or "")
		window:_tween(fill, 0.12, { Size = UDim2.fromScale((snapped - minimum) / (maximum - minimum), 1) })
		if changed then
			fire(self, silent)
		end
	end
	window:_connect(bar.InputBegan, function(input)
		if not isPointer(input) then
			return
		end
		local function move(position)
			local width = bar.AbsoluteSize.X
			if width > 0 then
				local alpha = math.clamp((position.X - bar.AbsolutePosition.X) / width, 0, 1)
				element:Set(minimum + alpha * (maximum - minimum))
			end
		end
		window:_startDrag(input, move)
		move(input.Position)
	end)
	element:Set(options.Default or minimum, true)
	window:_applySearch()
	return element
end

function Tab:AddInput(options)
	local window = self.Window
	local element = self:_element("Input", options, 36)
	title(element, 160)
	local box = create("TextBox", {
		Position = UDim2.new(1, -162, 0, 5),
		Size = UDim2.fromOffset(150, 26),
		BackgroundColor3 = Theme.Field,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		FontFace = "@Regular",
		TextSize = 14,
		TextColor3 = "@Text",
		PlaceholderText = options.Placeholder or "",
		Text = "",
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		Parent = element.Frame,
	}, { corner(6) })
	element.Box = box

	function element:Set(value, silent)
		self.Value = tostring(value)
		box.Text = self.Value
		fire(self, silent)
	end
	window:_connect(box.FocusLost, function()
		element:Set(box.Text)
	end)
	element:Set(options.Default or "", true)
	window:_applySearch()
	return element
end

function Tab:AddDropdown(options)
	local window = self.Window
	local multi = options.Multi == true
	local element = self:_element("Dropdown", options, 36)
	element.Multi = multi
	title(element, 180)
	local head = button({
		Position = UDim2.new(1, -182, 0, 5),
		Size = UDim2.fromOffset(170, 26),
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = element.Frame,
	}, 6)
	local list = create("ScrollingFrame", {
		Position = UDim2.fromOffset(12, 40),
		Size = UDim2.new(1, -24, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = element.Frame,
	}, { create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })

	local values, rows, open = {}, {}, false

	local function selected(value)
		if multi then
			return table.find(element.Value, value) ~= nil
		end
		return element.Value == value
	end
	local function refresh()
		local text
		if multi then
			text = table.concat(element.Value, ", ")
		else
			text = element.Value or ""
		end
		head.Text = (text == "" and window:_t("select") or text) .. (open and "  ▲" or "  ▼")
		for value, row in rows do
			window:_tween(row, 0.2, { BackgroundColor3 = selected(value) and "@AccentHover" or Theme.Field })
		end
	end
	local function setOpen(state)
		open = state
		local listHeight = math.min(#values * 30, 150)
		list.Size = UDim2.new(1, -24, 0, listHeight)
		window:_tween(element.Frame, 0.3, { Size = UDim2.new(1, 0, 0, open and listHeight + 46 or 36) })
		refresh()
	end

	-- Só aceita valores que existem na lista.
	function element:Set(value, silent)
		if multi then
			local result = {}
			if type(value) == "table" then
				for _, option in values do
					if table.find(value, option) then
						table.insert(result, option)
					end
				end
			end
			self.Value = result
		else
			self.Value = table.find(values, value) and value or nil
		end
		refresh()
		fire(self, silent)
	end

	local rowConnections = {}
	function element:SetOptions(newValues)
		for _, connection in rowConnections do
			connection:Disconnect()
		end
		table.clear(rowConnections)
		for _, row in rows do
			row:Destroy()
		end
		rows, values = {}, table.clone(newValues)
		for index, value in values do
			local row = button({
				Size = UDim2.new(1, -6, 0, 26),
				BackgroundColor3 = Theme.Field,
				BackgroundTransparency = 0.25,
				Text = value,
				TextSize = 14,
				LayoutOrder = index,
				Parent = list,
			}, 6)
			rows[value] = row
			table.insert(rowConnections, window:_connect(row.Activated, function()
				if multi then
					local result = table.clone(element.Value)
					local at = table.find(result, value)
					if at then
						table.remove(result, at)
					else
						table.insert(result, value)
					end
					element:Set(result)
				else
					element:Set(value)
					setOpen(false)
				end
			end))
		end
		self:Set(self.Value, true)
		setOpen(open)
	end

	window:_connect(head.Activated, function()
		setOpen(not open)
	end)
	element.Value = multi and {} or nil
	window:_bind(refresh)
	element:SetOptions(options.Options or {})
	element:Set(options.Default, true)
	window:_applySearch()
	return element
end

function Tab:AddCopyField(options)
	local window = self.Window
	local element = self:_element("CopyField", options, 36)
	title(element, 300)
	local box = create("TextBox", {
		Position = UDim2.new(0, 110, 0, 5),
		Size = UDim2.new(1, -196, 0, 26),
		BackgroundColor3 = Theme.Field,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		FontFace = "@Regular",
		TextSize = 12,
		TextColor3 = "@Text",
		Text = "",
		TextEditable = false,
		ClearTextOnFocus = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = element.Frame,
	}, { corner(6) })
	local copy = button({
		Position = UDim2.new(1, -78, 0, 5),
		Size = UDim2.fromOffset(68, 26),
		TextSize = 13,
		Parent = element.Frame,
	}, 6)

	window:_bind(function()
		copy.Text = window:_t("copy")
	end)
	function element:Set(value)
		self.Value = tostring(value)
		box.Text = self.Value
	end
	window:_connect(copy.Activated, function()
		if type(setclipboard) == "function" and pcall(setclipboard, element.Value) then
			window:Notify({ Title = element.Name, Content = window:_t("copied") })
		else
			box:CaptureFocus()
			box.SelectionStart = 1
			box.CursorPosition = #box.Text + 1
			window:Notify({ Title = element.Name, Content = window:_t("presscopy") })
		end
	end)
	element:Set(options.Value or "")
	window:_applySearch()
	return element
end

function Tab:AddKeybind(options)
	local window = self.Window
	local element = self:_element("Keybind", options, 36)
	element.OnPress = options.Callback
	element.Callback = options.Changed
	title(element, 110)
	table.insert(window._keybinds, element)
	local key = button({
		Position = UDim2.new(1, -112, 0, 5),
		Size = UDim2.fromOffset(100, 26),
		TextSize = 14,
		Parent = element.Frame,
	}, 6)

	function element:Set(value, silent)
		self.Value = value
		key.Text = value and value.Name or window:_t("none")
		fire(self, silent)
	end
	window:_connect(key.Activated, function()
		key.Text = "..."
		window._listening = function(code)
			if code == Enum.KeyCode.Escape then
				element:Set(element.Value, true)
			elseif code == Enum.KeyCode.Backspace then
				element:Set(nil)
			else
				element:Set(code)
			end
		end
	end)
	element:Set(options.Default, true)
	window:_bind(function()
		element:Set(element.Value, true)
	end)
	window:_applySearch()
	return element
end

function Tab:AddColorPicker(options)
	local window = self.Window
	local element = self:_element("ColorPicker", options, 36)
	title(element, 50)
	local preview = button({
		Position = UDim2.new(1, -52, 0, 8),
		Size = UDim2.fromOffset(40, 20),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = element.Frame,
	}, 6)
	local square = button({
		Position = UDim2.fromOffset(12, 42),
		Size = UDim2.new(1, -24, 0, 100),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = element.Frame,
	}, 6)
	create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = square,
	}, { corner(6), create("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
	create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		Parent = square,
	}, { corner(6), create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })
	local cursor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = square,
	}, { corner(5), create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }) })

	local keypoints = {}
	for index = 0, 6 do
		table.insert(keypoints, ColorSequenceKeypoint.new(index / 6, Color3.fromHSV((index % 6) / 6, 1, 1)))
	end
	local hueBar = button({
		Position = UDim2.fromOffset(12, 150),
		Size = UDim2.new(1, -24, 0, 12),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = element.Frame,
	}, 6)
	create("UIGradient", { Color = ColorSequence.new(keypoints), Parent = hueBar })
	local hueCursor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(4, 16),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = hueBar,
	}, { corner(2) })

	local hue, saturation, brightness, open = 0, 0, 1, false

	local function apply(silent)
		element.Value = Color3.fromHSV(hue, saturation, brightness)
		preview.BackgroundColor3 = element.Value
		square.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		cursor.Position = UDim2.fromScale(saturation, 1 - brightness)
		hueCursor.Position = UDim2.fromScale(hue, 0.5)
		fire(element, silent)
	end
	function element:Set(color, silent)
		hue, saturation, brightness = color:ToHSV()
		apply(silent)
	end
	local function track(target, update)
		window:_connect(target.InputBegan, function(input)
			if not isPointer(input) then
				return
			end
			local function move(position)
				local size = target.AbsoluteSize
				if size.X > 0 and size.Y > 0 then
					update(
						math.clamp((position.X - target.AbsolutePosition.X) / size.X, 0, 1),
						math.clamp((position.Y - target.AbsolutePosition.Y) / size.Y, 0, 1)
					)
					apply(false)
				end
			end
			window:_startDrag(input, move)
			move(input.Position)
		end)
	end
	track(square, function(x, y)
		saturation, brightness = x, 1 - y
	end)
	track(hueBar, function(x)
		hue = x
	end)
	window:_connect(preview.Activated, function()
		open = not open
		window:_tween(element.Frame, 0.3, { Size = UDim2.new(1, 0, 0, open and 174 or 36) })
	end)
	element:Set(options.Default or Color3.new(1, 1, 1), true)
	window:_applySearch()
	return element
end

----------------------------------------------------------------------
-- Configurações salvas
----------------------------------------------------------------------

function CoyameUI:ExportConfig()
	local data = {}
	for flag, element in self.Flags do
		local value = element.Value
		if element.Type == "ColorPicker" then
			value = { value.R, value.G, value.B }
		elseif element.Type == "Keybind" then
			value = value and value.Name or false
		elseif value == nil then
			value = false
		end
		data[flag] = value
	end
	return HttpService:JSONEncode(data)
end

function CoyameUI:ImportConfig(json)
	local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
	if not ok or type(data) ~= "table" then
		return false, self:_t("failed")
	end
	for flag, value in data do
		local element = self.Flags[flag]
		if not element then
			continue
		end
		local kind = element.Type
		if kind == "Toggle" and type(value) == "boolean" then
			element:Set(value)
		elseif kind == "Slider" and isFiniteNumber(value) then
			element:Set(value)
		elseif kind == "Input" and type(value) == "string" then
			element:Set(value)
		elseif kind == "Dropdown" then
			element:Set(value)
		elseif kind == "ColorPicker" and type(value) == "table"
			and isFiniteNumber(value[1]) and isFiniteNumber(value[2]) and isFiniteNumber(value[3]) then
			element:Set(Color3.new(
				math.clamp(value[1], 0, 1), math.clamp(value[2], 0, 1), math.clamp(value[3], 0, 1)
			))
		elseif kind == "Keybind" then
			if value == false then
				element:Set(nil)
			elseif type(value) == "string" then
				local found, code = pcall(function()
					return Enum.KeyCode[value]
				end)
				if found and code then
					element:Set(code)
				end
			end
		end
	end
	return true
end

-- Storage: { Save(nome, texto) -> ok, erro; Load(nome) -> texto ou nil; List() -> nomes (opcional) }
function CoyameUI:_read(name)
	if not self._storage then
		return self._memory[name]
	end
	local ran, result = pcall(self._storage.Load, name)
	return ran and result or nil
end

function CoyameUI:_write(name, content)
	if not self._storage then
		self._memory[name] = content
		return true
	end
	local ran, ok, message = pcall(self._storage.Save, name, content)
	if not ran then
		return false, tostring(ok)
	end
	return ok == true, message
end

function CoyameUI:ListConfigs()
	local found = {}
	if not self._storage then
		for name in self._memory do
			table.insert(found, name)
		end
	elseif self._storage.List then
		local ran, names = pcall(self._storage.List)
		found = ran and names or {}
	end
	local result = {}
	for _, name in found do
		if normalizeName(name) == name then
			table.insert(result, name)
		end
	end
	table.sort(result)
	return result
end

function CoyameUI:_setProfile(file)
	self._profile = file
	if self._nameInput then
		self._nameInput:Set(file, true)
	end
	if self._autoSave then
		self:_saveState()
	end
end

function CoyameUI:SaveConfig(name)
	local file = normalizeName(name)
	if not file then
		return false, self:_t("invalid_name")
	end
	local ok, message = self:_write(file, self:ExportConfig())
	if ok then
		self:_setProfile(file)
	end
	return ok, message
end

function CoyameUI:CreateConfig(name)
	local file = normalizeName(name)
	if not file then
		return false, self:_t("invalid_name")
	end
	if self:_read(file) ~= nil then
		return false, self:_t("exists")
	end
	return self:SaveConfig(file)
end

-- O conteúdo é sempre JSON, inclusive em .lua; nada do arquivo é executado.
function CoyameUI:LoadConfig(name)
	local file = normalizeName(name)
	local content = file and self:_read(file)
	if type(content) ~= "string" then
		return false, self:_t("notfound")
	end
	self._loading = true
	local ran, ok, message = pcall(self.ImportConfig, self, content)
	self._loading = false
	if not ran then
		return false, tostring(ok)
	end
	if ok then
		self:_setProfile(file)
	end
	return ok, message
end

function CoyameUI:_saveState()
	self:_write(STATE_FILE, HttpService:JSONEncode({ auto = self._autoSave, profile = self._profile }))
end

function CoyameUI:_markDirty()
	if not self._autoSave or self._loading or self._destroyed then
		return
	end
	self._saveToken += 1
	local token = self._saveToken
	task.delay(1, function()
		if token == self._saveToken and self._autoSave and not self._destroyed then
			local ok, message = self:SaveConfig(self._profile)
			if not ok then
				self:Notify({ Title = self:_t("autosave"), Content = message or self:_t("failed") })
			end
		end
	end)
end

-- Chame depois de criar todos os seus elementos.
function CoyameUI:LoadAutoConfig()
	local content = self:_read(STATE_FILE)
	if type(content) ~= "string" then
		return false
	end
	local ran, state = pcall(HttpService.JSONDecode, HttpService, content)
	if not ran or type(state) ~= "table" or state.auto ~= true then
		return false
	end
	local ok, message = self:LoadConfig(state.profile)
	if ok then
		self._autoSaveToggle:Set(true, true)
		self._autoSave = true
	end
	return ok, message
end

----------------------------------------------------------------------
-- Abas obrigatórias
----------------------------------------------------------------------

function CoyameUI:_applyTheme()
	for _, instance in self.Gui:GetDescendants() do
		for attribute, key in instance:GetAttributes() do
			local property = string.match(attribute, "^Theme_(.+)$")
			if property then
				instance[property] = resolve(key)
			end
		end
	end
end

function CoyameUI:SetThemeColor(kind, color)
	local defaultKey = ({ Background = "Base", Button = "Accent", Text = "Text" })[kind]
	if not defaultKey then
		return
	end
	if color:ToHex() == DEFAULT_THEME[defaultKey]:ToHex() then
		local keys = ({
			Background = { "Base", "Panel" },
			Button = { "Accent", "AccentHover" },
			Text = { "Text", "SubText" },
		})[kind]
		for _, key in keys do
			Theme[key] = DEFAULT_THEME[key]
		end
	elseif kind == "Background" then
		Theme.Base, Theme.Panel = color, color
	elseif kind == "Button" then
		Theme.Accent = color
		Theme.AccentHover = color:Lerp(Color3.new(1, 1, 1), 0.15)
	elseif kind == "Text" then
		Theme.Text = color
		Theme.SubText = color:Lerp(Color3.new(0, 0, 0), 0.3)
	end
	self:_applyTheme()
end

function CoyameUI:SetFont(name)
	if FONTS[name] then
		fontName = name
		self:_applyTheme()
	end
end

function CoyameUI:SetBackground(id)
	if string.match(tostring(id), "^%s*$") then
		self.Background.Image = ""
		return true
	end
	local digits = string.match(tostring(id), "^%s*(%d+)%s*$")
		or string.match(tostring(id), "^%s*rbxassetid://(%d+)%s*$")
	if not digits then
		return false
	end
	self.Background.Image = "rbxassetid://" .. digits
	return true
end

function CoyameUI:CreateSettingsTab()
	if self._settingsTab then
		return self._settingsTab
	end
	local tab = self:CreateTab("Settings")
	self._settingsTab = tab
	self:_bind(function()
		tab.Button.Text = self:_t("settings")
	end)

	localize(tab:AddSection(""), "custom")
	local background = tab:AddColorPicker({
		Name = "",
		Flag = "coyame_color_background",
		Default = DEFAULT_THEME.Base,
		Callback = function(color)
			self:SetThemeColor("Background", color)
		end,
	})
	localize(background, "bgcolor")
	local buttons = tab:AddColorPicker({
		Name = "",
		Flag = "coyame_color_button",
		Default = DEFAULT_THEME.Accent,
		Callback = function(color)
			self:SetThemeColor("Button", color)
		end,
	})
	localize(buttons, "btncolor")
	local text = tab:AddColorPicker({
		Name = "",
		Flag = "coyame_color_text",
		Default = DEFAULT_THEME.Text,
		Callback = function(color)
			self:SetThemeColor("Text", color)
		end,
	})
	localize(text, "txtcolor")
	local font = tab:AddDropdown({
		Name = "",
		Flag = "coyame_font",
		Options = FONT_NAMES,
		Default = "Josefin Sans",
		Callback = function(name)
			self:SetFont(name)
		end,
	})
	localize(font, "font")
	local image
	image = tab:AddInput({
		Name = "",
		Flag = "coyame_image",
		Default = string.match(self.Background.Image, "%d+") or "",
		Callback = function(value)
			if not self:SetBackground(value) then
				self:Notify({ Title = self:_t("imageid"), Content = self:_t("invalid_id") })
			end
		end,
	})
	localize(image, "imageid")
	local transparency = tab:AddSlider({
		Name = "",
		Flag = "coyame_background",
		Min = 0,
		Max = 100,
		Default = 0,
		Suffix = "%",
		Callback = function(value)
			self.Background.ImageTransparency = value / 100
			self.Scene.GroupTransparency = value / 100
		end,
	})
	localize(transparency, "imagealpha")
	local defaultImage = image:Get()
	localize(tab:AddButton({
		Name = "",
		Callback = function()
			background:Set(DEFAULT_THEME.Base)
			buttons:Set(DEFAULT_THEME.Accent)
			text:Set(DEFAULT_THEME.Text)
			font:Set("Josefin Sans")
			image:Set(defaultImage)
			transparency:Set(0)
		end,
	}), "restore")

	localize(tab:AddSection(""), "interface")
	local language = tab:AddDropdown({
		Name = "",
		Flag = "coyame_language",
		Options = LANGUAGE_NAMES,
		Default = self.Language,
		Callback = function(value)
			if value then
				self:SetLanguage(value)
			end
		end,
	})
	localize(language, "language")
	localize(tab:AddToggle({
		Name = "",
		Flag = "coyame_notifications",
		Default = true,
		Callback = function(enabled)
			self:SetNotifications(enabled)
		end,
	}), "notifications")
	localize(tab:AddButton({
		Name = "",
		Callback = function()
			self:Notify({ Title = "CoyameUI", Content = self:_t("testmsg") })
		end,
	}), "testnotif")
	local menuKey
	menuKey = tab:AddKeybind({
		Name = "",
		Flag = "coyame_menu_key",
		Default = self.ToggleKey,
		Changed = function(code)
			if code then
				self.ToggleKey = code
			else
				menuKey:Set(self.ToggleKey, true)
			end
		end,
	})
	localize(menuKey, "menukey")
	localize(tab:AddSlider({
		Name = "",
		Flag = "coyame_speed",
		Min = 0.5,
		Max = 2,
		Increment = 0.1,
		Default = 1,
		Suffix = "x",
		Callback = function(value)
			self.AnimationSpeed = value
		end,
	}), "animspeed")
	return tab
end

function CoyameUI:CreateConfigTab()
	if self._configTab then
		return self._configTab
	end
	local tab = self:CreateTab("Config")
	self._configTab = tab
	self:_bind(function()
		tab.Button.Text = self:_t("config")
	end)
	local player = Players.LocalPlayer

	local function report(title, ok, message, success)
		self:Notify({ Title = title, Content = ok and success or (message or self:_t("failed")) })
	end

	localize(tab:AddSection(""), "info")
	tab:AddCopyField({ Name = "Job ID", Value = game.JobId ~= "" and game.JobId or "-" })
	tab:AddCopyField({ Name = "Place ID", Value = game.PlaceId })
	tab:AddCopyField({ Name = "Game ID", Value = game.GameId })
	local nickname = tab:AddLabel("")
	local version = tab:AddLabel("")
	self:_bind(function()
		nickname:Set(self:_t("nickname") .. ": " .. player.DisplayName .. " (@" .. player.Name .. ")")
		version:Set(self:_t("version") .. ": " .. CoyameUI.Version)
	end)
	local fps = tab:AddLabel("FPS: ...")
	local frames, elapsed = 0, 0
	self:_connect(RunService.RenderStepped, function(delta)
		frames += 1
		elapsed += delta
		if elapsed >= 0.5 then
			fps:Set("FPS: " .. math.floor(frames / elapsed + 0.5))
			frames, elapsed = 0, 0
		end
	end)

	localize(tab:AddSection(""), "configs")
	local name = localize(tab:AddInput({ Name = "", Default = "my_config.txt" }), "cfgname")
	self._nameInput = name
	local list
	local function refresh()
		list:SetOptions(self:ListConfigs())
	end
	localize(tab:AddButton({
		Name = "",
		Callback = function()
			local ok, message = self:CreateConfig(name:Get())
			refresh()
			report(self:_t("config"), ok, message, self:_t("created"))
		end,
	}), "create")
	localize(tab:AddButton({
		Name = "",
		Callback = function()
			local ok, message = self:SaveConfig(name:Get())
			refresh()
			report(self:_t("config"), ok, message, self:_t(self._storage and "saved" or "session_only"))
		end,
	}), "save")
	list = tab:AddDropdown({
		Name = "",
		Options = self:ListConfigs(),
		Callback = function(selected)
			if selected then
				name:Set(selected, true)
			end
		end,
	})
	localize(list, "saved_list")
	localize(tab:AddButton({
		Name = "",
		Callback = function()
			local ok, message = self:LoadConfig(name:Get())
			report(self:_t("config"), ok, message, self:_t("loaded"))
		end,
	}), "load")
	self._autoSaveToggle = tab:AddToggle({
		Name = "",
		Default = false,
		Callback = function(enabled)
			if enabled then
				local ok, message = self:SaveConfig(name:Get())
				if not ok then
					self._autoSaveToggle:Set(false, true)
					report(self:_t("autosave"), false, message)
					return
				end
				refresh()
			end
			self._autoSave = enabled
			self:_saveState()
		end,
	})

	localize(self._autoSaveToggle, "autosave")

	localize(tab:AddSection(""), "join_section")
	local place = localize(tab:AddInput({ Name = "", Default = tostring(game.PlaceId) }), "placeid")
	local job = localize(tab:AddInput({ Name = "" }), "jobid_dest")
	self:_bind(function()
		job.Box.PlaceholderText = self:_t("paste_job")
	end)
	self:_connect(TeleportService.TeleportInitFailed, function(who, _, message)
		if who == player then
			self:Notify({ Title = self:_t("join"), Content = message })
		end
	end)
	localize(tab:AddButton({
		Name = "",
		Callback = function()
			local placeId = tonumber(place:Get())
			local jobId = string.match(job:Get(), "^%s*([%x%-]+)%s*$")
			if not placeId or placeId <= 0 or placeId % 1 ~= 0 then
				report(self:_t("join"), false, self:_t("invalid_place"))
			elseif not jobId or #jobId ~= 36 then
				report(self:_t("join"), false, self:_t("invalid_job"))
			else
				local ok, message = pcall(
					TeleportService.TeleportToPlaceInstance, TeleportService, placeId, jobId, player
				)
				report(self:_t("join"), ok, tostring(message), self:_t("teleporting"))
			end
		end,
	}), "join")
	return tab
end

return CoyameUI