import { Policy } from '@nestjs/authorization';
import { AdminRole } from '../../generated/prisma/client.js';
import type { AdminProfile } from '../admins/admins.service.js';

/** Test drive events and EV videos are managed by all Grab staff. */
@Policy()
export class TestDrivePolicy {
  manage(user: AdminProfile | null) {
    return (
      user?.role === AdminRole.ADMIN || user?.role === AdminRole.SUPER_ADMIN
    );
  }
}
