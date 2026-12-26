import { Policy } from '@nestjs/authorization';
import { AdminRole } from '../../generated/prisma/client.js';
import type { AdminProfile } from '../admins/admins.service.js';

/** Companies and their vehicles are managed by all Grab staff. */
@Policy()
export class PartnerCompanyPolicy {
  manage(user: AdminProfile | null) {
    return (
      user?.role === AdminRole.ADMIN || user?.role === AdminRole.SUPER_ADMIN
    );
  }
}
