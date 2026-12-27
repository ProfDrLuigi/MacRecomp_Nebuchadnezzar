#import "import.h"
#import <CommonCrypto/CommonDigest.h>
#include <sys/stat.h>
#include <unistd.h>

static NSString *const ReadyMarker = @".nb-ready";
static NSString *const Base = @"binary/win/nebuchadnezzar.exe";
static NSString *const Sargon = @"goggame-1288253547.info";
static NSString *const SargonData = @"data/mods/dlc_sargon";

static NSString *join(NSString *folder, NSString *name) {
    return [folder stringByAppendingPathComponent:name];
}

static bool regular(NSString *file) {
    struct stat s;
    return lstat(file.fileSystemRepresentation, &s) == 0 && S_ISREG(s.st_mode);
}

static NSDictionary *catalog(void) {
    static NSDictionary *result;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSURL *url = [NSBundle.mainBundle URLForResource:@"Catalog" withExtension:@"json"];
        NSData *bytes = [NSData dataWithContentsOfURL:url];
        if (bytes) result = [NSJSONSerialization JSONObjectWithData:bytes options:0 error:NULL];
    });
    return result;
}

bool nbReady(NSString *state) {
    NSString *root = join(state, @"GameData");
    return regular(join(root, ReadyMarker)) && regular(join(root, Base));
}

bool nbHasAddon(NSString *state) {
    return nbReady(state) && regular(join(join(state, @"GameData"), Sargon));
}

static NSString *digest(NSString *file) {
    if (!regular(file)) return nil;
    FILE *stream = fopen(file.fileSystemRepresentation, "rb");
    if (!stream) return nil;
    unsigned char buffer[128 * 1024], bytes[CC_SHA256_DIGEST_LENGTH];
    CC_SHA256_CTX hash;
    CC_SHA256_Init(&hash);
    size_t count;
    while ((count = fread(buffer, 1, sizeof buffer, stream))) CC_SHA256_Update(&hash, buffer, (CC_LONG)count);
    bool failed = ferror(stream);
    fclose(stream);
    if (failed) return nil;
    CC_SHA256_Final(bytes, &hash);
    NSMutableString *hex = [NSMutableString stringWithCapacity:64];
    for (size_t i = 0; i < sizeof bytes; i++) [hex appendFormat:@"%02x", bytes[i]];
    return hex;
}

static NSString *checkFiles(NSDictionary *files, NSString *root, NSString *target, bool full) {
    NSFileManager *fm = NSFileManager.defaultManager;
    NSMutableSet *folders = [NSMutableSet set];
    for (NSString *name in files) {
        @autoreleasepool {
            if (!full && [name hasPrefix:@"data/"]) continue;
            NSString *source = join(root, name);
            NSString *file = source;
            if (target) {
                NSString *parent = source.stringByDeletingLastPathComponent;
                if (![folders containsObject:parent]) {
                    if (![parent isEqualToString:parent.stringByResolvingSymlinksInPath])
                        return @"Linked game directories are unsupported.";
                    NSString *dest = join(target, name).stringByDeletingLastPathComponent;
                    NSError *error = nil;
                    if (![fm createDirectoryAtPath:dest withIntermediateDirectories:YES attributes:nil error:&error])
                        return error.localizedDescription;
                    [folders addObject:parent];
                }
                file = join(target, name);
                NSError *error = nil;
                if (!regular(source) || ![fm copyItemAtPath:source toPath:file error:&error])
                    return error.localizedDescription ?: [@"Missing file: " stringByAppendingString:name];
            }
            if (![digest(file) isEqualToString:files[name]])
                return [@"Incompatible file: " stringByAppendingString:name];
        }
    }
    return nil;
}

NSString *nbVerify(NSString *state, bool full) {
    NSDictionary *index = catalog();
    NSString *game = join(state, @"GameData");
    if (!nbReady(state) || !index) return @"Import Nebuchadnezzar 1.4.9 first.";
    NSString *problem = checkFiles(index[@"base"], game, nil, full);
    if (!problem && (nbHasAddon(state) || [NSFileManager.defaultManager fileExistsAtPath:join(game, SargonData)])) problem = checkFiles(index[@"addon"], game, nil, full);
    if (!problem) problem = checkFiles(index[@"helpers"], join(game, @"binary/win"), nil, true);
    if (!problem && !regular(join(game, @"data/mods/base/def/campaign.lua")))
        return @"The base game files are missing.";
    return problem;
}

static NSString *extract(NSString *setup, NSString *output, bool addon) {
    NSURL *tool = [NSBundle.mainBundle URLForAuxiliaryExecutable:@"innoextract"];
    if (!tool) return @"The GOG installer reader is missing.";
    NSMutableArray *args = [@[@"--extract", @"--test", @"--exclude-temp", @"--silent", @"--output-dir", output]
                            mutableCopy];
    NSString *idString = addon ? @"1288253547" : @"1272878400";
    NSArray *paths = addon ? @[SargonData] : @[@"data", @"binary/win"];
    for (NSString *path in paths) [args addObjectsFromArray:@[@"--include", path]];
    for (NSString *suffix in @[@"info", @"hashdb"]) {
        NSString *file = [NSString stringWithFormat:@"goggame-%@.%@", idString, suffix];
        [args addObjectsFromArray:@[@"--include", file]];
    }
    [args addObjectsFromArray:@[@"--", setup]];
    NSTask *task = [NSTask new];
    task.executableURL = tool;
    task.arguments = args;
    task.standardInput = NSFileHandle.fileHandleWithNullDevice;
    task.standardOutput = NSFileHandle.fileHandleWithNullDevice;
    task.standardError = NSFileHandle.fileHandleWithNullDevice;
    NSError *error = nil;
    if (![task launchAndReturnError:&error]) return error.localizedDescription;
    [task waitUntilExit];
    if (task.terminationReason != NSTaskTerminationReasonExit || task.terminationStatus != 0)
        return @"Cannot extract the GOG installer. Keep the EXE and any BIN files together.";
    return nil;
}

static NSString *resolveSource(NSString **input, NSString *scratch, bool addon) {
    NSString *source = (*input).stringByStandardizingPath.stringByResolvingSymlinksInPath;
    NSString *required = addon ? Sargon : Base;
    BOOL isFolder = NO;
    if (![NSFileManager.defaultManager fileExistsAtPath:source isDirectory:&isFolder] ||
        [source.pathExtension.lowercaseString isEqualToString:@"app"])
        return @"Select a GOG installation folder or offline setup EXE.";
    if (!isFolder) {
        if (![source.pathExtension.lowercaseString isEqualToString:@"exe"] || !regular(source))
            return @"Choose the GOG setup EXE.";
        NSString *failure = extract(source, scratch, addon);
        if (failure) return failure;
        source = scratch;
    }
    if (!regular(join(source, required)) && regular(join(join(source, @"app"), required)))
        source = join(source, @"app");
    if (!regular(join(source, required)))
        return addon ? @"The Adventures of Sargon GOG files are missing." : @"Nebuchadnezzar 1.4.9 is required.";
    *input = source;
    return nil;
}

static NSString *stageImport(NSString *state, NSString *source, NSString *addon, NSString *stage) {
    NSDictionary *index = catalog();
    if (!index[@"base"][Base] || !index[@"addon"][Sargon]) return @"The import catalog is missing.";
    NSString *previous = join(state, @"GameData");
    NSString *baseScratch = join(stage, @"base");
    NSString *addonScratch = join(stage, @"dlc");
    NSString *game = join(stage, @"GameData");
    NSString *problem = resolveSource(&source, baseScratch, false);
    if (problem) return problem;
    if (addon.length) {
        problem = resolveSource(&addon, addonScratch, true);
        if (problem) return problem;
    } else if (regular(join(source, Sargon)) || [NSFileManager.defaultManager fileExistsAtPath:join(source, SargonData)]) {
        addon = source;
    } else if (nbHasAddon(state)) {
        addon = previous;
    }
    if (![digest(join(source, Base)) isEqualToString:index[@"base"][Base]])
        return @"This wrapper requires the GOG 1.4.9 build (63132).";
    problem = checkFiles(index[@"base"], source, game, true);
    if (!problem && addon.length) problem = checkFiles(index[@"addon"], addon, game, true);
    if (!problem) problem = checkFiles(index[@"helpers"], join(NSBundle.mainBundle.resourcePath, @"Runtime"),
                                       join(game, @"binary/win"), true);
    if (problem) return problem;
    NSError *error = nil;
    if (![index[@"game_version"] writeToFile:join(game, ReadyMarker) atomically:YES
                                    encoding:NSUTF8StringEncoding error:&error]) return error.localizedDescription;
    return nil;
}

NSString *nbImport(NSString *state, NSString *source, NSString *addon) {
    NSFileManager *fm = NSFileManager.defaultManager;
    NSString *target = join(state, @"GameData");
    BOOL exists = [fm fileExistsAtPath:target];
    if (exists && !nbReady(state)) return @"The existing GameData folder belongs to a different installation.";
    if (!source.length && !nbReady(state)) return @"Import the base game first.";
    if (!source.length) source = target;
    NSString *stage = join(state, [@".nb-import-" stringByAppendingString:NSUUID.UUID.UUIDString]);
    NSError *error = nil;
    if (![fm createDirectoryAtPath:stage withIntermediateDirectories:NO
                       attributes:@{NSFilePosixPermissions:@0700} error:&error]) return error.localizedDescription;
    NSString *problem = stageImport(state, source, addon, stage);
    if (!problem) {
        NSString *game = join(stage, @"GameData");
        if (exists) {
            if (renamex_np(game.fileSystemRepresentation, target.fileSystemRepresentation, RENAME_SWAP))
                problem = [NSString stringWithUTF8String:strerror(errno)];
        } else if (![fm moveItemAtPath:game toPath:target error:&error]) problem = error.localizedDescription;
    }
    [fm removeItemAtPath:stage error:NULL];
    return problem;
}
