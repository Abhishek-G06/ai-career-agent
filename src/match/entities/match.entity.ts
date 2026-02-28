import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  Index,
} from 'typeorm';

/**
 * Match Entity
 * Stores AI-generated job matches for users
 */
@Entity('matches')
@Index(['userId', 'createdAt'])
@Index(['jobId'])
export class Match {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Column({ type: 'uuid' })
  userId!: string;

  @Column({ type: 'uuid' })
  jobId!: string;

  @Column({ type: 'decimal', precision: 5, scale: 2 })
  score!: number; // Match score 0-100

  @Column({ type: 'text', nullable: true })
  reasoning!: string | null; // AI-generated reasoning

  @Column({ type: 'jsonb', nullable: true })
  metadata!: Record<string, unknown> | null;

  @CreateDateColumn()
  createdAt!: Date;

  @UpdateDateColumn()
  updatedAt!: Date;
}
