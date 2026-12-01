import { Global, Module } from '@nestjs/common';
import { readConfig, type AppConfig } from '../config.js';
import { APP_CONFIG, BCRYPT_COST } from '../common/tokens.js';

@Global()
@Module({
  providers: [
    { provide: APP_CONFIG, useFactory: () => readConfig() },
    { provide: BCRYPT_COST, inject: [APP_CONFIG], useFactory: (config: AppConfig) => config.bcryptCost },
  ],
  exports: [APP_CONFIG, BCRYPT_COST],
})
export class ConfigModule { }
