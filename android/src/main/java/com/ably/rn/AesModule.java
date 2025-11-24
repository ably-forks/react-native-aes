package com.ably.rn;

import androidx.annotation.NonNull;

import android.util.Base64;

import com.facebook.react.bridge.Promise;
import com.facebook.react.bridge.ReactApplicationContext;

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
            String iv,
            String key,
            String data,
            Promise promise
    ) {
        try {
            byte[] ivBytes = Base64.decode(iv, Base64.DEFAULT);
            byte[] keyBytes = Base64.decode(key, Base64.DEFAULT);
            byte[] dataBytes = Base64.decode(data, Base64.DEFAULT);

            String cipherAlgorithm = getCipherAlgorithm(name);

            SecretKey secretKey = new SecretKeySpec(keyBytes, KEY_ALGORITHM);
            Cipher cipher = Cipher.getInstance(cipherAlgorithm);

            AlgorithmParameterSpec ivSpec = new IvParameterSpec(ivBytes);
            cipher.init(Cipher.ENCRYPT_MODE, secretKey, ivSpec);

            byte[] encrypted = cipher.doFinal(dataBytes);
            String result = Base64.encodeToString(encrypted, Base64.NO_WRAP);

            promise.resolve(result);
        } catch (Exception e) {
            promise.reject("ENCRYPT_ERROR", "Encryption failed: " + e.getMessage(), e);
        }
    }

    @Override
    public void decrypt(
            String name,
            String iv,
            String key,
            String data,
            Promise promise
    ) {
        try {
            byte[] ivBytes = Base64.decode(iv, Base64.DEFAULT);
            byte[] keyBytes = Base64.decode(key, Base64.DEFAULT);
            byte[] dataBytes = Base64.decode(data, Base64.DEFAULT);

            String cipherAlgorithm = getCipherAlgorithm(name);

            SecretKey secretKey = new SecretKeySpec(keyBytes, KEY_ALGORITHM);
            Cipher cipher = Cipher.getInstance(cipherAlgorithm);

            AlgorithmParameterSpec ivSpec = new IvParameterSpec(ivBytes);
            cipher.init(Cipher.DECRYPT_MODE, secretKey, ivSpec);

            byte[] decrypted = cipher.doFinal(dataBytes);
            String result = Base64.encodeToString(decrypted, Base64.NO_WRAP);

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
}
