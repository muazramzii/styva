const backend = 'https://styva-backend-production.up.railway.app';

export async function onRequest({ request }) {
  const incoming = new URL(request.url);
  const upstream = new URL(incoming.pathname + incoming.search, backend);
  const response = await fetch(new Request(upstream, request), { redirect: 'manual' });
  return response;
}
