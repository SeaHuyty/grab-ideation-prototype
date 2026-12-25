import { ConflictException, Injectable } from '@nestjs/common';
import { PasswordHasher } from '@nestjs/authentication';
import { normalizeEmail } from '../../common/utils/normalize-email.js';
import { PrismaService } from '../../core/database/prisma.service.js';
import { AdminRole, Prisma } from '../../generated/prisma/client.js';
import type { CreateAdminDto } from './dto/create-admin.dto.js';

// Never includes the password hash, so it can't leak into a response.
const adminFields = {
  id: true,
  email: true,
  name: true,
  role: true,
} satisfies Prisma.AdminSelect;

export type AdminProfile = Prisma.AdminGetPayload<{
  select: typeof adminFields;
}>;

@Injectable()
export class AdminsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly passwordHasher: PasswordHasher,
  ) {}

  findById(id: string): Promise<AdminProfile | null> {
    return this.prisma.admin.findUnique({ where: { id }, select: adminFields });
  }

  /** For checking a password only. Everything else should use `findById()`. */
  async findCredentials(
    email: string,
  ): Promise<{ admin: AdminProfile; passwordHash: string } | null> {
    const found = await this.prisma.admin.findUnique({
      where: { email: normalizeEmail(email) },
      select: { ...adminFields, passwordHash: true },
    });
    if (!found) return null;

    const { passwordHash, ...admin } = found;
    return { admin, passwordHash };
  }

  async hasSuperAdmin(): Promise<boolean> {
    const count = await this.prisma.admin.count({
      where: { role: AdminRole.SUPER_ADMIN },
    });
    return count > 0;
  }

  /** The role is a separate argument so that it never comes from a request body. */
  async create(
    { email, name, password }: CreateAdminDto,
    role: AdminRole = AdminRole.ADMIN,
  ): Promise<AdminProfile> {
    const passwordHash = await this.passwordHasher.hash(password);
    try {
      return await this.prisma.admin.create({
        data: { email: normalizeEmail(email), name, passwordHash, role },
        select: adminFields,
      });
    } catch (error) {
      if (
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === 'P2002'
      ) {
        throw new ConflictException('An admin with this email already exists');
      }
      throw error;
    }
  }
}
