#pragma once
#import <Foundation/Foundation.h>

bool nbReady(NSString *state);
bool nbHasAddon(NSString *state);
NSString *nbImport(NSString *state, NSString *source, NSString *addon);
NSString *nbVerify(NSString *state, bool full);
bool nbShowLauncher(NSString *state, bool force);
