declare module '@ably/react-native-aes' {
    export function encrypt(
        name: string,
        iv: ArrayBuffer,
        key: ArrayBuffer,
        data: ArrayBuffer
    ): Promise<ArrayBuffer>;

    export function decrypt(
        name: string,
        iv: ArrayBuffer,
        key: ArrayBuffer,
        data: ArrayBuffer
    ): Promise<ArrayBuffer>;
}
