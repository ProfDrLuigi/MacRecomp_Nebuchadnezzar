#import <AppKit/AppKit.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import "import.h"

typedef struct {
    NSString *locale, *gameVersion, *appVersion, *missing, *ready, *importGame, *files;
    NSString *add, *installed, *working, *hide, *cancel, *play;
} Strings;

static const Strings translations[] = {
    {@"en", @"Game version", @"App version", @"Select the GOG setup or game folder.", @"Game files ready", @"Import game…", @"Open game files", @"Add Sargon…", @"Sargon installed", @"Checking and copying files…", @"Don’t show again", @"Cancel", @"Play"},
    {@"de", @"Spielversion", @"App-Version", @"Wähle das GOG-Setup oder den Spielordner.", @"Spieldateien bereit", @"Spiel importieren…", @"Spieldateien öffnen", @"Sargon hinzufügen…", @"Sargon installiert", @"Dateien werden geprüft und kopiert…", @"Nicht nochmal anzeigen", @"Abbrechen", @"Spielen"},
    {@"fr", @"Version du jeu", @"Version de l’app", @"Choisissez le programme GOG ou le dossier du jeu.", @"Fichiers du jeu prêts", @"Importer le jeu…", @"Ouvrir les fichiers", @"Ajouter Sargon…", @"Sargon installé", @"Vérification et copie des fichiers…", @"Ne plus afficher", @"Annuler", @"Jouer"},
    {@"es", @"Versión del juego", @"Versión de la app", @"Selecciona el instalador de GOG o la carpeta del juego.", @"Archivos del juego listos", @"Importar juego…", @"Abrir archivos", @"Añadir Sargón…", @"Sargón instalado", @"Comprobando y copiando archivos…", @"No volver a mostrar", @"Cancelar", @"Jugar"},
    {@"it", @"Versione del gioco", @"Versione dell’app", @"Scegli il programma GOG o la cartella del gioco.", @"File di gioco pronti", @"Importa gioco…", @"Apri file di gioco", @"Aggiungi Sargon…", @"Sargon installato", @"Verifica e copia dei file…", @"Non mostrare più", @"Annulla", @"Gioca"},
    {@"pt", @"Versão do jogo", @"Versão da aplicação", @"Escolha o instalador da GOG ou a pasta do jogo.", @"Ficheiros do jogo prontos", @"Importar jogo…", @"Abrir ficheiros", @"Adicionar Sargon…", @"Sargon instalado", @"A verificar e copiar ficheiros…", @"Não voltar a mostrar", @"Cancelar", @"Jogar"},
    {@"pt-BR", @"Versão do jogo", @"Versão do app", @"Selecione o instalador da GOG ou a pasta do jogo.", @"Arquivos do jogo prontos", @"Importar jogo…", @"Abrir arquivos", @"Adicionar Sargão…", @"Sargão instalado", @"Verificando e copiando arquivos…", @"Não mostrar novamente", @"Cancelar", @"Jogar"},
    {@"ru", @"Версия игры", @"Версия приложения", @"Выберите установщик GOG или папку с игрой.", @"Файлы игры готовы", @"Импорт игры…", @"Открыть файлы", @"Добавить Саргона…", @"Саргон установлен", @"Проверка и копирование файлов…", @"Больше не показывать", @"Отмена", @"Играть"},
    {@"ja", @"ゲームのバージョン", @"アプリのバージョン", @"GOG インストーラーまたはゲームフォルダを選択してください。", @"ゲームデータの準備完了", @"ゲームをインポート…", @"ゲームデータを開く", @"サルゴンを追加…", @"サルゴンをインストール済み", @"ファイルを確認してコピーしています…", @"次回から表示しない", @"キャンセル", @"プレイ"},
    {@"ko", @"게임 버전", @"앱 버전", @"GOG 설치 파일 또는 게임 폴더를 선택하세요.", @"게임 파일 준비 완료", @"게임 가져오기…", @"게임 파일 열기", @"사르곤 추가…", @"사르곤 설치됨", @"파일 확인 및 복사 중…", @"다시 표시하지 않기", @"취소", @"플레이"},
    {@"zh", @"游戏版本", @"应用版本", @"请选择 GOG 安装程序或游戏文件夹。", @"游戏文件已就绪", @"导入游戏…", @"打开游戏文件", @"添加萨尔贡…", @"已安装萨尔贡", @"正在检查并复制文件…", @"不再显示", @"取消", @"开始游戏"},
    {@"cs", @"Verze hry", @"Verze aplikace", @"Vyberte instalátor GOG nebo složku hry.", @"Herní soubory jsou připravené", @"Importovat hru…", @"Otevřít soubory", @"Přidat Sargona…", @"Sargon je nainstalován", @"Kontrola a kopírování souborů…", @"Příště nezobrazovat", @"Zrušit", @"Hrát"},
    {@"pl", @"Wersja gry", @"Wersja aplikacji", @"Wybierz instalator GOG lub folder gry.", @"Pliki gry są gotowe", @"Importuj grę…", @"Otwórz pliki gry", @"Dodaj Sargona…", @"Sargon zainstalowany", @"Sprawdzanie i kopiowanie plików…", @"Nie pokazuj ponownie", @"Anuluj", @"Graj"},
    {@"sv", @"Spelversion", @"Appversion", @"Välj GOG-installationsfilen eller spelmappen.", @"Spelfilerna är klara", @"Importera spel…", @"Öppna spelfiler", @"Lägg till Sargon…", @"Sargon installerad", @"Kontrollerar och kopierar filer…", @"Visa inte igen", @"Avbryt", @"Spela"},
    {@"tr", @"Oyun sürümü", @"Uygulama sürümü", @"GOG kurulum dosyasını veya oyun klasörünü seçin.", @"Oyun dosyaları hazır", @"Oyunu içe aktar…", @"Oyun dosyalarını aç", @"Sargon’u ekle…", @"Sargon yüklü", @"Dosyalar doğrulanıyor ve kopyalanıyor…", @"Bir daha gösterme", @"İptal", @"Oyna"},
    {@"uk", @"Версія гри", @"Версія програми", @"Виберіть інсталятор GOG або папку з грою.", @"Файли гри готові", @"Імпортувати гру…", @"Відкрити файли", @"Додати Саргона…", @"Саргон встановлений", @"Перевірка та копіювання файлів…", @"Більше не показувати", @"Скасувати", @"Грати"},
};

static const Strings *localization(void) {
    for (NSString *identifier in NSLocale.preferredLanguages) {
        NSLocale *locale = [[NSLocale alloc] initWithLocaleIdentifier:identifier];
        NSString *code = locale.languageCode;
        if ([code isEqualToString:@"pt"] && [locale.countryCode isEqualToString:@"BR"]) code = @"pt-BR";
        for (size_t i = 0; i < sizeof translations / sizeof *translations; i++)
            if ([code isEqualToString:translations[i].locale]) return &translations[i];
    }
    return &translations[0];
}

@interface NBWindow : NSWindowController <NSWindowDelegate>
@property(nonatomic, copy) NSString *state;
@property(nonatomic) BOOL busy, accepted;
@property(nonatomic, strong) NSTextField *status;
@property(nonatomic, strong) NSButton *start, *cancel, *game, *files, *addon, *hide;
@property(nonatomic, strong) NSProgressIndicator *spinner;
@end

@implementation NBWindow
- (void)refresh {
    const Strings *text = localization();
    BOOL ready = nbReady(self.state);
    BOOL addon = nbHasAddon(self.state);
    self.status.stringValue = self.busy ? text->working : ready ? text->ready : text->missing;
    self.status.textColor = ready && !self.busy ? NSColor.systemGreenColor : NSColor.secondaryLabelColor;
    self.game.enabled = self.cancel.enabled = !self.busy;
    self.start.enabled = self.files.enabled = self.hide.enabled = ready && !self.busy;
    self.addon.enabled = ready && !self.busy && !addon;
    self.addon.title = addon ? text->installed : text->add;
    if (self.busy) [self.spinner startAnimation:nil];
    else [self.spinner stopAnimation:nil];
}

- (BOOL)windowShouldClose:(NSWindow *)window { return !self.busy; }
- (void)windowWillClose:(NSNotification *)notification { [NSApp stopModal]; }
- (void)cancel:(id)sender { [self.window close]; }
- (void)play:(id)sender {
    if (!self.start.enabled) return;
    self.accepted = YES;
    [self.window close];
}

- (void)openGameFiles:(id)sender {
    NSString *path = [self.state stringByAppendingPathComponent:@"GameData"];
    [NSWorkspace.sharedWorkspace openURL:[NSURL fileURLWithPath:path isDirectory:YES]];
}

- (void)choose:(NSButton *)sender {
    BOOL addon = sender == self.addon;
    NSOpenPanel *panel = [NSOpenPanel openPanel];
    panel.title = sender.title;
    panel.message = addon ? @"The Adventures of Sargon · GOG (.exe)" : localization()->missing;
    panel.canChooseDirectories = YES;
    panel.canChooseFiles = YES;
    panel.allowedContentTypes = @[[UTType typeWithFilenameExtension:@"exe"]];
    panel.treatsFilePackagesAsDirectories = NO;
    panel.allowsMultipleSelection = NO;
    if ([panel runModal] != NSModalResponseOK || !panel.URL) return;
    NSString *input = panel.URL.path;
    self.busy = YES;
    [self refresh];
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSString *problem = nbImport(self.state, addon ? nil : input, addon ? input : nil);
        dispatch_async(dispatch_get_main_queue(), ^{
            self.busy = NO;
            [self refresh];
            if (problem) {
                NSAlert *alert = [NSAlert new];
                alert.messageText = sender.title;
                alert.informativeText = problem;
                [alert runModal];
            }
        });
    });
}

- (NSButton *)button:(NSString *)title frame:(NSRect)frame action:(SEL)action {
    NSButton *button = [NSButton buttonWithTitle:title target:self action:action];
    button.frame = frame;
    [self.window.contentView addSubview:button];
    return button;
}
@end

static NSTextField *label(NSString *text, NSRect frame, NSFont *font, NSColor *color) {
    NSTextField *field = [NSTextField labelWithString:text];
    field.frame = frame;
    field.font = font;
    field.textColor = color;
    return field;
}

bool nbShowLauncher(NSString *state, bool force) {
    NSString *preference = [state stringByAppendingPathComponent:@"Launcher.plist"];
    NSDictionary *saved = [NSDictionary dictionaryWithContentsOfFile:preference];
    BOOL hidden = [saved[@"HideLauncher"] boolValue];
    if (!force && hidden && nbReady(state) && !(NSEvent.modifierFlags & NSEventModifierFlagOption)) return true;

    const Strings *text = localization();
    NSApplication *app = [NSApplication sharedApplication];
    [app setActivationPolicy:NSApplicationActivationPolicyRegular];
    NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 520, 390)
        styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskFullSizeContentView
        backing:NSBackingStoreBuffered defer:NO];
    window.title = @"Nebuchadnezzar";
    window.titleVisibility = NSWindowTitleHidden;
    window.titlebarAppearsTransparent = YES;
    window.releasedWhenClosed = NO;
    window.appearance = [NSAppearance appearanceNamed:NSAppearanceNameDarkAqua];
    window.backgroundColor = [NSColor colorWithSRGBRed:0.065 green:0.09 blue:0.115 alpha:1];
    NBWindow *controller = [[NBWindow alloc] initWithWindow:window];
    controller.state = state;
    window.delegate = controller;
    NSView *body = window.contentView;
    NSBundle *bundle = NSBundle.mainBundle;
    NSColor *muted = [NSColor colorWithSRGBRed:0.68 green:0.73 blue:0.77 alpha:1];
    NSColor *gold = [NSColor colorWithSRGBRed:0.86 green:0.72 blue:0.46 alpha:1];
    [body addSubview:label(window.title, NSMakeRect(32, 296, 350, 50),
        [NSFont fontWithName:@"Georgia-Bold" size:36] ?: [NSFont boldSystemFontOfSize:36], gold)];
    NSImageView *art = [[NSImageView alloc] initWithFrame:NSMakeRect(388, 245, 100, 100)];
    art.image = [[NSImage alloc] initWithContentsOfURL:[bundle URLForResource:@"AppIcon" withExtension:@"icns"]];
    art.imageScaling = NSImageScaleProportionallyUpOrDown;
    [body addSubview:art];
    NSString *gameVersion = [bundle objectForInfoDictionaryKey:@"PCNativeGameVersion"];
    NSString *appVersion = [bundle objectForInfoDictionaryKey:@"CFBundleShortVersionString"];
    [body addSubview:label([NSString stringWithFormat:@"%@ %@", text->gameVersion, gameVersion],
        NSMakeRect(34, 275, 348, 20), [NSFont systemFontOfSize:13], muted)];
    [body addSubview:label([NSString stringWithFormat:@"%@ %@", text->appVersion, appVersion],
        NSMakeRect(34, 253, 348, 20), [NSFont systemFontOfSize:12], muted)];
    NSBox *separator = [[NSBox alloc] initWithFrame:NSMakeRect(32, 224, 456, 1)];
    separator.boxType = NSBoxSeparator;
    [body addSubview:separator];
    controller.status = [NSTextField wrappingLabelWithString:@""];
    controller.status.frame = NSMakeRect(34, 169, 425, 39);
    controller.status.font = [NSFont systemFontOfSize:13 weight:NSFontWeightMedium];
    [body addSubview:controller.status];
    controller.spinner = [[NSProgressIndicator alloc] initWithFrame:NSMakeRect(464, 177, 20, 20)];
    controller.spinner.style = NSProgressIndicatorStyleSpinning;
    controller.spinner.displayedWhenStopped = NO;
    [body addSubview:controller.spinner];
    controller.game = [controller button:text->importGame frame:NSMakeRect(32, 128, 222, 36) action:@selector(choose:)];
    controller.files = [controller button:text->files frame:NSMakeRect(266, 128, 222, 36) action:@selector(openGameFiles:)];
    controller.addon = [controller button:text->add frame:NSMakeRect(32, 84, 222, 36) action:@selector(choose:)];
    controller.hide = [NSButton checkboxWithTitle:text->hide target:nil action:nil];
    controller.hide.frame = NSMakeRect(266, 90, 222, 24);
    controller.hide.state = hidden ? NSControlStateValueOn : NSControlStateValueOff;
    [body addSubview:controller.hide];
    controller.cancel = [controller button:text->cancel frame:NSMakeRect(248, 24, 108, 36) action:@selector(cancel:)];
    controller.start = [controller button:text->play frame:NSMakeRect(366, 24, 122, 36) action:@selector(play:)];
    controller.cancel.keyEquivalent = @"\033";
    controller.start.keyEquivalent = @"\r";
    window.defaultButtonCell = (NSButtonCell *)controller.start.cell;
    [controller refresh];
    [window center];
    [window makeKeyAndOrderFront:nil];
    [app activate];
    [app runModalForWindow:window];
    if (!controller.accepted) return false;
    [@{@"HideLauncher":@(controller.hide.state == NSControlStateValueOn)} writeToFile:preference atomically:YES];
    return true;
}
