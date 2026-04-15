import { TripStatus } from '../mvp/domain/trip-status.enum';
import { TripPatchAction } from './trip-patch-action.enum';
import { TripStateService } from './trip-state.service';

describe('TripStateService', () => {
  const svc = new TripStateService();

  describe('resolvePatchAction', () => {
    it('cancel depuis active / alert_pending / alert_sent', () => {
      expect(svc.resolvePatchAction(TripStatus.ACTIVE, TripPatchAction.CANCEL)).toBe(
        TripStatus.CANCELLED,
      );
      expect(svc.resolvePatchAction(TripStatus.ALERT_PENDING, TripPatchAction.CANCEL)).toBe(
        TripStatus.CANCELLED,
      );
      expect(svc.resolvePatchAction(TripStatus.ALERT_SENT, TripPatchAction.CANCEL)).toBe(
        TripStatus.CANCELLED,
      );
    });

    it('refuse cancel depuis completed ou cancelled', () => {
      expect(svc.resolvePatchAction(TripStatus.COMPLETED, TripPatchAction.CANCEL)).toBeNull();
      expect(svc.resolvePatchAction(TripStatus.CANCELLED, TripPatchAction.CANCEL)).toBeNull();
    });

    it('enter_alert_pending uniquement depuis active', () => {
      expect(
        svc.resolvePatchAction(TripStatus.ACTIVE, TripPatchAction.ENTER_ALERT_PENDING),
      ).toBe(TripStatus.ALERT_PENDING);
      expect(
        svc.resolvePatchAction(TripStatus.ALERT_PENDING, TripPatchAction.ENTER_ALERT_PENDING),
      ).toBeNull();
    });

    it('enter_alert_sent uniquement depuis alert_pending', () => {
      expect(
        svc.resolvePatchAction(TripStatus.ALERT_PENDING, TripPatchAction.ENTER_ALERT_SENT),
      ).toBe(TripStatus.ALERT_SENT);
      expect(
        svc.resolvePatchAction(TripStatus.ACTIVE, TripPatchAction.ENTER_ALERT_SENT),
      ).toBeNull();
    });
  });

  describe('canUserConfirmArrival', () => {
    it('autorise active, alert_pending, alert_sent', () => {
      expect(svc.canUserConfirmArrival(TripStatus.ACTIVE)).toBe(true);
      expect(svc.canUserConfirmArrival(TripStatus.ALERT_PENDING)).toBe(true);
      expect(svc.canUserConfirmArrival(TripStatus.ALERT_SENT)).toBe(true);
    });

    it('refuse draft, completed, cancelled', () => {
      expect(svc.canUserConfirmArrival(TripStatus.DRAFT)).toBe(false);
      expect(svc.canUserConfirmArrival(TripStatus.COMPLETED)).toBe(false);
      expect(svc.canUserConfirmArrival(TripStatus.CANCELLED)).toBe(false);
    });
  });
});
