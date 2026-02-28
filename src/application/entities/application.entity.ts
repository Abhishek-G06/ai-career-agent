import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  Index,
} from 'typeorm';

export type ApplicationStatus = 'draft' | 'submitted' | 'reviewed' | 'rejected' | 'accepted';

/**
 * Application Entity
 * Stores job applications submitted by users
 */
@Entity('applications')
@Index(['userId', 'createdAt'])
@Index(['jobId'])
@Index(['status'])
export class Application {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Column({ type: 'uuid' })
  userId!: string;

  @Column({ type: 'uuid' })
  jobId!: string;

  @Column({ type: 'enum', enum: ['draft', 'submitted', 'reviewed', 'rejected', 'accepted'], default: 'draft' })
  status!: ApplicationStatus;

  @Column({ type: 'text', nullable: true })
  coverLetter!: string | null;

  @Column({ type: 'text', nullable: true })
  resume!: string | null;

  @Column({ type: 'jsonb', nullable: true })
  metadata!: Record<string, unknown> | null;

  @CreateDateColumn()
  createdAt!: Date;

  @UpdateDateColumn()
  updatedAt!: Date;
}
