// Native entry point for the local Nebuchadnezzar ARM64 bundle.
// Game images are data consumed by PCNative; no Windows launcher is executed.
#import <AppKit/AppKit.h>
#import "import.h"
#include <errno.h>
#include <fcntl.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <unistd.h>

static NSFileManager *files;
static NSString *logPath;

static void fail(NSString *message) {
    fprintf(stderr, "Nebuchadnezzar: %s\n", message.UTF8String);
    if (!isatty(STDERR_FILENO) && !getenv("PCNATIVE_NO_UI")) {
        [NSApplication sharedApplication];
        NSAlert *alert = [[NSAlert alloc] init];
        alert.messageText = @"Nebuchadnezzar";
        alert.informativeText = logPath
            ? [message stringByAppendingFormat:@"\n\n%@", logPath] : message;
        [alert addButtonWithTitle:@"OK"];
        [alert runModal];
    }
    exit(1);
}

static void makeDirectory(NSString *path) {
    NSError *error = nil;
    if (![files createDirectoryAtPath:path withIntermediateDirectories:YES attributes:nil error:&error])
        fail([NSString stringWithFormat:@"Ordner konnte nicht angelegt werden: %@\n%@", path, error.localizedDescription]);
}

static void environment(NSString *key, NSString *value) {
    if (setenv(key.UTF8String, value.fileSystemRepresentation, 1) != 0)
        fail(@"Die Spielumgebung konnte nicht eingerichtet werden.");
}

// Permit explicit diagnostics without carrying another port's runtime settings
// into this app. This matches workflow.runtime_environment's isolated namespaces.
static void sanitizeEnvironment(void) {
    NSDictionary<NSString *, NSString *> *inherited = NSProcessInfo.processInfo.environment;
    NSSet<NSString *> *diagnostics = [NSSet setWithArray:@[
        @"WINTOMAC_HEADLESS", @"WINTOMAC_VERBOSE", @"WINTOMAC_TRACE_FILES",
        @"WINTOMAC_GL_TRACE", @"WINTOMAC_DIAGNOSTIC_DIR",
        @"WINTOMAC_GL_CAPTURE_DIR", @"WINTOMAC_GL_CAPTURE_FRAME"
    ]];
    for (NSString *key in inherited) {
        BOOL isolated = [key hasPrefix:@"WINTOMAC_"] || [key hasPrefix:@"Steam"] ||
                        [key hasPrefix:@"STEAM_"] || [key hasPrefix:@"VK_"] ||
                        [key hasPrefix:@"DXVK_"];
        if (isolated && ![diagnostics containsObject:key] && unsetenv(key.UTF8String) != 0)
            fail(@"Die Spielumgebung konnte nicht bereinigt werden.");
    }
    // These driver selections otherwise leak from headless tests or Wine sessions.
    for (NSString *key in @[@"SDL_AUDIO_DRIVER", @"SDL_VIDEO_DRIVER",
                            @"WINEPREFIX", @"WINEARCH", @"WINEDLLOVERRIDES",
                            @"DYLD_LIBRARY_PATH", @"DYLD_FALLBACK_LIBRARY_PATH",
                            @"DYLD_INSERT_LIBRARIES"])
        unsetenv(key.UTF8String);
    // An explicit dummy audio choice also permits silent, visible diagnostics.
    if (getenv("WINTOMAC_HEADLESS") || [inherited[@"SDL_AUDIO_DRIVER"] isEqualToString:@"dummy"])
        environment(@"SDL_AUDIO_DRIVER", @"dummy");
    if (getenv("WINTOMAC_VERBOSE"))
        environment(@"WINTOMAC_EXIT_STACK", @"1");
}

static NSDictionary *diagnosticEnvironment(void) {
    NSMutableDictionary *result = [NSMutableDictionary dictionary];
    for (NSString *key in @[@"WINTOMAC_NO_INTERP", @"WINTOMAC_JIT", @"MTL_HUD_ENABLED",
                           @"WINTOMAC_APPNAME", @"WINTOMAC_ROOT", @"WINTOMAC_DATA_DIR",
                           @"WINTOMAC_DLLPATH", @"TMPDIR", @"WINTOMAC_HEADLESS",
                           @"WINTOMAC_VERBOSE", @"WINTOMAC_TRACE_FILES", @"WINTOMAC_GL_TRACE",
                           @"WINTOMAC_DIAGNOSTIC_DIR", @"WINTOMAC_GL_CAPTURE_DIR", @"WINTOMAC_GL_CAPTURE_FRAME",
                           @"WINTOMAC_EXIT_STACK", @"SDL_AUDIO_DRIVER"]) {
        const char *value = getenv(key.UTF8String);
        if (value) result[key] = [NSString stringWithUTF8String:value];
    }
    return result;
}

int main(int argc, char **argv) {
    @autoreleasepool {
        files = [NSFileManager defaultManager];
        NSBundle *bundle = [NSBundle mainBundle];
        NSString *resources = bundle.resourcePath;
        NSString *runtime = [bundle.bundlePath stringByAppendingPathComponent:@"Contents/MacOS/game-arm64"];
        if (!resources || ![files isExecutableFileAtPath:runtime])
            fail(@"Die native Spieldatei fehlt im App-Bundle.");

        NSString *support = [files URLsForDirectory:NSApplicationSupportDirectory inDomains:NSUserDomainMask].firstObject.path;
        NSString *state = [support stringByAppendingPathComponent:@"PCNative/Nebuchadnezzar"];
        NSMutableArray<NSString *> *gameArguments = [NSMutableArray array];
        BOOL checkLayout = NO, prepare = NO, verify = NO, direct = NO, show = NO;
        NSString *source = nil, *addon = nil;
        for (int i = 1; i < argc; ++i) {
            NSString *arg = [NSString stringWithUTF8String:argv[i]];
            if ([arg hasPrefix:@"-psn_"]) continue;
            if ([arg hasPrefix:@"--home="]) {
                state = [arg substringFromIndex:7].stringByStandardizingPath;
            } else if ([arg hasPrefix:@"--game="]) {
                source = [arg substringFromIndex:7];
            } else if ([arg hasPrefix:@"--addon="]) {
                addon = [arg substringFromIndex:8];
            } else if ([arg isEqualToString:@"--prepare"]) {
                prepare = YES;
            } else if ([arg isEqualToString:@"--verify-assets"]) {
                verify = YES;
            } else if ([arg isEqualToString:@"--play"]) {
                direct = YES;
            } else if ([arg isEqualToString:@"--show-launcher"]) {
                show = YES;
            } else if ([arg isEqualToString:@"-AppleLanguages"] && i + 1 < argc) {
                i++;
            } else if ([arg isEqualToString:@"--state-dir"]) {
                if (++i >= argc || argv[i][0] != '/') fail(@"--state-dir benötigt einen absoluten Pfad.");
                state = [[NSString stringWithUTF8String:argv[i]] stringByStandardizingPath];
            } else if ([arg isEqualToString:@"--check-layout"]) {
                checkLayout = YES;
            } else {
                [gameArguments addObject:arg];
            }
        }
        if (!state.isAbsolutePath || [state isEqualToString:@"/"] ||
            [state hasPrefix:[bundle.bundlePath stringByAppendingString:@"/"]] ||
            [state isEqualToString:bundle.bundlePath] || ((source.length || addon.length) && !prepare) ||
            (prepare && (verify || direct || checkLayout))) {
            fprintf(stderr, "Invalid launch arguments.\n");
            return 20;
        }
        makeDirectory(state);
        int lock = open([[state stringByAppendingPathComponent:@".session.lock"] fileSystemRepresentation],
                        O_CREAT | O_RDWR | O_NOFOLLOW, 0600);
        struct stat lockInfo;
        if (lock < 0 || fstat(lock, &lockInfo) != 0 || !S_ISREG(lockInfo.st_mode) ||
            lockInfo.st_uid != getuid() || flock(lock, LOCK_EX | LOCK_NB) != 0)
            fail(@"Nebuchadnezzar läuft bereits oder die Sitzungsdatei kann nicht geöffnet werden.");
        // Keep the lock across exec so a second launch cannot replace active links.
        int descriptorFlags = fcntl(lock, F_GETFD);
        if (descriptorFlags < 0 || fcntl(lock, F_SETFD, descriptorFlags & ~FD_CLOEXEC) < 0)
            fail(@"Die Spielsitzung konnte nicht gesperrt werden.");

        NSString *problem = nil;
        if (prepare && (source.length || addon.length)) problem = nbImport(state, source, addon);
        if (!problem && !prepare && !verify && !checkLayout && !direct && !nbShowLauncher(state, show))
            return 0;
        if (!problem) problem = nbVerify(state, verify || (prepare && !source.length && !addon.length));
        if (problem) {
            fprintf(stderr, "Nebuchadnezzar: %s\n", problem.UTF8String);
            if (!direct && !prepare && !checkLayout && !verify) fail(problem);
            return 20;
        }
        if (prepare || verify) {
            printf("Nebuchadnezzar 1.4.9 ready. Sargon: %s\n", nbHasAddon(state) ? "yes" : "no");
            return 0;
        }
        NSString *gameRoot = [state stringByAppendingPathComponent:@"GameData"];
        NSString *working = [gameRoot stringByAppendingPathComponent:@"binary/win"];
        NSString *userData = [state stringByAppendingPathComponent:@"Windows"];
        NSString *temporary = [state stringByAppendingPathComponent:@"Temp"];
        NSString *logs = [state stringByAppendingPathComponent:@"Logs"];
        for (NSString *directory in @[userData, temporary, logs]) makeDirectory(directory);
        NSString *config = [working stringByAppendingPathComponent:@"allegro5.cfg"];
        if (![files fileExistsAtPath:config]) {
            NSError *error = nil;
            if (![files copyItemAtPath:[resources stringByAppendingPathComponent:@"allegro5.cfg"]
                               toPath:config error:&error])
                fail([NSString stringWithFormat:@"Grafikeinstellungen konnten nicht angelegt werden: %@", error.localizedDescription]);
        }

        sanitizeEnvironment();
        environment(@"WINTOMAC_NO_INTERP", @"1");
        environment(@"WINTOMAC_JIT", @"0");
        environment(@"MTL_HUD_ENABLED", @"1");
        environment(@"WINTOMAC_APPNAME", @"Nebuchadnezzar");
        environment(@"WINTOMAC_ROOT", gameRoot);
        environment(@"WINTOMAC_DATA_DIR", userData);
        environment(@"WINTOMAC_DLLPATH", working);
        environment(@"TMPDIR", [temporary stringByAppendingString:@"/"]);
        NSString *image = [working stringByAppendingPathComponent:@"nebuchadnezzar.exe"];
        if (checkLayout) {
            NSData *json = [NSJSONSerialization dataWithJSONObject:@{
                @"state":state, @"working_directory":working, @"runtime":runtime,
                @"image":image, @"data":gameRoot, @"native_only":@YES,
                @"environment":diagnosticEnvironment()
            } options:NSJSONWritingPrettyPrinted error:nil];
            fwrite(json.bytes, 1, json.length, stdout);
            fputc('\n', stdout);
            return 0;
        }

        logPath = [logs stringByAppendingPathComponent:@"runtime.log"];
        int log = open(logPath.fileSystemRepresentation, O_WRONLY | O_CREAT | O_APPEND | O_NOFOLLOW, 0600);
        if (log < 0) fail(@"Das Spielprotokoll kann nicht geöffnet werden.");
        if (dup2(log, STDOUT_FILENO) < 0 || dup2(log, STDERR_FILENO) < 0)
            fail(@"Das Spielprotokoll kann nicht eingerichtet werden.");
        if (log > STDERR_FILENO) close(log);
        fprintf(stderr, "\nNebuchadnezzar native start: %s\n", [NSDate date].description.UTF8String);
        if (chdir(working.fileSystemRepresentation) != 0)
            fail(@"Das Arbeitsverzeichnis des Spiels kann nicht geöffnet werden.");

        NSMutableArray<NSString *> *arguments = [NSMutableArray arrayWithObjects:runtime, image, nil];
        [arguments addObjectsFromArray:gameArguments];
        char **nativeArguments = calloc(arguments.count + 1, sizeof(char *));
        if (!nativeArguments) fail(@"Nicht genügend Arbeitsspeicher.");
        for (NSUInteger i = 0; i < arguments.count; ++i) {
            nativeArguments[i] = strdup(arguments[i].UTF8String);
            if (!nativeArguments[i]) fail(@"Nicht genügend Arbeitsspeicher.");
        }
        execv(runtime.fileSystemRepresentation, nativeArguments);
        fail([NSString stringWithFormat:@"Die native Spieldatei konnte nicht gestartet werden: %s", strerror(errno)]);
    }
}
