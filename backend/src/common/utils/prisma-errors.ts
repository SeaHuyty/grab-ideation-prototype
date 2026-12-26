import { Prisma } from '../../generated/prisma/client.js';

const hasCode = (error: unknown, code: string) =>
  error instanceof Prisma.PrismaClientKnownRequestError && error.code === code;

export const isUniqueConflict = (error: unknown) => hasCode(error, 'P2002');

export const isRecordNotFound = (error: unknown) => hasCode(error, 'P2025');
