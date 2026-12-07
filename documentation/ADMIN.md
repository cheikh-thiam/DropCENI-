# Administration

`/admin` requires an authenticated user and an active `profiles.role = 'admin'` row. The same role is enforced by PostgreSQL RLS and the order-status RPC; hiding a link is not the security boundary.

## Granting the initial operator

1. Create/verify the operator account through Supabase Auth.
2. Identify the matching UUID from the Auth dashboard.
3. An authorized project owner runs a reviewed SQL statement in Supabase SQL Editor:

```sql
update public.profiles
set role = 'admin'
where id = 'OPERATOR_USER_UUID';
```

Do not expose a role-management API to users. Restrict SQL editor/project-owner access and audit operator changes.

The admin overview currently reports user/product/order/store counts. The database policies and RPC enable protected product administration through an authenticated admin client and official status changes through the Edge Function. Full management screens, supplier CRUD, plan editor, support inbox, and audit-log UI remain to be built.
