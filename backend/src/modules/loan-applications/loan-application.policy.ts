import { Policy } from '@nestjs/authorization';
import { AdminRole } from '../../generated/prisma/client.js';
import type { AdminProfile } from '../admins/admins.service.js';

/** Applications are reviewed by all Grab staff. */
@Policy()
export class LoanApplicationPolicy {
  review(user: AdminProfile | null) {
    return (
      user?.role === AdminRole.ADMIN || user?.role === AdminRole.SUPER_ADMIN
    );
  }
}
