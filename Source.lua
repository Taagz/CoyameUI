-- Created BY: Nvrmorrow
-- Developer: WermdDevs
-- Developer2: LTRSD3

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local MarketplaceService = game:GetService("MarketplaceService")

local KimuyUI = {}
KimuyUI.__index = KimuyUI
KimuyUI.Version = "1.3.0"

KimuyUI.DefaultBackground = "rbxassetid://119746375758960"

local Theme = {
	Base = Color3.fromRGB(58, 58, 58),
	Panel = Color3.fromRGB(14, 14, 14),
	Accent = Color3.fromRGB(38, 38, 38),
	AccentHover = Color3.fromRGB(95, 95, 95),
	Element = Color3.fromRGB(30, 30, 30),
	ElementHover = Color3.fromRGB(50, 50, 50),
	Field = Color3.fromRGB(56, 56, 56),
	Text = Color3.fromRGB(245, 245, 245),
	SubText = Color3.fromRGB(175, 175, 175),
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
	"uisize",
	"notiftime",
	"delete",
	"confirm_delete",
	"deleted",
	"unload",
	"userid",
	"gamename",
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
	["Português"] = [=[Settings|Config|Buscar...|Personalização|Cor do fundo|Cor dos botões|Cor das letras|Fonte das letras|ID da imagem de fundo|Transparência da imagem|Restaurar aparência|Interface|Tecla do menu|Velocidade das animações|Idioma|Ativar notificações|Testar notificação|As notificações estão funcionando.|Informações|Nickname|Versão da UI|Copiar|Copiado.|Aperte Ctrl+C.|Configs|Nome do config|Criar config|Salvar config|Configs salvos|Carregar config|Salvar automático|Entrar em servidor|Place ID de destino|Job ID de destino|Cole o Job ID|Entrar no servidor|Teleportando...|Config criado.|Config salvo.|Config carregado.|Algo falhou.|Nome inválido: use .txt ou .lua|Esse arquivo já existe.|Config não encontrado.|ID inválido.|Place ID inválido.|Job ID inválido.|Selecionar|Nenhuma|Salvo só nesta sessão.|Tamanho do UI|Tempo das notificações|Deletar config|Clique de novo para deletar.|Config deletado.|Fechar UI (Unload)|ID do jogador|Nome do jogo]=],
	["English"] = [=[Settings|Config|Search...|Customization|Background color|Button color|Text color|Text font|Background image ID|Image transparency|Restore appearance|Interface|Menu key|Animation speed|Language|Enable notifications|Test notification|Notifications are working.|Information|Nickname|UI version|Copy|Copied.|Press Ctrl+C.|Configs|Config name|Create config|Save config|Saved configs|Load config|Auto save|Join a server|Target Place ID|Target Job ID|Paste the Job ID|Join server|Teleporting...|Config created.|Config saved.|Config loaded.|Something failed.|Invalid name: use .txt or .lua|That file already exists.|Config not found.|Invalid ID.|Invalid Place ID.|Invalid Job ID.|Select|None|Saved for this session only.|UI size|Notification time|Delete config|Click again to delete.|Config deleted.|Unload UI|Player ID|Game name]=],
	["Español"] = [=[Ajustes|Config|Buscar...|Personalización|Color de fondo|Color de botones|Color del texto|Fuente del texto|ID de imagen de fondo|Transparencia de imagen|Restaurar apariencia|Interfaz|Tecla del menú|Velocidad de animación|Idioma|Activar notificaciones|Probar notificación|Las notificaciones funcionan.|Información|Apodo|Versión de la UI|Copiar|Copiado.|Pulsa Ctrl+C.|Configs|Nombre del config|Crear config|Guardar config|Configs guardados|Cargar config|Guardado automático|Entrar a un servidor|Place ID de destino|Job ID de destino|Pega el Job ID|Entrar al servidor|Teletransportando...|Config creado.|Config guardado.|Config cargado.|Algo falló.|Nombre inválido: usa .txt o .lua|Ese archivo ya existe.|Config no encontrado.|ID inválido.|Place ID inválido.|Job ID inválido.|Seleccionar|Ninguna|Guardado solo en esta sesión.|Tamaño de la UI|Duración de notificaciones|Borrar config|Pulsa otra vez para borrar.|Config borrado.|Cerrar UI (Unload)|ID del jugador|Nombre del juego]=],
	["Français"] = [=[Paramètres|Config|Rechercher...|Personnalisation|Couleur du fond|Couleur des boutons|Couleur du texte|Police du texte|ID de l'image de fond|Transparence de l'image|Restaurer l'apparence|Interface|Touche du menu|Vitesse des animations|Langue|Activer les notifications|Tester la notification|Les notifications fonctionnent.|Informations|Pseudo|Version de l'UI|Copier|Copié.|Appuyez sur Ctrl+C.|Configs|Nom de la config|Créer la config|Enregistrer la config|Configs enregistrées|Charger la config|Sauvegarde auto|Rejoindre un serveur|Place ID cible|Job ID cible|Collez le Job ID|Rejoindre|Téléportation...|Config créée.|Config enregistrée.|Config chargée.|Une erreur est survenue.|Nom invalide : .txt ou .lua|Ce fichier existe déjà.|Config introuvable.|ID invalide.|Place ID invalide.|Job ID invalide.|Choisir|Aucune|Enregistré pour cette session.|Taille de l'UI|Durée des notifications|Supprimer la config|Cliquez encore pour supprimer.|Config supprimée.|Décharger l'UI|ID du joueur|Nom du jeu]=],
	["Deutsch"] = [=[Einstellungen|Config|Suchen...|Anpassung|Hintergrundfarbe|Button-Farbe|Textfarbe|Schriftart|Hintergrundbild-ID|Bildtransparenz|Aussehen zurücksetzen|Oberfläche|Menütaste|Animationstempo|Sprache|Benachrichtigungen aktivieren|Benachrichtigung testen|Benachrichtigungen funktionieren.|Informationen|Nickname|UI-Version|Kopieren|Kopiert.|Drücke Strg+C.|Configs|Config-Name|Config erstellen|Config speichern|Gespeicherte Configs|Config laden|Automatisch speichern|Server beitreten|Ziel-Place-ID|Ziel-Job-ID|Job ID einfügen|Beitreten|Teleportiere...|Config erstellt.|Config gespeichert.|Config geladen.|Etwas ist schiefgelaufen.|Ungültiger Name: .txt oder .lua|Datei existiert bereits.|Config nicht gefunden.|Ungültige ID.|Ungültige Place ID.|Ungültige Job ID.|Auswählen|Keine|Nur für diese Sitzung gespeichert.|UI-Größe|Benachrichtigungsdauer|Config löschen|Zum Löschen erneut klicken.|Config gelöscht.|UI entladen|Spieler-ID|Spielname]=],
	["Italiano"] = [=[Impostazioni|Config|Cerca...|Personalizzazione|Colore di sfondo|Colore dei pulsanti|Colore del testo|Font del testo|ID immagine di sfondo|Trasparenza immagine|Ripristina aspetto|Interfaccia|Tasto del menu|Velocità animazioni|Lingua|Attiva notifiche|Prova notifica|Le notifiche funzionano.|Informazioni|Nickname|Versione UI|Copia|Copiato.|Premi Ctrl+C.|Configs|Nome config|Crea config|Salva config|Config salvate|Carica config|Salvataggio automatico|Entra in un server|Place ID di destinazione|Job ID di destinazione|Incolla il Job ID|Entra nel server|Teletrasporto...|Config creata.|Config salvata.|Config caricata.|Qualcosa è andato storto.|Nome non valido: .txt o .lua|Il file esiste già.|Config non trovata.|ID non valido.|Place ID non valido.|Job ID non valido.|Seleziona|Nessuno|Salvato solo per questa sessione.|Dimensione UI|Durata notifiche|Elimina config|Clicca di nuovo per eliminare.|Config eliminata.|Chiudi UI (Unload)|ID giocatore|Nome del gioco]=],
	["Русский"] = [=[Настройки|Конфиг|Поиск...|Персонализация|Цвет фона|Цвет кнопок|Цвет текста|Шрифт|ID фонового изображения|Прозрачность изображения|Сбросить внешний вид|Интерфейс|Клавиша меню|Скорость анимаций|Язык|Включить уведомления|Проверить уведомление|Уведомления работают.|Информация|Никнейм|Версия UI|Копировать|Скопировано.|Нажмите Ctrl+C.|Конфиги|Имя конфига|Создать конфиг|Сохранить конфиг|Сохранённые конфиги|Загрузить конфиг|Автосохранение|Вход на сервер|Place ID сервера|Job ID сервера|Вставьте Job ID|Подключиться|Телепортация...|Конфиг создан.|Конфиг сохранён.|Конфиг загружен.|Что-то пошло не так.|Неверное имя: .txt или .lua|Такой файл уже есть.|Конфиг не найден.|Неверный ID.|Неверный Place ID.|Неверный Job ID.|Выбрать|Нет|Сохранено только на эту сессию.|Размер UI|Время уведомлений|Удалить конфиг|Нажмите ещё раз для удаления.|Конфиг удалён.|Выгрузить UI|ID игрока|Название игры]=],
	["日本語"] = [=[設定|コンフィグ|検索...|カスタマイズ|背景色|ボタンの色|文字の色|フォント|背景画像ID|画像の透明度|外観を元に戻す|インターフェース|メニューキー|アニメーション速度|言語|通知を有効にする|通知をテスト|通知は正常に動作しています。|情報|ニックネーム|UIバージョン|コピー|コピーしました。|Ctrl+Cを押してください。|コンフィグ一覧|コンフィグ名|コンフィグを作成|コンフィグを保存|保存済みコンフィグ|コンフィグを読み込む|自動保存|サーバーに参加|参加先のPlace ID|参加先のJob ID|Job IDを貼り付け|参加する|テレポート中...|作成しました。|保存しました。|読み込みました。|失敗しました。|無効な名前です。.txtか.luaのみ|そのファイルは既にあります。|コンフィグが見つかりません。|無効なIDです。|無効なPlace IDです。|無効なJob IDです。|選択|なし|このセッションのみ保存しました。|UIサイズ|通知の表示時間|コンフィグを削除|もう一度押すと削除します。|削除しました。|UIを終了|プレイヤーID|ゲーム名]=],
	["中文"] = [=[设置|配置|搜索...|个性化|背景颜色|按钮颜色|文字颜色|字体|背景图片ID|图片透明度|恢复外观|界面|菜单按键|动画速度|语言|启用通知|测试通知|通知功能正常。|信息|昵称|界面版本|复制|已复制。|请按 Ctrl+C。|配置文件|配置名称|新建配置|保存配置|已保存的配置|加载配置|自动保存|加入服务器|目标 Place ID|目标 Job ID|粘贴 Job ID|加入|传送中...|配置已创建。|配置已保存。|配置已加载。|操作失败。|名称无效：仅限 .txt 或 .lua|该文件已存在。|未找到配置。|ID 无效。|Place ID 无效。|Job ID 无效。|请选择|无|仅在本次会话中保存。|界面大小|通知时长|删除配置|再次点击以删除。|配置已删除。|卸载界面|玩家 ID|游戏名称]=],
	["한국어"] = [=[설정|구성|검색...|사용자 지정|배경 색상|버튼 색상|글자 색상|글꼴|배경 이미지 ID|이미지 투명도|모양 초기화|인터페이스|메뉴 키|애니메이션 속도|언어|알림 켜기|알림 테스트|알림이 작동합니다.|정보|닉네임|UI 버전|복사|복사했습니다.|Ctrl+C를 누르세요.|구성 파일|구성 이름|구성 만들기|구성 저장|저장된 구성|구성 불러오기|자동 저장|서버 참가|대상 Place ID|대상 Job ID|Job ID 붙여넣기|참가하기|이동 중...|구성을 만들었습니다.|구성을 저장했습니다.|구성을 불러왔습니다.|실패했습니다.|잘못된 이름: .txt 또는 .lua|이미 있는 파일입니다.|구성을 찾을 수 없습니다.|잘못된 ID입니다.|잘못된 Place ID입니다.|잘못된 Job ID입니다.|선택|없음|이번 세션에만 저장했습니다.|UI 크기|알림 시간|구성 삭제|삭제하려면 다시 누르세요.|삭제했습니다.|UI 종료|플레이어 ID|게임 이름]=],
	["العربية"] = [=[الإعدادات|التهيئة|بحث...|التخصيص|لون الخلفية|لون الأزرار|لون النص|خط النص|معرف صورة الخلفية|شفافية الصورة|استعادة المظهر|الواجهة|زر القائمة|سرعة الحركة|اللغة|تفعيل الإشعارات|اختبار الإشعار|الإشعارات تعمل.|المعلومات|الاسم المستعار|إصدار الواجهة|نسخ|تم النسخ.|اضغط Ctrl+C.|ملفات التهيئة|اسم الملف|إنشاء ملف|حفظ الملف|الملفات المحفوظة|تحميل الملف|الحفظ التلقائي|الانضمام إلى خادم|معرف المكان المطلوب|معرف الخادم المطلوب|الصق Job ID|انضمام|جارٍ الانتقال...|تم إنشاء الملف.|تم حفظ الملف.|تم تحميل الملف.|حدث خطأ.|اسم غير صالح: .txt أو .lua|الملف موجود بالفعل.|الملف غير موجود.|معرف غير صالح.|Place ID غير صالح.|Job ID غير صالح.|اختر|لا شيء|محفوظ لهذه الجلسة فقط.|حجم الواجهة|مدة الإشعارات|حذف الملف|اضغط مرة أخرى للحذف.|تم حذف الملف.|إغلاق الواجهة|معرف اللاعب|اسم اللعبة]=],
	["हिन्दी"] = [=[सेटिंग्स|कॉन्फ़िग|खोजें...|अनुकूलन|पृष्ठभूमि रंग|बटन का रंग|अक्षरों का रंग|फ़ॉन्ट|पृष्ठभूमि चित्र ID|चित्र पारदर्शिता|रूप पहले जैसा करें|इंटरफ़ेस|मेनू कुंजी|एनिमेशन गति|भाषा|सूचनाएँ चालू करें|सूचना जाँचें|सूचनाएँ काम कर रही हैं।|जानकारी|उपनाम|UI संस्करण|कॉपी|कॉपी हो गया।|Ctrl+C दबाएँ।|कॉन्फ़िग फ़ाइलें|कॉन्फ़िग नाम|कॉन्फ़िग बनाएँ|कॉन्फ़िग सहेजें|सहेजे गए कॉन्फ़िग|कॉन्फ़िग लोड करें|स्वतः सहेजें|सर्वर से जुड़ें|लक्ष्य Place ID|लक्ष्य Job ID|Job ID चिपकाएँ|जुड़ें|भेजा जा रहा है...|कॉन्फ़िग बन गया।|कॉन्फ़िग सहेजा गया।|कॉन्फ़िग लोड हुआ।|कुछ गलत हुआ।|अमान्य नाम: .txt या .lua|फ़ाइल पहले से मौजूद है।|कॉन्फ़िग नहीं मिला।|अमान्य ID।|अमान्य Place ID।|अमान्य Job ID।|चुनें|कोई नहीं|केवल इस सत्र के लिए सहेजा गया।|UI आकार|सूचना का समय|कॉन्फ़िग हटाएँ|हटाने के लिए फिर दबाएँ।|कॉन्फ़िग हटाया गया।|UI बंद करें|खिलाड़ी ID|गेम का नाम]=],
	["Türkçe"] = [=[Ayarlar|Yapılandırma|Ara...|Kişiselleştirme|Arka plan rengi|Düğme rengi|Yazı rengi|Yazı tipi|Arka plan resmi ID|Resim saydamlığı|Görünümü sıfırla|Arayüz|Menü tuşu|Animasyon hızı|Dil|Bildirimleri aç|Bildirimi dene|Bildirimler çalışıyor.|Bilgiler|Takma ad|Arayüz sürümü|Kopyala|Kopyalandı.|Ctrl+C tuşlarına bas.|Yapılandırmalar|Yapılandırma adı|Yapılandırma oluştur|Yapılandırmayı kaydet|Kayıtlı yapılandırmalar|Yapılandırmayı yükle|Otomatik kayıt|Sunucuya katıl|Hedef Place ID|Hedef Job ID|Job ID yapıştır|Katıl|Işınlanılıyor...|Yapılandırma oluşturuldu.|Yapılandırma kaydedildi.|Yapılandırma yüklendi.|Bir şeyler ters gitti.|Geçersiz ad: .txt veya .lua|Bu dosya zaten var.|Yapılandırma bulunamadı.|Geçersiz ID.|Geçersiz Place ID.|Geçersiz Job ID.|Seç|Yok|Yalnızca bu oturum için kaydedildi.|Arayüz boyutu|Bildirim süresi|Yapılandırmayı sil|Silmek için tekrar tıkla.|Yapılandırma silindi.|Arayüzü kaldır|Oyuncu ID|Oyun adı]=],
	["Polski"] = [=[Ustawienia|Konfiguracja|Szukaj...|Personalizacja|Kolor tła|Kolor przycisków|Kolor tekstu|Czcionka|ID obrazu tła|Przezroczystość obrazu|Przywróć wygląd|Interfejs|Klawisz menu|Szybkość animacji|Język|Włącz powiadomienia|Testuj powiadomienie|Powiadomienia działają.|Informacje|Pseudonim|Wersja UI|Kopiuj|Skopiowano.|Naciśnij Ctrl+C.|Konfiguracje|Nazwa konfiguracji|Utwórz konfigurację|Zapisz konfigurację|Zapisane konfiguracje|Wczytaj konfigurację|Autozapis|Dołącz do serwera|Docelowe Place ID|Docelowe Job ID|Wklej Job ID|Dołącz|Teleportacja...|Utworzono konfigurację.|Zapisano konfigurację.|Wczytano konfigurację.|Coś poszło nie tak.|Zła nazwa: .txt lub .lua|Ten plik już istnieje.|Nie znaleziono konfiguracji.|Nieprawidłowe ID.|Nieprawidłowe Place ID.|Nieprawidłowe Job ID.|Wybierz|Brak|Zapisano tylko na tę sesję.|Rozmiar UI|Czas powiadomień|Usuń konfigurację|Kliknij ponownie, aby usunąć.|Usunięto konfigurację.|Zamknij UI|ID gracza|Nazwa gry]=],
	["Nederlands"] = [=[Instellingen|Config|Zoeken...|Aanpassen|Achtergrondkleur|Knopkleur|Tekstkleur|Lettertype|ID van achtergrondafbeelding|Transparantie afbeelding|Uiterlijk herstellen|Interface|Menutoets|Animatiesnelheid|Taal|Meldingen inschakelen|Melding testen|Meldingen werken.|Informatie|Bijnaam|UI-versie|Kopiëren|Gekopieerd.|Druk op Ctrl+C.|Configs|Confignaam|Config maken|Config opslaan|Opgeslagen configs|Config laden|Automatisch opslaan|Server joinen|Doel-Place ID|Doel-Job ID|Plak de Job ID|Joinen|Teleporteren...|Config gemaakt.|Config opgeslagen.|Config geladen.|Er ging iets mis.|Ongeldige naam: .txt of .lua|Dat bestand bestaat al.|Config niet gevonden.|Ongeldige ID.|Ongeldige Place ID.|Ongeldige Job ID.|Kiezen|Geen|Alleen voor deze sessie opgeslagen.|UI-grootte|Duur van meldingen|Config verwijderen|Klik nogmaals om te verwijderen.|Config verwijderd.|UI afsluiten|Speler-ID|Spelnaam]=],
	["Bahasa Indonesia"] = [=[Pengaturan|Konfigurasi|Cari...|Kustomisasi|Warna latar|Warna tombol|Warna teks|Jenis huruf|ID gambar latar|Transparansi gambar|Pulihkan tampilan|Antarmuka|Tombol menu|Kecepatan animasi|Bahasa|Aktifkan notifikasi|Uji notifikasi|Notifikasi berfungsi.|Informasi|Nama panggilan|Versi UI|Salin|Tersalin.|Tekan Ctrl+C.|Daftar konfigurasi|Nama konfigurasi|Buat konfigurasi|Simpan konfigurasi|Konfigurasi tersimpan|Muat konfigurasi|Simpan otomatis|Gabung ke server|Place ID tujuan|Job ID tujuan|Tempel Job ID|Gabung|Memindahkan...|Konfigurasi dibuat.|Konfigurasi disimpan.|Konfigurasi dimuat.|Terjadi kesalahan.|Nama tidak valid: .txt atau .lua|File itu sudah ada.|Konfigurasi tidak ditemukan.|ID tidak valid.|Place ID tidak valid.|Job ID tidak valid.|Pilih|Tidak ada|Hanya disimpan untuk sesi ini.|Ukuran UI|Durasi notifikasi|Hapus konfigurasi|Klik lagi untuk menghapus.|Konfigurasi dihapus.|Tutup UI|ID pemain|Nama game]=],
	["Tiếng Việt"] = [=[Cài đặt|Cấu hình|Tìm kiếm...|Tùy chỉnh|Màu nền|Màu nút|Màu chữ|Phông chữ|ID ảnh nền|Độ trong suốt của ảnh|Khôi phục giao diện|Giao diện|Phím menu|Tốc độ hoạt ảnh|Ngôn ngữ|Bật thông báo|Thử thông báo|Thông báo đang hoạt động.|Thông tin|Biệt danh|Phiên bản UI|Sao chép|Đã sao chép.|Nhấn Ctrl+C.|Các cấu hình|Tên cấu hình|Tạo cấu hình|Lưu cấu hình|Cấu hình đã lưu|Tải cấu hình|Tự động lưu|Vào máy chủ|Place ID đích|Job ID đích|Dán Job ID|Tham gia|Đang dịch chuyển...|Đã tạo cấu hình.|Đã lưu cấu hình.|Đã tải cấu hình.|Đã xảy ra lỗi.|Tên không hợp lệ: .txt hoặc .lua|Tệp này đã tồn tại.|Không tìm thấy cấu hình.|ID không hợp lệ.|Place ID không hợp lệ.|Job ID không hợp lệ.|Chọn|Không có|Chỉ lưu trong phiên này.|Kích thước UI|Thời gian thông báo|Xóa cấu hình|Nhấn lần nữa để xóa.|Đã xóa cấu hình.|Gỡ UI|ID người chơi|Tên trò chơi]=],
	["ไทย"] = [=[การตั้งค่า|คอนฟิก|ค้นหา...|ปรับแต่ง|สีพื้นหลัง|สีปุ่ม|สีตัวอักษร|แบบอักษร|ID รูปพื้นหลัง|ความโปร่งใสของรูป|คืนค่ารูปลักษณ์|อินเทอร์เฟซ|ปุ่มเมนู|ความเร็วแอนิเมชัน|ภาษา|เปิดการแจ้งเตือน|ทดสอบการแจ้งเตือน|การแจ้งเตือนทำงานแล้ว|ข้อมูล|ชื่อเล่น|เวอร์ชัน UI|คัดลอก|คัดลอกแล้ว|กด Ctrl+C|คอนฟิกทั้งหมด|ชื่อคอนฟิก|สร้างคอนฟิก|บันทึกคอนฟิก|คอนฟิกที่บันทึก|โหลดคอนฟิก|บันทึกอัตโนมัติ|เข้าเซิร์ฟเวอร์|Place ID ปลายทาง|Job ID ปลายทาง|วาง Job ID|เข้าร่วม|กำลังย้าย...|สร้างคอนฟิกแล้ว|บันทึกคอนฟิกแล้ว|โหลดคอนฟิกแล้ว|เกิดข้อผิดพลาด|ชื่อไม่ถูกต้อง: .txt หรือ .lua|มีไฟล์นี้อยู่แล้ว|ไม่พบคอนฟิก|ID ไม่ถูกต้อง|Place ID ไม่ถูกต้อง|Job ID ไม่ถูกต้อง|เลือก|ไม่มี|บันทึกเฉพาะรอบนี้|ขนาด UI|เวลาแจ้งเตือน|ลบคอนฟิก|กดอีกครั้งเพื่อลบ|ลบคอนฟิกแล้ว|ปิด UI|ID ผู้เล่น|ชื่อเกม]=],
	["Українська"] = [=[Налаштування|Конфіг|Пошук...|Персоналізація|Колір фону|Колір кнопок|Колір тексту|Шрифт|ID фонового зображення|Прозорість зображення|Скинути вигляд|Інтерфейс|Клавіша меню|Швидкість анімацій|Мова|Увімкнути сповіщення|Перевірити сповіщення|Сповіщення працюють.|Інформація|Нікнейм|Версія UI|Копіювати|Скопійовано.|Натисніть Ctrl+C.|Конфіги|Назва конфігу|Створити конфіг|Зберегти конфіг|Збережені конфіги|Завантажити конфіг|Автозбереження|Вхід на сервер|Place ID сервера|Job ID сервера|Вставте Job ID|Приєднатися|Телепортація...|Конфіг створено.|Конфіг збережено.|Конфіг завантажено.|Щось пішло не так.|Хибна назва: .txt або .lua|Такий файл уже є.|Конфіг не знайдено.|Хибний ID.|Хибний Place ID.|Хибний Job ID.|Вибрати|Немає|Збережено лише на цю сесію.|Розмір UI|Час сповіщень|Видалити конфіг|Натисніть ще раз, щоб видалити.|Конфіг видалено.|Вивантажити UI|ID гравця|Назва гри]=],
	["Svenska"] = [=[Inställningar|Config|Sök...|Anpassning|Bakgrundsfärg|Knappfärg|Textfärg|Typsnitt|ID för bakgrundsbild|Bildens genomskinlighet|Återställ utseende|Gränssnitt|Menytangent|Animationshastighet|Språk|Aktivera aviseringar|Testa avisering|Aviseringarna fungerar.|Information|Smeknamn|UI-version|Kopiera|Kopierat.|Tryck Ctrl+C.|Configs|Confignamn|Skapa config|Spara config|Sparade configs|Ladda config|Spara automatiskt|Gå med i server|Mål-Place ID|Mål-Job ID|Klistra in Job ID|Gå med|Teleporterar...|Config skapad.|Config sparad.|Config laddad.|Något gick fel.|Ogiltigt namn: .txt eller .lua|Filen finns redan.|Config hittades inte.|Ogiltigt ID.|Ogiltigt Place ID.|Ogiltigt Job ID.|Välj|Ingen|Sparat bara för den här sessionen.|UI-storlek|Aviseringstid|Ta bort config|Klicka igen för att ta bort.|Config borttagen.|Stäng UI|Spelar-ID|Spelets namn]=],
} do
	local values = string.split(row, "|")
	STRINGS[language] = {}
	for index, key in TEXT_KEYS do
		STRINGS[language][key] = values[index]
	end
end

local DEFAULT_THEME = table.clone(Theme)

local FONT_NAMES = {
	"JosefinSans",
	"Gotham",
	"SourceSans",
	"Roboto",
	"RobotoMono",
	"RobotoCondensed",
	"Ubuntu",
	"Nunito",
	"Oswald",
	"Merriweather",
	"Jura",
	"Kalam",
	"Michroma",
	"TitilliumWeb",
	"Sarpanch",
	"SpecialElite",
	"PatrickHand",
	"PermanentMarker",
	"IndieFlower",
	"LuckiestGuy",
	"FredokaOne",
	"Fondamento",
	"GrenzeGotisch",
	"DenkOne",
	"Creepster",
	"Bangers",
	"AmaticSC",
	"Arcade",
	"SciFi",
	"Code",
}
local fontName = "JosefinSans"

-- A primeira cor de cada paleta é a original.
local TEXT_COLORS = {
	Color3.fromHex("F5F5F5"),
	Color3.fromHex("FFFFFF"),
	Color3.fromHex("C9C9C9"),
	Color3.fromHex("FF5C5C"),
	Color3.fromHex("FF8A65"),
	Color3.fromHex("FFA726"),
	Color3.fromHex("FFC107"),
	Color3.fromHex("FFEB3B"),
	Color3.fromHex("D4E157"),
	Color3.fromHex("9CCC65"),
	Color3.fromHex("66BB6A"),
	Color3.fromHex("26A69A"),
	Color3.fromHex("26C6DA"),
	Color3.fromHex("29B6F6"),
	Color3.fromHex("42A5F5"),
	Color3.fromHex("5C9DFF"),
	Color3.fromHex("7986CB"),
	Color3.fromHex("9575CD"),
	Color3.fromHex("BA68C8"),
	Color3.fromHex("E066E0"),
	Color3.fromHex("F06292"),
	Color3.fromHex("FF80AB"),
	Color3.fromHex("FFB3BA"),
	Color3.fromHex("FFDFBA"),
	Color3.fromHex("FFFFBA"),
	Color3.fromHex("BAFFC9"),
	Color3.fromHex("BAE1FF"),
	Color3.fromHex("D7CCC8"),
	Color3.fromHex("B0BEC5"),
	Color3.fromHex("00FFAA"),
}
local BACKGROUND_COLORS = {
	Color3.fromHex("3A3A3A"),
	Color3.fromHex("1C1C1C"),
	Color3.fromHex("5A5A5A"),
	Color3.fromHex("8B2E2E"),
	Color3.fromHex("8B4A2E"),
	Color3.fromHex("8B6B2E"),
	Color3.fromHex("7A7A2A"),
	Color3.fromHex("4E7A2E"),
	Color3.fromHex("2E7A45"),
	Color3.fromHex("2E7A6B"),
	Color3.fromHex("2E6F8B"),
	Color3.fromHex("2E528B"),
	Color3.fromHex("2E3A8B"),
	Color3.fromHex("4A2E8B"),
	Color3.fromHex("6B2E8B"),
	Color3.fromHex("8B2E7A"),
	Color3.fromHex("8B2E52"),
	Color3.fromHex("6D4C41"),
	Color3.fromHex("455A64"),
	Color3.fromHex("101828"),
}

local SIZE_NAMES = { "Small", "Medium", "Default", "Large", "Big" }
local SIZES = { Small = 0.7, Medium = 0.85, Default = 1, Large = 1.15, Big = 1.3 }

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
		return Font.new(Font.fromEnum(Enum.Font[fontName]).Family, Enum.FontWeight[key])
	end
	return Theme[key]
end

local WINDOW_WIDTH, WINDOW_HEIGHT, HEADER_HEIGHT = 703, 527, 58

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

local STATE_FILE = "kimuy_state.txt"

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
		if not isfolder("KimuyUI") then
			makefolder("KimuyUI")
		end
		folder = "KimuyUI/"
	end
	return {
		Save = function(name, content)
			writefile(folder .. name, content)
			return true
		end,
		Load = function(name)
			return isfile(folder .. name) and readfile(folder .. name) or nil
		end,
		Delete = type(delfile) == "function" and function(name)
			delfile(folder .. name)
		end or nil,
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
-- Janela
----------------------------------------------------------------------

function KimuyUI:CreateWindow(options)
	options = options or {}
	for key, value in DEFAULT_THEME do
		Theme[key] = value
	end
	fontName = "JosefinSans"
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
		_notifyDuration = 3,
		_uiSize = "Default",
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
	}, KimuyUI)

	local parent = options.Parent or Players.LocalPlayer:WaitForChild("PlayerGui")
	local previous = parent:FindFirstChild("KimuyUI")
	if previous then
		previous:Destroy()
	end

	window.Gui = create("ScreenGui", {
		Name = "KimuyUI",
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

	window.Background = create("ImageLabel", {
		Size = UDim2.fromOffset(WINDOW_WIDTH, WINDOW_HEIGHT),
		BackgroundTransparency = 1,
		Image = options.Background or KimuyUI.DefaultBackground,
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
		Position = UDim2.fromOffset(16, 13),
		Size = UDim2.new(1, -110, 0, 32),
		Text = options.Title or "KimuyUI",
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
		Position = UDim2.fromOffset(9, 0),
		Size = UDim2.fromOffset(156, 460),
		BackgroundColor3 = "@Panel",
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		Parent = body,
	}, { corner(8) })

	window.TabList = create("ScrollingFrame", {
		Position = UDim2.fromOffset(6, 10),
		Size = UDim2.fromOffset(143, 440),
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

	-- A barra de busca fica oculta: o desenho da KimuyUI não tem.
	label({
		Visible = false,
		Position = UDim2.fromOffset(6, 390),
		Size = UDim2.fromOffset(30, 31),
		Text = "🔎",
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = sidebar,
	})

	window.Search = create("TextBox", {
		Visible = false,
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
		Position = UDim2.fromOffset(172, 0),
		Size = UDim2.fromOffset(519, 460),
		BackgroundColor3 = "@Panel",
		BackgroundTransparency = 0.5,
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

function KimuyUI:_t(key)
	return STRINGS[self.Language][key]
end

-- Guarda como redesenhar um texto quando o idioma muda.
function KimuyUI:_bind(update)
	table.insert(self._bindings, update)
	update()
end

function KimuyUI:SetLanguage(language)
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

function KimuyUI:SetNotifications(enabled)
	self._notifications = enabled == true
	if not self._notifications then
		self._notifyToken += 1
		self.Toast.Visible = false
	end
end

function KimuyUI:_connect(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(self._connections, connection)
	return connection
end

function KimuyUI:_tween(instance, duration, goal)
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

function KimuyUI:_hover(instance, normal, over)
	self:_connect(instance.MouseEnter, function()
		self:_tween(instance, 0.2, over)
	end)
	self:_connect(instance.MouseLeave, function()
		self:_tween(instance, 0.25, normal)
	end)
end

function KimuyUI:_startDrag(input, move)
	self._drag = { input = input, move = move }
end

function KimuyUI:_targetScale()
	local camera = workspace.CurrentCamera
	if not camera then
		return 1
	end
	local size = camera.ViewportSize
	if size.X <= 0 or size.Y <= 0 then
		return 1
	end
	return math.min(SIZES[self._uiSize], (size.X - 20) / WINDOW_WIDTH, (size.Y - 20) / WINDOW_HEIGHT)
end

function KimuyUI:SetUISize(name)
	if not SIZES[name] or self._destroyed then
		return
	end
	self._uiSize = name
	if self._visible then
		self:_tween(self.Scale, 0.35, { Scale = self:_targetScale() })
	end
end

function KimuyUI:_fit()
	if self._visible then
		self.Scale.Scale = self:_targetScale()
	end
end

function KimuyUI:SetMinimized(minimized)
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

function KimuyUI:SetVisible(visible)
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

function KimuyUI:Toggle()
	self:SetVisible(not self._visible)
end

function KimuyUI:Destroy()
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

function KimuyUI:Notify(options)
	if self._destroyed or not self._notifications then
		return
	end
	self._notifyToken += 1
	local token = self._notifyToken
	self.ToastTitle.Text = options.Title or "KimuyUI"
	self.ToastContent.Text = options.Content or ""
	self.Toast.Visible = true
	self.Toast.Position = UDim2.new(1, 320, 1, -20)
	self:_tween(self.Toast, 0.4, { Position = UDim2.new(1, -20, 1, -20) })
	task.delay(options.Duration or self._notifyDuration, function()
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

function KimuyUI:CreateTab(name)
	local tab = setmetatable({ Window = self, Name = name, _items = {} }, Tab)

	tab.Button = button({
		Size = UDim2.new(1, 0, 0, 36),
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
		self:_tween(tab.Button, 0.25, { BackgroundColor3 = self.Selected == tab and "@AccentHover" or "@Accent" })
	end)
	self:_connect(tab.Button.Activated, function()
		self:SelectTab(tab)
	end)

	tab.Indicator = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -3),
		Size = UDim2.fromOffset(0, 3),
		BackgroundColor3 = "@Text",
		BorderSizePixel = 0,
		Parent = tab.Button,
	}, { corner(2) })

	table.insert(self.Tabs, tab)
	-- Como na imagem, a janela abre com o conteúdo vazio até uma aba ser escolhida.
	return tab
end

function KimuyUI:SelectTab(tab)
	if self.Selected == tab then
		return
	end
	self.Selected = tab
	for _, other in self.Tabs do
		local active = other == tab
		other.Page.Visible = active
		self:_tween(other.Button, 0.25, { BackgroundColor3 = active and "@AccentHover" or "@Accent" })
		self:_tween(other.Indicator, 0.35, { Size = UDim2.fromOffset(active and 60 or 0, 3) })
	end
	tab.Page.Position = UDim2.fromOffset(8, 48)
	self:_tween(tab.Page, 0.45, { Position = UDim2.fromOffset(8, 8) })
	self:_applySearch()
end

function KimuyUI:_applySearch()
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
		assert(window.Flags[element.Flag] == nil, "KimuyUI: Flag repetida: " .. element.Flag)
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
	assert(maximum > minimum and increment > 0, "KimuyUI: Slider exige Max > Min e Increment > 0")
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
	title(element, 320)
	local box = create("TextBox", {
		Position = UDim2.new(0, 180, 0, 5),
		Size = UDim2.new(1, -266, 0, 26),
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

function Tab:AddPalette(options)
	local window = self.Window
	local colors = options.Colors
	local element = self:_element("Palette", options, 36)
	title(element, 50)
	local preview = button({
		Position = UDim2.new(1, -52, 0, 8),
		Size = UDim2.fromOffset(40, 20),
		BackgroundColor3 = colors[1],
		Parent = element.Frame,
	}, 6)
	local rows = math.ceil(#colors / 10)
	local grid = create("Frame", {
		Position = UDim2.fromOffset(12, 42),
		Size = UDim2.new(1, -24, 0, rows * 30),
		BackgroundTransparency = 1,
		Parent = element.Frame,
	}, {
		create("UIGridLayout", {
			CellSize = UDim2.fromOffset(26, 24),
			CellPadding = UDim2.fromOffset(6, 6),
			FillDirectionMaxCells = 10,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local open = false
	local strokes = {}
	-- O valor é a posição da cor na paleta.
	function element:Set(index, silent)
		if not isFiniteNumber(index) or index % 1 ~= 0 or not colors[index] then
			return
		end
		self.Value = index
		window:_tween(preview, 0.25, { BackgroundColor3 = colors[index] })
		for position, stroke in strokes do
			window:_tween(stroke, 0.2, { Thickness = position == index and 2 or 0 })
		end
		fire(self, silent)
	end
	for index, color in colors do
		local swatch = button({ BackgroundColor3 = color, LayoutOrder = index, Parent = grid }, 6)
		strokes[index] = create("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 0,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = swatch,
		})
		window:_connect(swatch.Activated, function()
			element:Set(index)
		end)
	end
	window:_connect(preview.Activated, function()
		open = not open
		window:_tween(element.Frame, 0.3, { Size = UDim2.new(1, 0, 0, open and rows * 30 + 46 or 36) })
	end)
	element:Set(options.Default or 1, true)
	window:_applySearch()
	return element
end

----------------------------------------------------------------------
-- Configurações salvas
----------------------------------------------------------------------

function KimuyUI:ExportConfig()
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

function KimuyUI:ImportConfig(json)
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
		elseif kind == "Dropdown" or kind == "Palette" then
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
function KimuyUI:_read(name)
	if not self._storage then
		return self._memory[name]
	end
	local ran, result = pcall(self._storage.Load, name)
	return ran and result or nil
end

function KimuyUI:_write(name, content)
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

function KimuyUI:ListConfigs()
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

function KimuyUI:_setProfile(file)
	self._profile = file
	if self._nameInput then
		self._nameInput:Set(file, true)
	end
	if self._autoSave then
		self:_saveState()
	end
end

function KimuyUI:SaveConfig(name)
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

function KimuyUI:CreateConfig(name)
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
function KimuyUI:LoadConfig(name)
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

function KimuyUI:DeleteConfig(name)
	local file = normalizeName(name)
	if not file or self:_read(file) == nil then
		return false, self:_t("notfound")
	end
	if self._storage then
		if not self._storage.Delete then
			return false, self:_t("failed")
		end
		local ran, message = pcall(self._storage.Delete, file)
		if not ran then
			return false, tostring(message)
		end
	else
		self._memory[file] = nil
	end
	-- Sem isto o Auto Save recriaria o arquivo apagado.
	if self._profile == file and self._autoSave then
		self._autoSaveToggle:Set(false, true)
		self._autoSave = false
		self:_saveState()
	end
	return true
end

function KimuyUI:_saveState()
	self:_write(STATE_FILE, HttpService:JSONEncode({ auto = self._autoSave, profile = self._profile }))
end

function KimuyUI:_markDirty()
	if not self._autoSave or self._loading or self._destroyed then
		return
	end
	self._saveToken += 1
	local token = self._saveToken
	task.delay(0.3, function()
		if token == self._saveToken and self._autoSave and not self._destroyed then
			local ok, message = self:SaveConfig(self._profile)
			if not ok then
				self:Notify({ Title = self:_t("autosave"), Content = message or self:_t("failed") })
			end
		end
	end)
end

-- Chame depois de criar todos os seus elementos.
function KimuyUI:LoadAutoConfig()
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

function KimuyUI:_applyTheme()
	for _, instance in self.Gui:GetDescendants() do
		for attribute, key in instance:GetAttributes() do
			local property = string.match(attribute, "^Theme_(.+)$")
			if property then
				instance[property] = resolve(key)
			end
		end
	end
end

function KimuyUI:SetThemeColor(kind, color)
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
	if kind == "Background" then
		local isDefault = color:ToHex() == DEFAULT_THEME.Base:ToHex()
		local white = Color3.new(1, 1, 1)
		self:_tween(self.Background, 0.35, { ImageColor3 = isDefault and white or color:Lerp(white, 0.35) })
	end
	self:_applyTheme()
end

function KimuyUI:SetFont(name)
	if table.find(FONT_NAMES, name) then
		fontName = name
		self:_applyTheme()
	end
end

function KimuyUI:SetBackground(id)
	local digits = string.match(tostring(id), "^%s*(%d+)%s*$")
		or string.match(tostring(id), "^%s*rbxassetid://(%d+)%s*$")
	if not digits then
		return false
	end
	self.Background.Image = "rbxassetid://" .. digits
	return true
end

function KimuyUI:CreateSettingsTab()
	if self._settingsTab then
		return self._settingsTab
	end
	local tab = self:CreateTab("Settings")
	self._settingsTab = tab
	self:_bind(function()
		tab.Button.Text = self:_t("settings")
	end)

	localize(tab:AddSection(""), "custom")
	local background = tab:AddPalette({
		Name = "",
		Flag = "kimuy_color_background",
		Colors = BACKGROUND_COLORS,
		Callback = function(index)
			self:SetThemeColor("Background", BACKGROUND_COLORS[index])
		end,
	})
	localize(background, "bgcolor")
	local buttons = tab:AddColorPicker({
		Name = "",
		Flag = "kimuy_color_button",
		Default = DEFAULT_THEME.Accent,
		Callback = function(color)
			self:SetThemeColor("Button", color)
		end,
	})
	localize(buttons, "btncolor")
	local text = tab:AddPalette({
		Name = "",
		Flag = "kimuy_color_text",
		Colors = TEXT_COLORS,
		Callback = function(index)
			self:SetThemeColor("Text", TEXT_COLORS[index])
		end,
	})
	localize(text, "txtcolor")
	local font = tab:AddDropdown({
		Name = "",
		Flag = "kimuy_font",
		Options = FONT_NAMES,
		Default = "JosefinSans",
		Callback = function(name)
			self:SetFont(name)
		end,
	})
	localize(font, "font")
	local language = tab:AddDropdown({
		Name = "",
		Flag = "kimuy_language",
		Options = LANGUAGE_NAMES,
		Default = self.Language,
		Callback = function(value)
			if value then
				self:SetLanguage(value)
			end
		end,
	})
	localize(language, "language")
	local image
	image = tab:AddInput({
		Name = "",
		Flag = "kimuy_image",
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
		Flag = "kimuy_background",
		Min = 0,
		Max = 100,
		Default = 0,
		Suffix = "%",
		Callback = function(value)
			self.Background.ImageTransparency = value / 100
		end,
	})
	localize(transparency, "imagealpha")
	local defaultImage = image:Get()
	localize(tab:AddButton({
		Name = "",
		Callback = function()
			background:Set(1)
			buttons:Set(DEFAULT_THEME.Accent)
			text:Set(1)
			font:Set("JosefinSans")
			self._sizeChoice:Set("Default")
			image:Set(defaultImage)
			transparency:Set(0)
		end,
	}), "restore")

	localize(tab:AddSection(""), "interface")
	self._sizeChoice = localize(tab:AddDropdown({
		Name = "",
		Flag = "kimuy_size",
		Options = SIZE_NAMES,
		Default = "Default",
		Callback = function(value)
			if value then
				self:SetUISize(value)
			end
		end,
	}), "uisize")
	localize(tab:AddToggle({
		Name = "",
		Flag = "kimuy_notifications",
		Default = true,
		Callback = function(enabled)
			self:SetNotifications(enabled)
		end,
	}), "notifications")
	localize(tab:AddButton({
		Name = "",
		Callback = function()
			self:Notify({ Title = "KimuyUI", Content = self:_t("testmsg") })
		end,
	}), "testnotif")
	localize(tab:AddSlider({
		Name = "",
		Flag = "kimuy_notification_time",
		Min = 1,
		Max = 10,
		Default = 3,
		Suffix = "s",
		Callback = function(value)
			self._notifyDuration = value
		end,
	}), "notiftime")
	local menuKey
	menuKey = tab:AddKeybind({
		Name = "",
		Flag = "kimuy_menu_key",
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
		Flag = "kimuy_speed",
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

function KimuyUI:CreateConfigTab()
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
	localize(tab:AddCopyField({ Value = player.UserId }), "userid")
	local gameName = tab:AddLabel("")
	local placeName = "..."
	self:_bind(function()
		gameName:Set(self:_t("gamename") .. ": " .. placeName)
	end)
	task.spawn(function()
		local ran, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, game.PlaceId)
		placeName = ran and info.Name or "-"
		if not self._destroyed then
			gameName:Set(self:_t("gamename") .. ": " .. placeName)
		end
	end)
	local nickname = tab:AddLabel("")
	local version = tab:AddLabel("")
	self:_bind(function()
		nickname:Set(self:_t("nickname") .. ": " .. player.DisplayName .. " (@" .. player.Name .. ")")
		version:Set(self:_t("version") .. ": " .. KimuyUI.Version)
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
	local name = localize(tab:AddInput({ Name = "", Default = "config_my.lua" }), "cfgname")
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
	local pending
	localize(tab:AddButton({
		Name = "",
		Callback = function()
			local file = name:Get()
			if not pending or pending.file ~= file or os.clock() - pending.time > 4 then
				pending = { file = file, time = os.clock() }
				self:Notify({ Title = self:_t("delete"), Content = self:_t("confirm_delete") })
				return
			end
			pending = nil
			local ok, message = self:DeleteConfig(file)
			refresh()
			report(self:_t("delete"), ok, message, self:_t("deleted"))
		end,
	}), "delete")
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
			elseif string.match(job:Get(), "^%s*$") then
				local ok, message = pcall(TeleportService.Teleport, TeleportService, placeId, player)
				report(self:_t("join"), ok, tostring(message), self:_t("teleporting"))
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

	localize(tab:AddSection(""), "interface")
	localize(tab:AddButton({
		Name = "",
		Callback = function()
			self:Destroy()
		end,
	}), "unload")
	return tab
end

return KimuyUI