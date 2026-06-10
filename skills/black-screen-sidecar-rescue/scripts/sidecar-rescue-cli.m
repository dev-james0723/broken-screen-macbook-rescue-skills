#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <objc/message.h>

static void usage(void) {
    fprintf(stderr,
            "Usage:\n"
            "  sidecar-rescue-cli devices\n"
            "  sidecar-rescue-cli connect \"James iPad\"\n"
            "  sidecar-rescue-cli disconnect \"James iPad\"\n");
    exit(64);
}

static void fail(NSString *message, int code) {
    fprintf(stderr, "%s\n", message.UTF8String);
    exit(code);
}

static NSString *deviceName(id device) {
    SEL selector = NSSelectorFromString(@"name");
    if (![device respondsToSelector:selector]) return @"";
    id (*send)(id, SEL) = (id (*)(id, SEL))objc_msgSend;
    id value = send(device, selector);
    return [value isKindOfClass:NSString.class] ? value : @"";
}

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        if (argc < 2) usage();

        NSString *command = [NSString stringWithUTF8String:argv[1]].lowercaseString;
        BOOL isDevices = [command isEqualToString:@"devices"];
        BOOL isConnect = [command isEqualToString:@"connect"];
        BOOL isDisconnect = [command isEqualToString:@"disconnect"];
        if (!isDevices && !isConnect && !isDisconnect) usage();

        NSString *targetName = @"";
        if (isConnect || isDisconnect) {
            if (argc < 3) usage();
            targetName = [NSString stringWithUTF8String:argv[2]].lowercaseString;
        }

        if (!dlopen("/System/Library/PrivateFrameworks/SidecarCore.framework/SidecarCore", RTLD_LAZY)) {
            fail(@"SidecarCore framework failed to open", 70);
        }

        Class managerClass = NSClassFromString(@"SidecarDisplayManager");
        if (!managerClass) fail(@"SidecarDisplayManager class not found", 70);

        id (*send0)(id, SEL) = (id (*)(id, SEL))objc_msgSend;
        id manager = send0(managerClass, NSSelectorFromString(@"sharedManager"));
        if (!manager) fail(@"Failed to get SidecarDisplayManager.sharedManager", 70);

        NSArray *devices = send0(manager, NSSelectorFromString(@"devices"));
        if (![devices isKindOfClass:NSArray.class]) fail(@"Failed to query Sidecar devices", 70);
        if (devices.count == 0) fail(@"No reachable Sidecar devices detected", 2);

        if (isDevices) {
            for (id device in devices) printf("%s\n", deviceName(device).UTF8String);
            return 0;
        }

        id target = nil;
        for (id device in devices) {
            if ([deviceName(device).lowercaseString isEqualToString:targetName]) {
                target = device;
                break;
            }
        }
        if (!target) fail([NSString stringWithFormat:@"%@ is not in the list of available Sidecar devices", targetName], 3);

        dispatch_group_t group = dispatch_group_create();
        __block int exitCode = 0;
        void (^completion)(NSError *) = ^(NSError *error) {
            if (error) {
                fprintf(stderr, "%s\n", error.localizedDescription.UTF8String);
                exitCode = 4;
            } else {
                printf("%s\n", isConnect ? "connected" : "disconnected");
            }
            dispatch_group_leave(group);
        };

        dispatch_group_enter(group);
        SEL action = isConnect
            ? NSSelectorFromString(@"connectToDevice:completion:")
            : NSSelectorFromString(@"disconnectFromDevice:completion:");
        void (*send2)(id, SEL, id, id) = (void (*)(id, SEL, id, id))objc_msgSend;
        send2(manager, action, target, completion);
        dispatch_group_wait(group, DISPATCH_TIME_FOREVER);
        return exitCode;
    }
}

