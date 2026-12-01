import { Global, Inject, Injectable, Module, type OnApplicationShutdown } from '@nestjs/common';
import type Database from 'better-sqlite3';
import type { AppConfig } from '../config.js';
import { openDatabase } from '../db.js';
import { APP_CONFIG, DATABASE, TRANSACTION_RUNNER } from '../common/tokens.js';
import { SqliteTransactionRunner } from './transaction-runner.js';

@Injectable()
class DatabaseLifecycle implements OnApplicationShutdown {
  constructor(@Inject(DATABASE) private readonly db: Database.Database) { }

  onApplicationShutdown() { if (this.db.open) this.db.close(); }
}

@Global()
@Module({
  providers: [
    { provide: DATABASE, inject: [APP_CONFIG], useFactory: (config: AppConfig) => openDatabase(config.databaseFile) },
    { provide: TRANSACTION_RUNNER, useClass: SqliteTransactionRunner }, DatabaseLifecycle,
  ],
  exports: [DATABASE, TRANSACTION_RUNNER],
})
export class DatabaseModule { }
