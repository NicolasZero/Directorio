import query from '../database/postgre.js'
import sanitizeHtml from 'sanitize-html'

const newsHtmlOptions = {
  allowedTags: ['p', 'br', 'strong', 'b', 'em', 'i', 'u', 's', 'h2', 'h3', 'ul', 'ol', 'li', 'blockquote', 'a', 'span', 'div', 'img', 'video', 'audio', 'iframe'],
  allowedAttributes: {
    a: ['href'],
    img: ['src', 'alt', 'style'],
    video: ['src', 'controls'],
    audio: ['src', 'controls'],
    iframe: ['src', 'title', 'allow', 'allowfullscreen', 'loading', 'data-embed-provider'],
    p: ['style'],
    h2: ['style'],
    h3: ['style'],
    blockquote: ['style'],
    span: ['style'],
    div: ['style'],
  },
  allowedStyles: {
    '*': {
      color: [/^(#[\da-f]{3,8}|[a-z]{3,20}|rgba?\([\d.,%\s]+\))$/i],
      'font-size': [/^(8|9|1\d|2\d|3\d|4[0-8])px$/],
      'text-align': [/^(left|center|right|justify)$/],
    },
  },
  allowedSchemes: ['http', 'https', 'mailto'],
  allowProtocolRelative: false,
  allowRelativeUrls: true,
  allowedIframeHostnames: [
    'www.youtube-nocookie.com',
    'player.vimeo.com',
    'www.dailymotion.com',
    'www.instagram.com',
    'www.facebook.com',
  ],
  transformTags: {
    iframe: (_tagName, attributes) => {
      const embed = getSafeNewsEmbed(attributes.src)
      return embed
        ? {
            tagName: 'iframe',
            attribs: {
              src: embed.src,
              title: embed.provider === 'instagram'
                ? 'Publicación de Instagram'
                : embed.provider.startsWith('facebook')
                  ? 'Publicación de Facebook'
                  : 'Reproductor de video',
              allow: 'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share',
              allowfullscreen: '',
              loading: 'lazy',
              'data-embed-provider': embed.provider,
            },
          }
        : { tagName: 'span', attribs: {} }
    },
  },
}

function getSafeNewsEmbed(value) {
  if (typeof value !== 'string') return null

  let url
  try {
    url = new URL(value)
    if (url.protocol !== 'https:') return null
  } catch {
    return null
  }

  const hostname = url.hostname.toLowerCase()
  const youtubeId = url.pathname.match(/^\/embed\/([\w-]{11})$/)
  if (hostname === 'www.youtube-nocookie.com' && youtubeId) {
    return { src: `https://www.youtube-nocookie.com/embed/${youtubeId[1]}`, provider: 'video' }
  }

  const vimeoId = url.pathname.match(/^\/video\/(\d{1,12})$/)
  if (hostname === 'player.vimeo.com' && vimeoId) {
    const privateHash = url.searchParams.get('h')
    if ([...url.searchParams.keys()].some((key) => key !== 'h')) return null
    if (privateHash && !/^[\da-z]{6,32}$/i.test(privateHash)) return null
    const hashQuery = privateHash ? `?h=${encodeURIComponent(privateHash)}` : ''
    return { src: `https://player.vimeo.com/video/${vimeoId[1]}${hashQuery}`, provider: 'video' }
  }

  const dailymotionId = url.pathname.match(/^\/embed\/video\/([a-z\d]{1,32})$/i)
  if (hostname === 'www.dailymotion.com' && dailymotionId) {
    return { src: `https://www.dailymotion.com/embed/video/${dailymotionId[1]}`, provider: 'video' }
  }

  const instagramId = url.pathname.match(/^\/(p|reel|tv)\/([\w-]{1,32})\/embed\/$/)
  if (hostname === 'www.instagram.com' && instagramId) {
    return {
      src: `https://www.instagram.com/${instagramId[1]}/${instagramId[2]}/embed/`,
      provider: 'instagram',
    }
  }

  if (hostname === 'www.facebook.com' && /^\/plugins\/(video|post)\.php$/.test(url.pathname)) {
    const originalUrl = url.searchParams.get('href')
    if (!originalUrl || [...url.searchParams.keys()].some((key) => !['href', 'show_text'].includes(key))) return null

    let original
    try {
      original = new URL(originalUrl)
      if (original.protocol !== 'https:') return null
    } catch {
      return null
    }

    const facebookHosts = ['facebook.com', 'www.facebook.com', 'm.facebook.com', 'web.facebook.com', 'fb.watch', 'www.fb.watch']
    if (!facebookHosts.includes(original.hostname.toLowerCase())) return null
    const segments = original.pathname.split('/').filter(Boolean)
    const isVideo = original.hostname.toLowerCase().endsWith('fb.watch')
      || (segments[0] === 'watch' && Boolean(original.searchParams.get('v')))
      || (['reel', 'reels'].includes(segments[0]) && Boolean(segments[1]))
      || (segments[0] === 'share' && ['v', 'r'].includes(segments[1]) && Boolean(segments[2]))
      || (segments.includes('videos') && Boolean(segments[segments.indexOf('videos') + 1]))
    const isPost = segments.includes('posts')
      || (segments[0] === 'share' && segments[1] === 'p' && Boolean(segments[2]))
      || (segments[0] === 'permalink.php' && Boolean(original.searchParams.get('story_fbid')))
      || (segments[0] === 'photo.php' && Boolean(original.searchParams.get('fbid')))
      || (segments[0] === 'photos' && segments.length > 1)
    const pluginType = url.pathname.endsWith('/video.php') ? 'video' : 'post'
    if ((pluginType === 'video' && !isVideo) || (pluginType === 'post' && !isPost)) return null

    const embed = new URL(`https://www.facebook.com/plugins/${pluginType}.php`)
    embed.searchParams.set('href', original.href)
    if (pluginType === 'post') embed.searchParams.set('show_text', 'true')
    return { src: embed.href, provider: `facebook-${pluginType}` }
  }

  return null
}

const isValidDate = (value) => {
  if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(value)) return false

  const date = new Date(`${value}T00:00:00.000Z`)
  return !Number.isNaN(date.getTime()) && date.toISOString().slice(0, 10) === value
}

const isSafeNewsImageUrl = (value) => {
  const imageUrl = value.trim()
  if (imageUrl.startsWith('/') && !imageUrl.startsWith('//')) return true

  try {
    return ['http:', 'https:'].includes(new URL(imageUrl).protocol)
  } catch {
    return false
  }
}

export const getNewsInput = (body) => {
  const {
    title,
    summary,
    content,
    category = 'General',
    image = '',
    carouselImages = [],
    publishedAt = null,
    status = null,
  } = body || {}

  if (
    typeof title !== 'string' ||
    !title.trim() ||
    typeof summary !== 'string' ||
    !summary.trim() ||
    typeof content !== 'string' ||
    !content.trim() ||
    typeof category !== 'string' ||
    (image !== null && typeof image !== 'string') ||
    !Array.isArray(carouselImages) ||
    carouselImages.some((carouselImage) => (
      typeof carouselImage !== 'string' ||
      !carouselImage.trim() ||
      !isSafeNewsImageUrl(carouselImage)
    )) ||
    (publishedAt !== null && !isValidDate(publishedAt)) ||
    (status !== null && !['Borrador', 'Publicado'].includes(status))
  ) {
    return null
  }

  const cleanContent = sanitizeHtml(content.trim(), newsHtmlOptions)
  const cleanCarouselImages = carouselImages.map((carouselImage) => carouselImage.trim())
  const contentImageCount = (cleanContent.match(/<img\b/gi) || []).length
  if (contentImageCount + cleanCarouselImages.length > 5) return null

  const hasText = cleanContent.replace(/<[^>]*>/g, '').trim()
  const hasPlayableMedia = /<(?:video|audio|iframe)\b[^>]*\bsrc="[^"]+"/i.test(cleanContent)
  if (!hasText && !hasPlayableMedia) return null

  return {
    title: title.trim(),
    summary: summary.trim(),
    content: cleanContent,
    category: category.trim() || 'General',
    image: typeof image === 'string' ? image.trim() || null : null,
    carouselImages: cleanCarouselImages,
    publishedAt,
    status,
  }
}

export const getNews = async (request, reply) => {
  const { limit, page = '1' } = request.query || {}
  const parsedPage = Number.parseInt(page, 10)
  const parsedLimit = limit === undefined ? null : Number.parseInt(limit, 10)

  if (
    !Number.isInteger(parsedPage) ||
    parsedPage < 1 ||
    (limit !== undefined && (!Number.isInteger(parsedLimit) || parsedLimit < 1))
  ) {
    return reply.code(400).send({ status: 'failed', error: 'Parámetros de paginación inválidos.' })
  }

  try {
    const values = []
    const conditions = request.newsRole ? '' : "WHERE status = 'Publicado'"
    let pagination = ''

    if (parsedLimit !== null) {
      const safeLimit = Math.min(parsedLimit, 100)
      values.push(safeLimit, (parsedPage - 1) * safeLimit)
      pagination = 'LIMIT $1 OFFSET $2'
    }

    const result = await query(
      `SELECT id, title, summary, content, category, image, carousel_images, status, published_at, created_at, updated_at
       FROM news
       ${conditions}
       ORDER BY published_at DESC NULLS LAST, created_at DESC
       ${pagination}`,
      values
    )

    return reply.code(200).send({ status: 'OK', data: result.rows })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudieron cargar las noticias.' })
  }
}

export const getNewsById = async (request, reply) => {
  const { id } = request.params

  try {
    const result = await query(
      `SELECT id, title, summary, content, category, image, carousel_images, status, published_at, created_at, updated_at
       FROM news
       WHERE id = $1
         AND ($2::boolean OR status = 'Publicado')`,
      [id, Boolean(request.newsRole)]
    )

    if (result.rowCount === 0) {
      return reply.code(404).send({ status: 'NOT_FOUND', error: 'Noticia no encontrada.' })
    }

    return reply.code(200).send({ status: 'OK', data: result.rows[0] })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudo cargar la noticia.' })
  }
}

export const createNews = async (request, reply) => {
  const news = getNewsInput(request.body)

  if (!news) {
    return reply.code(400).send({
      status: 'BAD_REQUEST',
      error: 'Revisa los campos obligatorios, la fecha y el límite de 5 imágenes entre el contenido y el carrusel.',
    })
  }

  try {
    const result = await query(
      `INSERT INTO news (title, summary, content, category, image, carousel_images, status, published_at)
       VALUES ($1, $2, $3, $4, $5, $6::text[], 'Borrador', COALESCE($7::date, CURRENT_DATE))
       RETURNING id`,
      [news.title, news.summary, news.content, news.category, news.image, news.carouselImages, news.publishedAt]
    )

    return reply.code(201).send({ status: 'CREATED', id: result.rows[0].id })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudo crear la noticia.' })
  }
}

export const updateNews = async (request, reply) => {
  const { id } = request.params
  const news = getNewsInput(request.body)

  if (!news) {
    return reply.code(400).send({
      status: 'BAD_REQUEST',
      error: 'Revisa los campos obligatorios, la fecha y el límite de 5 imágenes entre el contenido y el carrusel.',
    })
  }

  try {
    const result = await query(
      `UPDATE news
       SET title = $1,
           summary = $2,
           content = $3,
           category = $4,
           image = $5,
           carousel_images = $6::text[],
           status = COALESCE($8, status),
           published_at = $7::date,
           updated_at = NOW()
       WHERE id = $9`,
      [
        news.title,
        news.summary,
        news.content,
        news.category,
        news.image,
        news.carouselImages,
        news.publishedAt,
        news.status,
        id,
      ]
    )

    if (result.rowCount === 0) {
      return reply.code(404).send({ status: 'NOT_FOUND', error: 'Noticia no encontrada.' })
    }

    return reply.code(200).send({ status: 'OK', message: 'Noticia actualizada correctamente.' })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudo actualizar la noticia.' })
  }
}

export const publishNews = async (request, reply) => {
  if (request.authRole !== 'Noticia') {
    return reply.code(403).send({
      status: 'failed',
      error: 'No tienes permisos para publicar noticias.',
    })
  }

  const { id } = request.params

  try {
    const result = await query(
      `UPDATE news
       SET status = 'Publicado',
           updated_at = NOW()
       WHERE id = $1 AND status = 'Borrador'
       RETURNING id`,
      [id]
    )

    if (result.rowCount === 0) {
      return reply.code(404).send({
        status: 'NOT_FOUND',
        error: 'No se encontró un borrador para publicar.',
      })
    }

    return reply.code(200).send({ status: 'OK', message: 'Noticia publicada correctamente.' })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudo publicar la noticia.' })
  }
}

export const unpublishNews = async (request, reply) => {
  if (!['Administrador', 'Noticia'].includes(request.newsRole)) {
    return reply.code(403).send({
      status: 'failed',
      error: 'No tienes permisos para despublicar noticias.',
    })
  }

  const { id } = request.params

  try {
    const result = await query(
      `UPDATE news
       SET status = 'Borrador',
           updated_at = NOW()
       WHERE id = $1 AND status = 'Publicado'
       RETURNING id`,
      [id]
    )

    if (result.rowCount === 0) {
      return reply.code(404).send({
        status: 'NOT_FOUND',
        error: 'No se encontró una noticia publicada para despublicar.',
      })
    }

    return reply.code(200).send({ status: 'OK', message: 'Noticia despublicada correctamente.' })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudo despublicar la noticia.' })
  }
}

export const deleteNews = async (request, reply) => {
  const { id } = request.params

  try {
    const result = await query(
      `DELETE FROM news
       WHERE id = $1`,
      [id]
    )

    if (result.rowCount === 0) {
      return reply.code(404).send({ status: 'NOT_FOUND', error: 'Noticia no encontrada.' })
    }

    return reply.code(200).send({ status: 'OK', message: 'Noticia eliminada correctamente.' })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudo eliminar la noticia.' })
  }
}
