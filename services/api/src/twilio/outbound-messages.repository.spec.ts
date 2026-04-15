import { OutboundMessageKind } from './outbound-message-kind';
import { OutboundMessagesRepository } from './outbound-messages.repository';

describe('OutboundMessagesRepository', () => {
  function repoWithInsertResult(
    first: { data: unknown; error: unknown },
    second?: { data: unknown; error: unknown },
  ) {
    let call = 0;
    const results = [first, second ?? first];
    const client = {
      from: jest.fn().mockReturnValue({
        insert: jest.fn().mockReturnValue({
          select: jest.fn().mockReturnValue({
            single: jest.fn().mockImplementation(() => {
              const r = results[Math.min(call++, results.length - 1)];
              return Promise.resolve(r);
            }),
          }),
        }),
        update: jest.fn().mockReturnValue({
          eq: jest.fn().mockReturnValue({
            select: jest.fn().mockResolvedValue({ data: [{ id: 'u1' }], error: null }),
          }),
        }),
      }),
    };
    const r = new OutboundMessagesRepository(client as never);
    return { r, client };
  }

  it('tryInsertQueuedSms retourne duplicate sur code 23505', async () => {
    const { r } = repoWithInsertResult({
      data: null,
      error: { code: '23505', message: 'unique' },
    });
    const out = await r.tryInsertQueuedSms({
      tripId: 't1',
      messageKind: OutboundMessageKind.TRIP_EMERGENCY_ALERT,
      recipientE164: '+1',
      body: 'x',
    });
    expect(out).toBe('duplicate');
  });

  it('updateStatusByProviderMessageId retourne le nombre de lignes', async () => {
    const client = {
      from: jest.fn().mockReturnValue({
        update: jest.fn().mockReturnValue({
          eq: jest.fn().mockReturnValue({
            select: jest.fn().mockResolvedValue({
              data: [{ id: 'a' }, { id: 'b' }],
              error: null,
            }),
          }),
        }),
      }),
    };
    const r = new OutboundMessagesRepository(client as never);
    const n = await r.updateStatusByProviderMessageId('SM123', 'delivered');
    expect(n).toBe(2);
  });
});
