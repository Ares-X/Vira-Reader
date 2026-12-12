const language = new URLSearchParams(location.search).get('lang') || navigator.language
if (/^zh(?:-|$)/i.test(language)) {
  document.documentElement.lang = 'zh-CN'
  document.title = 'Vira Reader — 开源 Mac 阅读器'
  const link = document.querySelector('#language')
  link.href = '?lang=en'
  link.lang = 'en'
  link.textContent = 'English'
  for (const el of document.querySelectorAll('[data-zh]')) {
    el.textContent = el.dataset.zh
    if (el.dataset.zhLink) el.href = el.dataset.zhLink
  }
  for (const el of document.querySelectorAll('[data-zh-alt]')) el.alt = el.dataset.zhAlt
  for (const el of document.querySelectorAll('dialog button')) el.setAttribute('aria-label', '关闭')
}

for (const button of document.querySelectorAll('[data-dialog]')) {
  button.onclick = () => document.getElementById(button.dataset.dialog).showModal()
}
const modes = document.querySelectorAll('[data-mode]')
for (const mode of modes) {
  mode.onclick = () => {
    document.querySelector('#preview').src = 'images/reader-' + mode.dataset.mode + '.png'
    for (const button of modes) button.setAttribute('aria-pressed', button === mode)
  }
}
