import videoSizes from './.cloudflare/video-sizes.json';

function matchesIfRange(value, headers) {
  if (!value) return true;
  return value.startsWith('"') ? value === headers.get('etag') : value === headers.get('last-modified');
}

function streamRange(body, start, end) {
  const reader = body.getReader();
  const { readable, writable } = new FixedLengthStream(end - start + 1);
  const writer = writable.getWriter();

  (async () => {
    let offset = 0;
    try {
      while (offset <= end) {
        const { value, done } = await reader.read();
        if (done) break;
        const from = Math.max(0, start - offset);
        const to = Math.min(value.length, end - offset + 1);
        if (to > from) await writer.write(value.subarray(from, to));
        offset += value.length;
      }
      await writer.close();
    } catch (error) {
      await writer.abort(error).catch(() => {});
    } finally {
      await reader.cancel().catch(() => {});
    }
  })();

  return readable;
}

export default {
  async fetch(request, { ASSETS }) {
    const path = new URL(request.url).pathname;
    const range = /^bytes=(\d*)-(\d*)$/i.exec(request.headers.get('range') ?? '');
    const size = videoSizes[path];
    if (request.method !== 'GET' || !size || !range || !(range[1] || range[2])) {
      return ASSETS.fetch(request);
    }

    const assetRequest = new Request(request);
    assetRequest.headers.delete('range');
    assetRequest.headers.delete('if-range');
    const asset = await ASSETS.fetch(assetRequest);
    if (asset.status !== 200 || !asset.body || !matchesIfRange(request.headers.get('if-range'), asset.headers)) {
      return asset;
    }

    const start = range[1] ? Number(range[1]) : Math.max(0, size - Number(range[2]));
    const end = range[1] && range[2] ? Math.min(size - 1, Number(range[2])) : size - 1;
    if (start >= size || start > end) {
      await asset.body.cancel();
      return new Response(null, { status: 416, headers: { 'Content-Range': `bytes */${size}` } });
    }

    const headers = new Headers(asset.headers);
    headers.set('Accept-Ranges', 'bytes');
    headers.set('Content-Range', `bytes ${start}-${end}/${size}`);
    headers.delete('Content-Length');
    return new Response(streamRange(asset.body, start, end), { status: 206, headers });
  },
};
