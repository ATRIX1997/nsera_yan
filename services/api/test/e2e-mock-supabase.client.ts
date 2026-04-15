import { randomUUID } from 'crypto';
import type { SupabaseClient } from '@supabase/supabase-js';

/** État minimal pour les e2e sans Postgres (remplace `SUPABASE_ADMIN_CLIENT`). */

type DestRow = {
  id: string;
  user_id: string;
  name: string;
  address_text: string | null;
  lng: number;
  lat: number;
  created_at: string;
};

type MockTrip = {
  id: string;
  user_id: string;
  destination_id: string;
  safety_margin_minutes: number;
  status: string;
  started_at: string;
  expected_arrival_at: string | null;
  closed_at: string | null;
  safety_escalation_deadline_at: string | null;
  metadata: Record<string, unknown>;
};

type ContactRow = {
  id: string;
  user_id: string;
  display_name: string;
  phone_e164: string;
  preferred_channel: string;
  created_at: string;
};

type DeviceRow = {
  user_id: string;
  fcm_token: string;
  platform: string | null;
  updated_at: string;
};

type TripEventRow = {
  trip_id: string;
  type: string;
  payload: Record<string, unknown>;
};

type OutboundRow = {
  id: string;
  trip_id: string;
  channel: string;
  body: string;
  status: string;
  provider_message_id: string | null;
  message_kind: string | null;
  recipient_e164: string | null;
  created_at: string;
};

function userList<T>(m: Map<string, T[]>, uid: string): T[] {
  let a = m.get(uid);
  if (!a) {
    a = [];
    m.set(uid, a);
  }
  return a;
}

interface ChainCtx {
  table: string;
  op: 'select' | 'insert' | 'update' | 'delete' | 'upsert' | null;
  row: Record<string, unknown> | null;
  filters: [string, unknown][];
  inFilters: [string, unknown[]][];
  /** `.not(col, 'is', null)` */
  notNullCols: string[];
  /** `.lte(col, val)` — comparaison lexicographique ISO. */
  lteFilters: [string, string][];
  order: { col: string; ascending: boolean } | null;
  selectCols: string;
  upsertOnConflict: string | null;
  range: [number, number] | null;
  limitVal: number | null;
  countExact: boolean;
}

function applyQueryFilters<T extends Record<string, unknown>>(rows: T[], ctx: ChainCtx): T[] {
  return rows.filter((r) => {
    for (const col of ctx.notNullCols) {
      const v = r[col];
      if (v === null || v === undefined || v === '') {
        return false;
      }
    }
    for (const [k, max] of ctx.lteFilters) {
      const v = r[k];
      if (v === null || v === undefined) {
        return false;
      }
      if (String(v) > max) {
        return false;
      }
    }
    for (const [k, v] of ctx.filters) {
      if (r[k] !== v) {
        return false;
      }
    }
    for (const [k, vals] of ctx.inFilters) {
      if (!vals.includes(r[k])) {
        return false;
      }
    }
    return true;
  });
}

function sortInPlace<T>(rows: T[], col: string, ascending: boolean) {
  rows.sort((a, b) => {
    const av = String((a as Record<string, unknown>)[col] ?? '');
    const bv = String((b as Record<string, unknown>)[col] ?? '');
    const c = av < bv ? -1 : av > bv ? 1 : 0;
    return ascending ? c : -c;
  });
}

type MockResponse = { data: unknown; error: unknown; count?: number };

export function createE2eMockSupabaseAdminClient(): SupabaseClient {
  const destinationsByUser = new Map<string, DestRow[]>();
  const tripsByUser = new Map<string, MockTrip[]>();
  const contactsByUser = new Map<string, ContactRow[]>();
  const deviceRows: DeviceRow[] = [];
  const tripEvents: TripEventRow[] = [];
  const outboundRows: OutboundRow[] = [];

  const rpc = async (fn: string, params: Record<string, unknown>) => {
    if (fn === 'nsera_destination_insert') {
      const uid = params.p_user_id as string;
      const id = randomUUID();
      const created_at = new Date().toISOString();
      const row: DestRow = {
        id,
        user_id: uid,
        name: params.p_name as string,
        address_text: (params.p_address_text as string | null) ?? null,
        lng: params.p_lng as number,
        lat: params.p_lat as number,
        created_at,
      };
      userList(destinationsByUser, uid).push(row);
      return { data: [row], error: null };
    }
    if (fn === 'nsera_destination_update') {
      const uid = params.p_user_id as string;
      const id = params.p_id as string;
      const list = userList(destinationsByUser, uid);
      const idx = list.findIndex((d) => d.id === id);
      if (idx < 0) {
        return { data: [], error: null };
      }
      const prev = list[idx];
      const row: DestRow = {
        ...prev,
        name: params.p_name as string,
        lng: params.p_lng as number,
        lat: params.p_lat as number,
        address_text: (params.p_address_text as string | null) ?? null,
      };
      list[idx] = row;
      return { data: [row], error: null };
    }
    return { data: null, error: { message: `rpc inconnu: ${fn}`, code: 'MOCK' } };
  };

  function destinationsForView(uid?: string): DestRow[] {
    if (uid) {
      return [...(destinationsByUser.get(uid) ?? [])];
    }
    const all: DestRow[] = [];
    for (const rows of destinationsByUser.values()) {
      all.push(...rows);
    }
    return all;
  }

  function finish(
    data: unknown,
    error: unknown = null,
    count?: number,
  ): Promise<MockResponse> {
    const r: MockResponse = { data, error };
    if (count !== undefined) {
      r.count = count;
    }
    return Promise.resolve(r);
  }

  function exec(ctx: ChainCtx, mode: 'single' | 'maybe' | 'array'): Promise<MockResponse> {
    const table = ctx.table;
    const filters = ctx.filters;

    if (table === 'v_destinations_latlng' && ctx.op === 'select') {
      const uid = filters.find(([k]) => k === 'user_id')?.[1] as string | undefined;
      let rows = destinationsForView(uid).map((d) => ({ ...d }));
      rows = applyQueryFilters(rows as DestRow[], ctx) as DestRow[];
      if (ctx.order?.col) {
        sortInPlace(rows, ctx.order.col, ctx.order.ascending);
      }
      if (mode === 'single') {
        if (rows.length !== 1) {
          return finish(null, { code: 'PGRST116', message: '0 or many rows' });
        }
        return finish(rows[0], null);
      }
      if (mode === 'maybe') {
        return finish(rows.length ? rows[0] : null, null);
      }
      return finish(rows, null);
    }

    if (table === 'destinations' && ctx.op === 'delete') {
      const uid = filters.find(([k]) => k === 'user_id')?.[1] as string;
      const id = filters.find(([k]) => k === 'id')?.[1] as string;
      const list = destinationsByUser.get(uid) ?? [];
      const idx = list.findIndex((d) => d.id === id);
      if (idx >= 0) {
        list.splice(idx, 1);
        return finish([{ id }], null);
      }
      return finish([], null);
    }

    if (table === 'trips' && ctx.op === 'insert' && ctx.row) {
      const uid = ctx.row.user_id as string;
      const id = randomUUID();
      const started_at = new Date().toISOString();
      const trip: MockTrip = {
        id,
        user_id: uid,
        destination_id: ctx.row.destination_id as string,
        safety_margin_minutes: ctx.row.safety_margin_minutes as number,
        status: ctx.row.status as string,
        started_at,
        expected_arrival_at: (ctx.row.expected_arrival_at as string | null) ?? null,
        closed_at: null,
        safety_escalation_deadline_at:
          (ctx.row.safety_escalation_deadline_at as string | null) ?? null,
        metadata: {},
      };
      userList(tripsByUser, uid).push(trip);
      return finish(trip, null);
    }

    if (table === 'trips' && ctx.op === 'select') {
      const uid = filters.find(([k]) => k === 'user_id')?.[1] as string | undefined;
      let rows: MockTrip[] = uid
        ? [...(tripsByUser.get(uid) ?? [])]
        : ([] as MockTrip[]).concat(...tripsByUser.values());
      rows = applyQueryFilters(rows as MockTrip[], ctx) as MockTrip[];
      if (ctx.order?.col) {
        sortInPlace(rows, ctx.order.col, ctx.order.ascending);
      }
      const total = rows.length;
      if (ctx.range) {
        const [a, b] = ctx.range;
        rows = rows.slice(a, b + 1);
      }
      if (ctx.limitVal != null && mode === 'maybe') {
        rows = rows.slice(0, ctx.limitVal);
      }
      if (mode === 'single') {
        if (rows.length !== 1) {
          return finish(null, { code: 'PGRST116', message: 'trip single' });
        }
        return finish(rows[0], null);
      }
      if (mode === 'maybe') {
        return finish(rows.length ? rows[0] : null, null, ctx.countExact ? total : undefined);
      }
      return finish(rows, null, ctx.countExact ? total : undefined);
    }

    if (table === 'trips' && ctx.op === 'update' && ctx.row) {
      const uid = filters.find(([k]) => k === 'user_id')?.[1] as string;
      const id = filters.find(([k]) => k === 'id')?.[1] as string;
      const list = tripsByUser.get(uid) ?? [];
      const t = list.find((x) => {
        const row = x as unknown as Record<string, unknown>;
        return x.id === id && applyQueryFilters([row], ctx).length === 1;
      });
      if (!t) {
        return finish(null, null);
      }
      Object.assign(t, ctx.row);
      return finish(t, null);
    }

    if (table === 'trip_events' && ctx.op === 'insert' && ctx.row) {
      tripEvents.push({
        trip_id: ctx.row.trip_id as string,
        type: ctx.row.type as string,
        payload: (ctx.row.payload as Record<string, unknown>) ?? {},
      });
      return finish(null, null);
    }

    if (table === 'outbound_messages' && ctx.op === 'insert' && ctx.row) {
      const trip_id = ctx.row.trip_id as string;
      const mk = (ctx.row.message_kind as string | null) ?? null;
      const rec = (ctx.row.recipient_e164 as string | null) ?? null;
      if (
        mk &&
        (mk === 'trip_emergency_alert' || mk === 'arrival_reassurance') &&
        rec
      ) {
        const dup = outboundRows.some(
          (r) =>
            r.trip_id === trip_id &&
            r.recipient_e164 === rec &&
            r.message_kind === mk &&
            ['queued', 'sent', 'delivered'].includes(r.status),
        );
        if (dup) {
          return finish(null, { code: '23505', message: 'duplicate' });
        }
      }
      const id = randomUUID();
      outboundRows.push({
        id,
        trip_id,
        channel: String(ctx.row.channel ?? 'sms'),
        body: String(ctx.row.body ?? ''),
        status: String(ctx.row.status ?? 'queued'),
        provider_message_id: (ctx.row.provider_message_id as string | null) ?? null,
        message_kind: mk,
        recipient_e164: rec,
        created_at: new Date().toISOString(),
      });
      return finish({ id }, null);
    }

    if (table === 'outbound_messages' && ctx.op === 'update' && ctx.row) {
      const sid = filters.find(([k]) => k === 'provider_message_id')?.[1] as string | undefined;
      const idFilter = filters.find(([k]) => k === 'id')?.[1] as string | undefined;
      const updated: { id: string }[] = [];
      for (const r of outboundRows) {
        let match = false;
        if (sid !== undefined && r.provider_message_id === sid) {
          match = true;
        }
        if (idFilter !== undefined && r.id === idFilter) {
          match = true;
        }
        if (match) {
          Object.assign(r, ctx.row);
          updated.push({ id: r.id });
        }
      }
      return finish(updated, null);
    }

    if (table === 'trusted_contacts' && ctx.op === 'insert' && ctx.row) {
      const uid = ctx.row.user_id as string;
      const id = randomUUID();
      const created_at = new Date().toISOString();
      const c: ContactRow = {
        id,
        user_id: uid,
        display_name: ctx.row.display_name as string,
        phone_e164: ctx.row.phone_e164 as string,
        preferred_channel: ctx.row.preferred_channel as string,
        created_at,
      };
      userList(contactsByUser, uid).push(c);
      return finish(c, null);
    }

    if (table === 'trusted_contacts' && ctx.op === 'select') {
      const uid = filters.find(([k]) => k === 'user_id')?.[1] as string | undefined;
      let rows: ContactRow[] = uid
        ? [...(contactsByUser.get(uid) ?? [])]
        : ([] as ContactRow[]).concat(...contactsByUser.values());
      rows = applyQueryFilters(rows as ContactRow[], ctx) as ContactRow[];
      if (ctx.order?.col) {
        sortInPlace(rows, ctx.order.col, ctx.order.ascending);
      }
      if (mode === 'single') {
        if (rows.length !== 1) {
          return finish(null, { code: 'PGRST116', message: 'contact single' });
        }
        return finish(rows[0], null);
      }
      if (mode === 'maybe') {
        return finish(rows.length ? rows[0] : null, null);
      }
      return finish(rows, null);
    }

    if (table === 'trusted_contacts' && ctx.op === 'update' && ctx.row) {
      const uid = filters.find(([k]) => k === 'user_id')?.[1] as string;
      const id = filters.find(([k]) => k === 'id')?.[1] as string;
      const list = contactsByUser.get(uid) ?? [];
      const c = list.find((x) => x.id === id);
      if (!c) {
        return finish(null, null);
      }
      Object.assign(c, ctx.row);
      return finish(c, null);
    }

    if (table === 'trusted_contacts' && ctx.op === 'delete') {
      const uid = filters.find(([k]) => k === 'user_id')?.[1] as string;
      const id = filters.find(([k]) => k === 'id')?.[1] as string;
      const list = contactsByUser.get(uid) ?? [];
      const idx = list.findIndex((c) => c.id === id);
      if (idx >= 0) {
        list.splice(idx, 1);
        return finish([{ id }], null);
      }
      return finish([], null);
    }

    if (table === 'device_tokens' && ctx.op === 'upsert' && ctx.row) {
      const uid = ctx.row.user_id as string;
      const tok = ctx.row.fcm_token as string;
      const updated_at = (ctx.row.updated_at as string) ?? new Date().toISOString();
      const platform = (ctx.row.platform as string | null | undefined) ?? null;
      const i = deviceRows.findIndex((d) => d.user_id === uid && d.fcm_token === tok);
      const row: DeviceRow = { user_id: uid, fcm_token: tok, platform, updated_at };
      if (i >= 0) {
        deviceRows[i] = row;
      } else {
        deviceRows.push(row);
      }
      return finish(row, null);
    }

    if (table === 'device_tokens' && ctx.op === 'select') {
      const uid = filters.find(([k]) => k === 'user_id')?.[1] as string | undefined;
      let rows = uid ? deviceRows.filter((d) => d.user_id === uid) : [...deviceRows];
      rows = applyQueryFilters(rows as DeviceRow[], ctx) as DeviceRow[];
      const projected = rows.map((d) => {
        if (ctx.selectCols === 'fcm_token' || ctx.selectCols.trim() === 'fcm_token') {
          return { fcm_token: d.fcm_token };
        }
        return { ...d };
      });
      if (mode === 'single') {
        if (projected.length !== 1) {
          return finish(null, { code: 'PGRST116', message: 'device_tokens single' });
        }
        return finish(projected[0], null);
      }
      if (mode === 'maybe') {
        return finish(projected.length ? projected[0] : null, null);
      }
      return finish(projected, null);
    }

    if (table === 'device_tokens' && ctx.op === 'delete') {
      const uid = filters.find(([k]) => k === 'user_id')?.[1] as string | undefined;
      const tok = filters.find(([k]) => k === 'fcm_token')?.[1] as string | undefined;
      if (uid === undefined || tok === undefined) {
        return finish([], null);
      }
      const before = deviceRows.length;
      for (let i = deviceRows.length - 1; i >= 0; i--) {
        if (deviceRows[i].user_id === uid && deviceRows[i].fcm_token === tok) {
          deviceRows.splice(i, 1);
        }
      }
      return finish(before > deviceRows.length ? [{ fcm_token: tok }] : [], null);
    }

    return finish(null, { message: `mock: combinaison non gérée ${table}/${ctx.op}`, code: 'MOCK' });
  }

  function chainForTable(table: string) {
    const ctx: ChainCtx = {
      table,
      op: null,
      row: null,
      filters: [],
      inFilters: [],
      notNullCols: [],
      lteFilters: [],
      order: null,
      selectCols: '*',
      upsertOnConflict: null,
      range: null,
      limitVal: null,
      countExact: false,
    };

    const self = {
      insert(row: Record<string, unknown>) {
        ctx.op = 'insert';
        ctx.row = row;
        return self;
      },
      upsert(row: Record<string, unknown>, opts?: { onConflict?: string }) {
        ctx.op = 'upsert';
        ctx.row = row;
        ctx.upsertOnConflict = opts?.onConflict ?? null;
        return self;
      },
      update(row: Record<string, unknown>) {
        ctx.op = 'update';
        ctx.row = row;
        return self;
      },
      delete() {
        ctx.op = 'delete';
        return self;
      },
      select(cols?: string, opts?: { count?: 'exact' }) {
        if (cols) {
          ctx.selectCols = cols;
        }
        if (opts?.count === 'exact') {
          ctx.countExact = true;
        }
        if (ctx.op === 'delete') {
          return {
            then(onF: (v: unknown) => unknown, onR?: (e: unknown) => unknown) {
              return exec(ctx, 'array').then(onF, onR);
            },
          };
        }
        if (ctx.op === null) {
          ctx.op = 'select';
        }
        return self;
      },
      eq(col: string, val: unknown) {
        ctx.filters.push([col, val]);
        return self;
      },
      in(col: string, vals: unknown[]) {
        ctx.inFilters.push([col, vals]);
        return self;
      },
      not(col: string, op: string, val: unknown) {
        if (op === 'is' && val === null) {
          ctx.notNullCols.push(col);
        }
        return self;
      },
      lte(col: string, val: unknown) {
        ctx.lteFilters.push([col, String(val)]);
        return self;
      },
      order(col: string, opts?: { ascending?: boolean }) {
        ctx.order = { col, ascending: opts?.ascending !== false };
        return self;
      },
      range(from: number, to: number) {
        ctx.range = [from, to];
        return self;
      },
      limit(n: number) {
        ctx.limitVal = n;
        return self;
      },
      single() {
        return exec(ctx, 'single');
      },
      maybeSingle() {
        return exec(ctx, 'maybe');
      },
      then(
        onFulfilled?: ((value: unknown) => unknown) | null,
        onRejected?: ((reason: unknown) => unknown) | null,
      ) {
        if (ctx.op === 'select') {
          return exec(ctx, 'array').then(onFulfilled as never, onRejected as never);
        }
        if (ctx.op === 'insert' || ctx.op === 'update' || ctx.op === 'upsert' || ctx.op === 'delete') {
          return exec(ctx, 'array').then(onFulfilled as never, onRejected as never);
        }
        return Promise.resolve({
          data: null,
          error: { message: 'mock Supabase: chaîne await invalide', code: 'MOCK' },
        }).then(onFulfilled as never, onRejected as never);
      },
      catch(onRejected?: (reason: unknown) => unknown) {
        return self.then(null, onRejected);
      },
    };

    return self;
  }

  return {
    rpc,
    from: (t: string) => chainForTable(t),
  } as unknown as SupabaseClient;
}
