//
//  Aes.h
//  Aes
//
//  Created by tectiv3 on 10/02/17.
//  Copyright (c) 2017 tectiv3. All rights reserved.
//

#ifdef RCT_NEW_ARCH_ENABLED
#import <NativeAesSpec/NativeAesSpec.h>

@interface Aes : NSObject <NativeAesSpec>
#else
#import <React/RCTBridgeModule.h>

@interface Aes : NSObject <RCTBridgeModule>
#endif

@end
