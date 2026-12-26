import {
  BadRequestException,
  type CanActivate,
  createParamDecorator,
  type ExecutionContext,
  Injectable,
  NotFoundException,
  UnauthorizedException,
} from '@nestjs/common';
import type { Request } from 'express';
import { z } from 'zod';
import type { Driver } from '../../generated/prisma/client.js';
import { DriversService } from './drivers.service.js';

export const DRIVER_ID_HEADER = 'x-driver-id';

type DriverRequest = Request & { driver?: Driver };

/**
 * Loads the driver named by the `X-Driver-Id` header. In the product the
 * Grab Driver app supplies the ID. The header is not verified, so anyone who
 * can reach the API can act as any driver: prototype use with fake data only.
 */
@Injectable()
export class DriverGuard implements CanActivate {
  constructor(private readonly drivers: DriversService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<DriverRequest>();
    const id = request.headers[DRIVER_ID_HEADER];

    if (id === undefined || id === '') {
      throw new UnauthorizedException('X-Driver-Id header is required');
    }
    if (typeof id !== 'string' || !z.uuid().safeParse(id).success) {
      throw new BadRequestException('X-Driver-Id must be a UUID');
    }

    const driver = await this.drivers.findById(id);
    if (!driver) throw new NotFoundException('Driver not found');

    request.driver = driver;
    return true;
  }
}

/** The driver that `DriverGuard` loaded for this request. */
export const CurrentDriver = createParamDecorator(
  (_: unknown, context: ExecutionContext): Driver =>
    context.switchToHttp().getRequest<DriverRequest>().driver!,
);
