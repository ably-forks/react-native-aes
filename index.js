'use strict'
import { TurboModuleRegistry } from 'react-native';

let module = null

const getAesModule = () => {
    if (!module) {
        module = TurboModuleRegistry.getEnforcing('Aes');
    }

    return module;
}

// Helper function to convert ArrayBuffer to base64
const arrayBufferToBase64 = (buffer) => {
    const bytes = new Uint8Array(buffer);
    let binary = '';
    for (let i = 0; i < bytes.byteLength; i++) {
        binary += String.fromCharCode(bytes[i]);
    }
    return btoa(binary);
}

// Helper function to convert base64 to ArrayBuffer
const base64ToArrayBuffer = (base64) => {
    const binary = atob(base64);
    const bytes = new Uint8Array(binary.length);
    for (let i = 0; i < binary.length; i++) {
        bytes[i] = binary.charCodeAt(i);
    }
    return bytes.buffer;
}

export const encrypt = (name, iv, key, data) => {
    const ivBase64 = arrayBufferToBase64(iv);
    const keyBase64 = arrayBufferToBase64(key);
    const dataBase64 = arrayBufferToBase64(data);

    return getAesModule()
        .encrypt(name, ivBase64, keyBase64, dataBase64)
        .then(resultBase64 => base64ToArrayBuffer(resultBase64));
}

export const decrypt = (name, iv, key, data) => {
    const ivBase64 = arrayBufferToBase64(iv);
    const keyBase64 = arrayBufferToBase64(key);
    const dataBase64 = arrayBufferToBase64(data);

    return getAesModule()
        .decrypt(name, ivBase64, keyBase64, dataBase64)
        .then(resultBase64 => base64ToArrayBuffer(resultBase64));
}
