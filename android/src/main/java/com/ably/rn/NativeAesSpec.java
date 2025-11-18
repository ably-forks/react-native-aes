package com.ably.rn;

import com.facebook.react.bridge.Promise;
import com.facebook.react.bridge.ReactApplicationContext;
import com.facebook.react.bridge.ReactContextBaseJavaModule;
import com.facebook.react.bridge.ReactMethod;
import com.facebook.react.bridge.ReadableArray;

public abstract class NativeAesSpec extends ReactContextBaseJavaModule {
    public NativeAesSpec(ReactApplicationContext reactContext) {
        super(reactContext);
    }

    @ReactMethod
    public abstract void encrypt(
            String name,
            ReadableArray iv,
            ReadableArray key,
            ReadableArray data,
            Promise promise
    );

    @ReactMethod
    public abstract void decrypt(
            String name,
            ReadableArray iv,
            ReadableArray key,
            ReadableArray data,
            Promise promise
    );
}
