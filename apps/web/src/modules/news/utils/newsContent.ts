const allowedTags = new Set([
  'P', 'BR', 'STRONG', 'B', 'EM', 'I', 'U', 'S', 'H2', 'H3', 'UL', 'OL',
  'LI', 'BLOCKQUOTE', 'A', 'SPAN', 'DIV', 'IMG', 'VIDEO', 'AUDIO', 'IFRAME',
])
const dangerousTags = new Set(['SCRIPT', 'STYLE', 'OBJECT', 'SVG', 'MATH', 'FORM'])
const colorPattern = /^(#[\da-f]{3,8}|[a-z]{3,20}|rgba?\([\d.,%\s]+\))$/i

export function getNewsEmbedUrl(value: string) {
  let url: URL
  try {
    url = new URL(value)
    if (url.protocol !== 'http:' && url.protocol !== 'https:') return null
  } catch {
    return null
  }

  const hostname = url.hostname.toLowerCase()
  const segments = url.pathname.split('/').filter(Boolean)

  if (['youtube.com', 'www.youtube.com', 'm.youtube.com', 'music.youtube.com', 'youtu.be', 'www.youtu.be', 'youtube-nocookie.com', 'www.youtube-nocookie.com'].includes(hostname)) {
    let videoId: string | undefined
    if (hostname.endsWith('youtu.be')) {
      videoId = segments[0]
    } else if (hostname.endsWith('youtube-nocookie.com')) {
      videoId = segments[0] === 'embed' ? segments[1] : undefined
    } else if (segments[0] === 'watch') {
      videoId = url.searchParams.get('v') ?? undefined
    } else if (['embed', 'shorts', 'live', 'v'].includes(segments[0] ?? '')) {
      videoId = segments[1]
    }

    return videoId && /^[\w-]{11}$/.test(videoId)
      ? `https://www.youtube-nocookie.com/embed/${videoId}`
      : null
  }

  if (['vimeo.com', 'www.vimeo.com', 'player.vimeo.com'].includes(hostname)) {
    const videoId = hostname === 'player.vimeo.com'
      ? segments[0] === 'video' ? segments[1] : undefined
      : [...segments].reverse().find((segment) => /^\d+$/.test(segment))
    if (!videoId || !/^\d{1,12}$/.test(videoId)) return null

    const privateHash = url.searchParams.get('h')
      ?? segments.find((segment) => /^[\da-z]{6,32}$/i.test(segment) && segment !== videoId)
    const hashQuery = privateHash && /^[\da-z]{6,32}$/i.test(privateHash)
      ? `?h=${encodeURIComponent(privateHash)}`
      : ''
    return `https://player.vimeo.com/video/${videoId}${hashQuery}`
  }

  if (['dailymotion.com', 'www.dailymotion.com', 'dai.ly', 'www.dai.ly'].includes(hostname)) {
    const videoId = hostname.endsWith('dai.ly')
      ? segments[0]
      : segments[0] === 'video' ? segments[1] : segments[0] === 'embed' && segments[1] === 'video' ? segments[2] : undefined
    return videoId && /^[a-z\d]{1,32}$/i.test(videoId)
      ? `https://www.dailymotion.com/embed/video/${videoId}`
      : null
  }

  if (['instagram.com', 'www.instagram.com', 'm.instagram.com'].includes(hostname)) {
    const type = segments[0]
    const shortcode = segments[1]
    return ['p', 'reel', 'tv'].includes(type ?? '') && shortcode && /^[\w-]{1,32}$/.test(shortcode)
      ? `https://www.instagram.com/${type}/${shortcode}/embed/`
      : null
  }

  if (hostname === 'www.facebook.com' && /^\/plugins\/(video|post)\.php$/.test(url.pathname)) {
    const originalUrl = url.searchParams.get('href')
    if (!originalUrl) return null

    try {
      const original = new URL(originalUrl)
      if (original.hostname === 'www.facebook.com' && /^\/plugins\/(video|post)\.php$/.test(original.pathname)) return null
    } catch {
      return null
    }

    return getNewsEmbedUrl(originalUrl)
  }

  const facebookHosts = ['facebook.com', 'www.facebook.com', 'm.facebook.com', 'web.facebook.com', 'fb.watch', 'www.fb.watch']
  if (facebookHosts.includes(hostname)) {
    const isVideo = hostname.endsWith('fb.watch')
      || (segments[0] === 'watch' && Boolean(url.searchParams.get('v')))
      || (['reel', 'reels'].includes(segments[0] ?? '') && Boolean(segments[1]))
      || (segments[0] === 'share' && ['v', 'r'].includes(segments[1] ?? '') && Boolean(segments[2]))
      || (segments.includes('videos') && Boolean(segments[segments.indexOf('videos') + 1]))
    const isPost = segments.includes('posts')
      || (segments[0] === 'share' && segments[1] === 'p' && Boolean(segments[2]))
      || (segments[0] === 'permalink.php' && Boolean(url.searchParams.get('story_fbid')))
      || (segments[0] === 'photo.php' && Boolean(url.searchParams.get('fbid')))
      || (segments[0] === 'photos' && segments.length > 1)

    if (!isVideo && !isPost) return null

    const embed = new URL(`https://www.facebook.com/plugins/${isVideo ? 'video' : 'post'}.php`)
    embed.searchParams.set('href', url.href)
    if (isPost) embed.searchParams.set('show_text', 'true')
    return embed.href
  }

  return null
}

function isSafeUrl(value: string) {
  const url = value.trim()
  if (url.startsWith('/') && !url.startsWith('//')) return true

  try {
    return ['http:', 'https:', 'mailto:'].includes(new URL(url).protocol)
  } catch {
    return false
  }
}

export function sanitizeNewsHtml(html: string) {
  const document = new DOMParser().parseFromString(html, 'text/html')

  const cleanNode = (node: ChildNode) => {
    if (!(node instanceof Element)) {
      if (node.nodeType !== Node.TEXT_NODE) node.remove()
      return
    }

    if (dangerousTags.has(node.tagName)) {
      node.remove()
      return
    }

    if (node.tagName === 'IFRAME') {
      const embedUrl = getNewsEmbedUrl(node.getAttribute('src') ?? '')
      if (!embedUrl) {
        node.remove()
        return
      }

      Array.from(node.attributes).forEach((attribute) => node.removeAttribute(attribute.name))
      node.replaceChildren()
      node.setAttribute('src', embedUrl)
      const embedHost = new URL(embedUrl).hostname
      const provider = embedHost === 'www.instagram.com'
        ? 'instagram'
        : embedHost === 'www.facebook.com'
          ? embedUrl.includes('/plugins/post.php')
            ? 'facebook-post'
            : 'facebook-video'
          : 'video'
      node.setAttribute('data-embed-provider', provider)
      node.setAttribute('title', provider === 'instagram' ? 'Publicación de Instagram' : provider.startsWith('facebook') ? 'Publicación de Facebook' : 'Reproductor de video')
      node.setAttribute('allow', 'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share')
      node.setAttribute('allowfullscreen', '')
      node.setAttribute('loading', 'lazy')
      return
    }

    Array.from(node.childNodes).forEach(cleanNode)

    if (!allowedTags.has(node.tagName)) {
      node.replaceWith(...Array.from(node.childNodes))
      return
    }

    const style = node.getAttribute('style')
    const safeStyles: string[] = []
    if (style) {
      const color = node instanceof HTMLElement ? node.style.color : ''
      const fontSize = node instanceof HTMLElement ? node.style.fontSize : ''
      const textAlign = node instanceof HTMLElement ? node.style.textAlign : ''
      if (color && colorPattern.test(color)) safeStyles.push(`color: ${color}`)
      if (/^(8|9|1\d|2\d|3\d|4[0-8])px$/.test(fontSize)) safeStyles.push(`font-size: ${fontSize}`)
      if (/^(left|center|right|justify)$/.test(textAlign)) safeStyles.push(`text-align: ${textAlign}`)
    }

    const href = node.getAttribute('href')
    const src = node.getAttribute('src')
    const alt = node.getAttribute('alt')
    Array.from(node.attributes).forEach((attribute) => node.removeAttribute(attribute.name))

    if (node.tagName === 'A' && href && isSafeUrl(href)) node.setAttribute('href', href)
    if (['IMG', 'VIDEO', 'AUDIO'].includes(node.tagName) && src && isSafeUrl(src)) node.setAttribute('src', src)
    if (node.tagName === 'IMG' && alt) node.setAttribute('alt', alt.slice(0, 300))
    if (['VIDEO', 'AUDIO'].includes(node.tagName) && node.hasAttribute('controls')) {
      node.setAttribute('controls', '')
    }
    if (safeStyles.length) node.setAttribute('style', safeStyles.join('; '))
  }

  Array.from(document.body.childNodes).forEach(cleanNode)
  return document.body.innerHTML
}

export function newsHtmlHasText(html: string) {
  const body = new DOMParser().parseFromString(html, 'text/html').body
  return Boolean(body.textContent?.trim() || body.querySelector('video[src], audio[src]'))
}
