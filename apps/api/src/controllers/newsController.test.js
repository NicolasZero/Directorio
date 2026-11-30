import assert from 'node:assert/strict'
import test from 'node:test'
import { getNewsInput } from './newsController.js'

const newsInput = (content) => getNewsInput({
  title: 'Noticia de prueba',
  summary: 'Resumen de prueba',
  content,
})

test('preserves trusted video embeds when sanitizing news content', () => {
  const news = newsInput('<iframe src="https://www.youtube-nocookie.com/embed/abcdefghijk"></iframe>')

  assert.ok(news)
  assert.match(news.content, /<iframe[^>]+src="https:\/\/www\.youtube-nocookie\.com\/embed\/abcdefghijk"/)
  assert.match(news.content, /data-embed-provider="video"/)
})

test('preserves social media embeds and native media players', () => {
  const facebookUrl = new URL('https://www.facebook.com/plugins/video.php')
  facebookUrl.searchParams.set('href', 'https://www.facebook.com/watch/?v=123456')
  const news = newsInput([
    '<iframe src="https://www.instagram.com/reel/ABC123_/embed/"></iframe>',
    `<iframe src="${facebookUrl.href}"></iframe>`,
    '<audio src="https://media.example/audio.mp3" controls=""></audio>',
  ].join(''))

  assert.ok(news)
  assert.match(news.content, /data-embed-provider="instagram"/)
  assert.match(news.content, /data-embed-provider="facebook-video"/)
  assert.match(news.content, /<audio[^>]+src="https:\/\/media\.example\/audio\.mp3"[^>]*controls/)
})

test('rejects unsafe iframes without rejecting accompanying article text', () => {
  const news = newsInput('Texto del artículo<iframe src="https://evil.example/embed"></iframe>')

  assert.ok(news)
  assert.doesNotMatch(news.content, /<iframe/)
  assert.match(news.content, /Texto del artículo/)
})

test('accepts news content consisting only of a playable media element', () => {
  const news = newsInput('<video src="https://media.example/video.mp4" controls=""></video>')

  assert.ok(news)
  assert.match(news.content, /<video[^>]+src="https:\/\/media\.example\/video\.mp4"/)
})

test('allows at most five article and carousel images combined', () => {
  const contentImages = Array.from({ length: 3 }, (_, index) => (
    `<img src="https://media.example/content-${index}.jpg">`
  )).join('')
  const atLimit = getNewsInput({
    title: 'Noticia de prueba',
    summary: 'Resumen de prueba',
    content: `Texto${contentImages}`,
    carouselImages: ['https://media.example/carousel-1.jpg', 'https://media.example/carousel-2.jpg'],
  })

  assert.ok(atLimit)
  assert.equal(atLimit.carouselImages.length, 2)

  const overLimit = getNewsInput({
    title: 'Noticia de prueba',
    summary: 'Resumen de prueba',
    content: `Texto${contentImages}`,
    carouselImages: ['https://media.example/carousel-1.jpg', 'https://media.example/carousel-2.jpg', 'https://media.example/carousel-3.jpg'],
  })

  assert.equal(overLimit, null)
})

test('rejects unsafe carousel image URLs', () => {
  assert.equal(getNewsInput({
    title: 'Noticia de prueba',
    summary: 'Resumen de prueba',
    content: 'Texto',
    carouselImages: ['javascript:alert(1)'],
  }), null)
})
