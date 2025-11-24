//
//  Aes.m
//  Aes
//
//  Created by tectiv3 on 10/02/17.
//  Copyright (c) 2017 tectiv3. All rights reserved.
//

#import "Aes.h"
#import <CommonCrypto/CommonCryptor.h>

@implementation Aes

RCT_EXPORT_MODULE()

- (size_t)getKeySizeFromName:(NSString *)name keyData:(NSData *)keyData {
    NSUInteger keyLength = keyData.length;
    if (keyLength <= 16) {
        return kCCKeySizeAES128;
    } else if (keyLength <= 24) {
        return kCCKeySizeAES192;
    } else {
        return kCCKeySizeAES256;
    }
}

- (CCOptions)getOptionsFromName:(NSString *)name {
    NSString *lowerName = [name lowercaseString];
    if ([lowerName containsString:@"cbc"]) {
        return kCCOptionPKCS7Padding;
    } else if ([lowerName containsString:@"ctr"]) {
        return 0;
    }
    return kCCOptionPKCS7Padding;
}

- (NSString *)getCipherModeFromName:(NSString *)name {
    NSString *lowerName = [name lowercaseString];
    if ([lowerName containsString:@"ctr"]) {
        return @"ctr";
    }
    return @"cbc";
}

RCT_EXPORT_METHOD(encrypt:(NSString *)name
                  iv:(NSString *)ivBase64
                  key:(NSString *)keyBase64
                  data:(NSString *)dataBase64
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject) {
    @try {
        NSData *ivData = [[NSData alloc] initWithBase64EncodedString:ivBase64 options:0];
        NSData *keyData = [[NSData alloc] initWithBase64EncodedString:keyBase64 options:0];
        NSData *plaintextData = [[NSData alloc] initWithBase64EncodedString:dataBase64 options:0];

        if (!ivData || !keyData || !plaintextData) {
            reject(@"ENCRYPT_ERROR", @"Invalid base64 input", nil);
            return;
        }

        NSString *mode = [self getCipherModeFromName:name];
        NSData *encryptedData = nil;

        if ([mode isEqualToString:@"ctr"]) {
            encryptedData = [self encryptCTR:plaintextData key:keyData iv:ivData name:name];
        } else {
            encryptedData = [self encryptCBC:plaintextData key:keyData iv:ivData name:name];
        }

        if (encryptedData != nil) {
            NSString *result = [encryptedData base64EncodedStringWithOptions:0];
            resolve(result);
        } else {
            reject(@"ENCRYPT_ERROR", @"Encryption failed", nil);
        }
    } @catch (NSException *exception) {
        reject(@"ENCRYPT_ERROR", exception.reason, nil);
    }
}

RCT_EXPORT_METHOD(decrypt:(NSString *)name
                  iv:(NSString *)ivBase64
                  key:(NSString *)keyBase64
                  data:(NSString *)dataBase64
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject) {
    @try {
        NSData *ivData = [[NSData alloc] initWithBase64EncodedString:ivBase64 options:0];
        NSData *keyData = [[NSData alloc] initWithBase64EncodedString:keyBase64 options:0];
        NSData *ciphertextData = [[NSData alloc] initWithBase64EncodedString:dataBase64 options:0];

        if (!ivData || !keyData || !ciphertextData) {
            reject(@"DECRYPT_ERROR", @"Invalid base64 input", nil);
            return;
        }

        NSString *mode = [self getCipherModeFromName:name];
        NSData *decryptedData = nil;

        if ([mode isEqualToString:@"ctr"]) {
            decryptedData = [self decryptCTR:ciphertextData key:keyData iv:ivData name:name];
        } else {
            decryptedData = [self decryptCBC:ciphertextData key:keyData iv:ivData name:name];
        }

        if (decryptedData != nil) {
            NSString *result = [decryptedData base64EncodedStringWithOptions:0];
            resolve(result);
        } else {
            reject(@"DECRYPT_ERROR", @"Decryption failed", nil);
        }
    } @catch (NSException *exception) {
        reject(@"DECRYPT_ERROR", exception.reason, nil);
    }
}

- (NSData *)encryptCBC:(NSData *)data key:(NSData *)keyData iv:(NSData *)ivData name:(NSString *)name {
    size_t keySize = [self getKeySizeFromName:name keyData:keyData];
    CCOptions options = [self getOptionsFromName:name];

    size_t bufferSize = data.length + kCCBlockSizeAES128;
    void *buffer = malloc(bufferSize);
    size_t numBytesEncrypted = 0;

    CCCryptorStatus cryptStatus = CCCrypt(kCCEncrypt,
                                          kCCAlgorithmAES,
                                          options,
                                          keyData.bytes,
                                          keySize,
                                          ivData.bytes,
                                          data.bytes,
                                          data.length,
                                          buffer,
                                          bufferSize,
                                          &numBytesEncrypted);

    if (cryptStatus == kCCSuccess) {
        NSData *result = [NSData dataWithBytesNoCopy:buffer length:numBytesEncrypted];
        return result;
    }

    free(buffer);
    return nil;
}

- (NSData *)decryptCBC:(NSData *)data key:(NSData *)keyData iv:(NSData *)ivData name:(NSString *)name {
    size_t keySize = [self getKeySizeFromName:name keyData:keyData];
    CCOptions options = [self getOptionsFromName:name];

    size_t bufferSize = data.length + kCCBlockSizeAES128;
    void *buffer = malloc(bufferSize);
    size_t numBytesDecrypted = 0;

    CCCryptorStatus cryptStatus = CCCrypt(kCCDecrypt,
                                          kCCAlgorithmAES,
                                          options,
                                          keyData.bytes,
                                          keySize,
                                          ivData.bytes,
                                          data.bytes,
                                          data.length,
                                          buffer,
                                          bufferSize,
                                          &numBytesDecrypted);

    if (cryptStatus == kCCSuccess) {
        NSData *result = [NSData dataWithBytesNoCopy:buffer length:numBytesDecrypted];
        return result;
    }

    free(buffer);
    return nil;
}

- (NSData *)encryptCTR:(NSData *)data key:(NSData *)keyData iv:(NSData *)ivData name:(NSString *)name {
    size_t keySize = [self getKeySizeFromName:name keyData:keyData];

    size_t bufferSize = data.length + kCCBlockSizeAES128;
    void *buffer = malloc(bufferSize);
    size_t numBytesEncrypted = 0;

    CCCryptorRef cryptor = NULL;
    CCCryptorStatus cryptStatus = CCCryptorCreateWithMode(kCCEncrypt,
                                                          kCCModeCTR,
                                                          kCCAlgorithmAES,
                                                          ccNoPadding,
                                                          ivData.bytes,
                                                          keyData.bytes,
                                                          keySize,
                                                          NULL,
                                                          0,
                                                          0,
                                                          kCCModeOptionCTR_BE,
                                                          &cryptor);

    if (cryptStatus == kCCSuccess) {
        cryptStatus = CCCryptorUpdate(cryptor,
                                      data.bytes,
                                      data.length,
                                      buffer,
                                      bufferSize,
                                      &numBytesEncrypted);

        if (cryptStatus == kCCSuccess) {
            size_t finalBytes = 0;
            cryptStatus = CCCryptorFinal(cryptor,
                                        buffer + numBytesEncrypted,
                                        bufferSize - numBytesEncrypted,
                                        &finalBytes);
            numBytesEncrypted += finalBytes;
        }

        CCCryptorRelease(cryptor);

        if (cryptStatus == kCCSuccess) {
            NSData *result = [NSData dataWithBytesNoCopy:buffer length:numBytesEncrypted];
            return result;
        }
    }

    free(buffer);
    return nil;
}

- (NSData *)decryptCTR:(NSData *)data key:(NSData *)keyData iv:(NSData *)ivData name:(NSString *)name {
    return [self encryptCTR:data key:keyData iv:ivData name:name];
}

#ifdef RCT_NEW_ARCH_ENABLED
- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:
    (const facebook::react::ObjCTurboModule::InitParams &)params
{
    return std::make_shared<facebook::react::NativeAesSpecJSI>(params);
}
#endif

@end
