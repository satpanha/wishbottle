import { Inject, Injectable } from '@nestjs/common';
import type Database from 'better-sqlite3';
import { DATABASE } from '../common/tokens.js';

export interface TransactionRunner { run<T>(work: () => T): T; }

@Injectable()
export class SqliteTransactionRunner implements TransactionRunner {
  constructor(@Inject(DATABASE) private readonly db: Database.Database) { }

  run<T>(work: () => T): T { return this.db.transaction(work).immediate(); }
}
