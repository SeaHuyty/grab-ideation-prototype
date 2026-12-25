import { Policy } from '@nestjs/authorization';
import { AdminRole } from '../../generated/prisma/client.js';
import type { AdminProfile } from './admins.service.js';

@Policy()
export class AdminPolicy {
  create(user: AdminProfile | null) {
    return user?.role === AdminRole.SUPER_ADMIN;
  }
}
