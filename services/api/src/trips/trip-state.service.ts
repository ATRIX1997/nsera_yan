import { Injectable } from '@nestjs/common';
import { TripStatus } from '../mvp/domain/trip-status.enum';
import { TripPatchAction } from './trip-patch-action.enum';

const ONGOING: ReadonlySet<TripStatus> = new Set([
  TripStatus.ACTIVE,
  TripStatus.ALERT_PENDING,
  TripStatus.ALERT_SENT,
]);

/**
 * Machine à états trajet (REST) : actions PATCH et éligibilité à la complétion utilisateur.
 */
@Injectable()
export class TripStateService {
  /** Statuts considérés comme « trajet en cours » (un seul autorisé par utilisateur). */
  isOngoing(status: TripStatus): boolean {
    return ONGOING.has(status);
  }

  /**
   * Résout une action PATCH vers le prochain statut.
   * @returns `null` si l’action est interdite depuis `current`.
   */
  resolvePatchAction(current: TripStatus, action: TripPatchAction): TripStatus | null {
    switch (action) {
      case TripPatchAction.CANCEL:
        if (current === TripStatus.COMPLETED || current === TripStatus.CANCELLED) {
          return null;
        }
        return TripStatus.CANCELLED;
      case TripPatchAction.ENTER_ALERT_PENDING:
        return current === TripStatus.ACTIVE ? TripStatus.ALERT_PENDING : null;
      case TripPatchAction.ENTER_ALERT_SENT:
        return current === TripStatus.ALERT_PENDING ? TripStatus.ALERT_SENT : null;
      default:
        return null;
    }
  }

  /** L’utilisateur peut confirmer l’arrivée (POST /complete) depuis ces statuts. */
  canUserConfirmArrival(current: TripStatus): boolean {
    return (
      current === TripStatus.ACTIVE ||
      current === TripStatus.ALERT_PENDING ||
      current === TripStatus.ALERT_SENT
    );
  }

  isTerminal(status: TripStatus): boolean {
    return status === TripStatus.COMPLETED || status === TripStatus.CANCELLED;
  }
}
