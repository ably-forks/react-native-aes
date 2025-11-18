package com.ably.rn;

import androidx.annotation.NonNull;

import com.facebook.react.bridge.Promise;
import com.facebook.react.bridge.ReactApplicationContext;
import com.facebook.react.bridge.ReadableArray;
import com.facebook.react.bridge.WritableNativeArray;

import java.nio.ByteBuffer;
import java.security.spec.AlgorithmParameterSpec;

import javax.crypto.Cipher;
import javax.crypto.SecretKey;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.SecretKeySpec;

public class AesModule extends NativeAesSpec {
    public static final String NAME = "Aes";
    private static final String KEY_ALGORITHM = "AES";

    public AesModule(ReactApplicationContext reactContext) {
        super(reactContext);
    }

    @Override
    @NonNull
    public String getName() {
        return NAME;
    }

    @Override
    public void encrypt(
            String name,
            ReadableArray iv,
            ReadableArray key,
            ReadableArray data,
            Promise promise
    ) {
        try {
            byte[] ivBytes = readableArrayToByteArray(iv);
            byte[] keyBytes = readableArrayToByteArray(key);
            byte[] dataBytes = readableArrayToByteArray(data);

            String cipherAlgorithm = getCipherAlgorithm(name);

            SecretKey secretKey = new SecretKeySpec(keyBytes, KEY_ALGORITHM);
            Cipher cipher = Cipher.getInstance(cipherAlgorithm);

            AlgorithmParameterSpec ivSpec = new IvParameterSpec(ivBytes);
            cipher.init(Cipher.ENCRYPT_MODE, secretKey, ivSpec);

            byte[] encrypted = cipher.doFinal(dataBytes);
            WritableNativeArray result = byteArrayToWritableArray(encrypted);

            promise.resolve(result);
        } catch (Exception e) {
            promise.reject("ENCRYPT_ERROR", "Encryption failed: " + e.getMessage(), e);
        }
    }

    @Override
    public void decrypt(
            String name,
            ReadableArray iv,
            ReadableArray key,
            ReadableArray data,
            Promise promise
    ) {
        try {
            byte[] ivBytes = readableArrayToByteArray(iv);
            byte[] keyBytes = readableArrayToByteArray(key);
            byte[] dataBytes = readableArrayToByteArray(data);

            String cipherAlgorithm = getCipherAlgorithm(name);

            SecretKey secretKey = new SecretKeySpec(keyBytes, KEY_ALGORITHM);
            Cipher cipher = Cipher.getInstance(cipherAlgorithm);

            AlgorithmParameterSpec ivSpec = new IvParameterSpec(ivBytes);
            cipher.init(Cipher.DECRYPT_MODE, secretKey, ivSpec);

            byte[] decrypted = cipher.doFinal(dataBytes);
            WritableNativeArray result = byteArrayToWritableArray(decrypted);

            promise.resolve(result);
        } catch (Exception e) {
            promise.reject("DECRYPT_ERROR", "Decryption failed: " + e.getMessage(), e);
        }
    }

    private String getCipherAlgorithm(String name) {
        String lowerName = name.toLowerCase();
        if (lowerName.contains("cbc")) {
            return "AES/CBC/PKCS5Padding";
        } else if (lowerName.contains("ctr")) {
            return "AES/CTR/NoPadding";
        } else {
            throw new IllegalArgumentException("Unsupported cipher algorithm: " + name);
        }
    }

    private byte[] readableArrayToByteArray(ReadableArray array) {
        byte[] bytes = new byte[array.size()];
        for (int i = 0; i < array.size(); i++) {
            bytes[i] = (byte) array.getInt(i);
        }
        return bytes;
    }

    private WritableNativeArray byteArrayToWritableArray(byte[] bytes) {
        WritableNativeArray array = new WritableNativeArray();
        for (byte b : bytes) {
            array.pushInt(b & 0xFF);
        }
        return array;
    }
}
