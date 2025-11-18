import type { TurboModule } from 'react-native';
import { TurboModuleRegistry } from 'react-native';

export interface Spec extends TurboModule {
  encrypt(
    name: string,
    iv: string,
    key: string,
    data: string
  ): Promise<string>;

  decrypt(
    name: string,
    iv: string,
    key: string,
    data: string
  ): Promise<string>;
}

export default TurboModuleRegistry.getEnforcing<Spec>('Aes');
