/*
 ShiftIt: Window Organizer for OSX

 This program is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 This program is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with this program.  If not, see <http://www.gnu.org/licenses/>.

 */

#import "SISettingsSupport.h"
#import "ShiftItApp.h"

// the current debug log file; nil while debug logging is off
static NSString *debugLogFile_ = nil;

@implementation SISettingsSupport

#pragma mark Open at Login

+ (BOOL)opensAtLogin {
    NSString *path = [[NSBundle mainBundle] bundlePath];
    return [[FMTLoginItems sharedSessionLoginItems] isInLoginItemsApplicationWithPath:path];
}

+ (void)setOpensAtLogin:(BOOL)flag {
    FMTLogDebug(@"ShiftIt should start at login: %d", flag);

    NSString *path = [[NSBundle mainBundle] bundlePath];
    [[FMTLoginItems sharedSessionLoginItems] toggleApplicationInLoginItemsWithPath:path enabled:flag];
}

#pragma mark Debug logging

+ (BOOL)debugLogging {
    return debugLogFile_ != nil;
}

+ (NSString *)debugLogFile {
    return debugLogFile_;
}

+ (void)setDebugLogging:(BOOL)flag {
    if (flag == [self debugLogging]) {
        return;
    }

    id <GTMLogWriter> writer = nil;

    if (flag) {
        NSDateFormatter *formatter = [[[NSDateFormatter alloc] init] autorelease];
        [formatter setLocale:[NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"]];
        [formatter setDateFormat:@"yyyyMMdd-HHmmss"];

        NSString *logFile = [NSTemporaryDirectory() stringByAppendingPathComponent:
                FMTStr(@"ShiftIt-debug-log-%@.txt", [formatter stringFromDate:[NSDate date]])];

        FMTLogInfo(@"Enabling debug logging into file: %@", logFile);
        writer = [NSFileHandle fileHandleForLoggingAtPath:logFile mode:0644];
        if (!writer) {
            FMTLogError(@"Unable to open the debug log file: %@", logFile);
            return;
        }
        debugLogFile_ = [logFile copy];
    } else {
        FMTLogInfo(@"Enabling debug logging into stdout");
        writer = [NSFileHandle fileHandleWithStandardOutput];
        [debugLogFile_ release];
        debugLogFile_ = nil;
    }

    [[GTMLogger sharedLogger] setWriter:writer];
}

@end
