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

// What the SwiftUI Settings window needs from the Objective-C part of ShiftIt.
// The Swift code sees this header through ShiftIt-Bridging-Header.h.

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// Defined in ShiftItAppDelegate.m and declared in ShiftItApp.h as well; repeated here so that
// Swift does not have to import ShiftItApp.h and everything it pulls in.

// the name of the plist file with the defaults (registered at startup)
extern NSString *const kShiftItUserDefaults;
// posted with kActionIdentifierKey, kHotKeyKeyCodeKey and kHotKeyModifiersKey in userInfo:
// the app delegate registers the new hot key, updates the menu and saves it in the user defaults
extern NSString *const kHotKeyChangedNotification;
extern NSString *const kActionIdentifierKey;
extern NSString *const kHotKeyKeyCodeKey;
extern NSString *const kHotKeyModifiersKey;
// pause and resume the actions while a shortcut is being recorded
extern NSString *const kDidStartEditingHotKeysPrefNotification;
extern NSString *const kDidFinishEditingHotKeysPrefNotification;

@interface SISettingsSupport : NSObject

// Open at Login: the login item ShiftIt has always used (a session login item for the app's path)
@property (class, nonatomic) BOOL opensAtLogin;

// Debug logging into a file in the temporary directory; NO logs to stdout
@property (class, nonatomic) BOOL debugLogging;
// the current debug log file, nil when debug logging is off
@property (class, nonatomic, readonly, nullable) NSString *debugLogFile;

@end

NS_ASSUME_NONNULL_END
