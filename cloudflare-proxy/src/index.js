export default {
  async fetch(request) {
    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: corsHeaders() });
    }

    const reqUrl = new URL(request.url);
    const targetParam = reqUrl.searchParams.get('url');
    if (!targetParam) {
      return new Response('Missing ?url= parameter', {
        status: 400,
        headers: corsHeaders(),
      });
    }

    let targetUrl;
    try {
      targetUrl = new URL(targetParam);
    } catch {
      return new Response('Invalid URL', {
        status: 400,
        headers: corsHeaders(),
      });
    }

    if (targetUrl.protocol !== 'http:' && targetUrl.protocol !== 'https:') {
      return new Response('Only http/https allowed', {
        status: 400,
        headers: corsHeaders(),
      });
    }

    const upstreamHeaders = new Headers();
    const range = request.headers.get('Range');
    if (range) upstreamHeaders.set('Range', range);
    upstreamHeaders.set(
      'User-Agent',
      request.headers.get('User-Agent') ||
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
    );
    upstreamHeaders.set('Accept', '*/*');

    let upstream;
    try {
      upstream = await fetch(targetUrl.toString(), {
        method: request.method === 'HEAD' ? 'HEAD' : 'GET',
        headers: upstreamHeaders,
        redirect: 'follow',
      });
    } catch (err) {
      return new Response(`Upstream fetch failed: ${err.message}`, {
        status: 502,
        headers: corsHeaders(),
      });
    }

    const contentType = upstream.headers.get('content-type') || '';
    const finalUrl = upstream.url || targetUrl.toString();
    const isPlaylist =
      contentType.toLowerCase().includes('mpegurl') ||
      contentType.toLowerCase().includes('x-mpegurl') ||
      finalUrl.toLowerCase().split('?')[0].endsWith('.m3u8');

    const responseHeaders = corsHeaders();
    if (contentType) responseHeaders.set('Content-Type', contentType);
    const acceptRanges = upstream.headers.get('accept-ranges');
    if (acceptRanges) responseHeaders.set('Accept-Ranges', acceptRanges);
    const contentRange = upstream.headers.get('content-range');
    if (contentRange) responseHeaders.set('Content-Range', contentRange);
    responseHeaders.set('Cache-Control', isPlaylist ? 'no-cache' : 'public, max-age=30');

    if (request.method === 'HEAD') {
      return new Response(null, {
        status: upstream.status,
        headers: responseHeaders,
      });
    }

    if (isPlaylist) {
      const body = await upstream.text();
      const rewritten = rewritePlaylist(body, finalUrl, reqUrl.origin);
      responseHeaders.set('Content-Type', 'application/vnd.apple.mpegurl');
      return new Response(rewritten, {
        status: upstream.status,
        headers: responseHeaders,
      });
    }

    return new Response(upstream.body, {
      status: upstream.status,
      headers: responseHeaders,
    });
  },
};

function corsHeaders() {
  return new Headers({
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, HEAD, OPTIONS',
    'Access-Control-Allow-Headers': '*',
    'Access-Control-Expose-Headers': 'Content-Length, Content-Range, Accept-Ranges',
  });
}

function rewritePlaylist(content, baseUrl, proxyOrigin) {
  const wrap = (raw) => {
    try {
      const resolved = new URL(raw.trim(), baseUrl).toString();
      return `${proxyOrigin}/?url=${encodeURIComponent(resolved)}`;
    } catch {
      return raw;
    }
  };

  return content
    .split(/\r?\n/)
    .map((line) => {
      const trimmed = line.trim();
      if (!trimmed) return line;
      if (trimmed.startsWith('#')) {
        return line.replace(/URI="([^"]+)"/g, (_, uri) => `URI="${wrap(uri)}"`);
      }
      return wrap(trimmed);
    })
    .join('\n');
}
