import { SetMetadata } from '@nestjs/common';

export const ALLOWS_WITHOUT_PROFILE = Symbol('ALLOWS_WITHOUT_PROFILE');

/**
 * Lets a signed-in player without a username use the route or controller. Everything else answers
 * `403 PROFILE_SETUP_REQUIRED` until the "pick your name" step is done (ADR-0031).
 */
export const AllowWithoutProfile = (): MethodDecorator & ClassDecorator => SetMetadata(ALLOWS_WITHOUT_PROFILE, true);
