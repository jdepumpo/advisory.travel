// Search-as-you-type for the home page hero. Without JS the form still
// submits to /countries?q[name_i_cont]=…, so this is only an enhancement.
const MAX_RESULTS = 6
const LEVEL_DOTS = { 1: 'bg-green-600', 2: 'bg-yellow-500', 3: 'bg-orange-600', 4: 'bg-red-700' }

export default class CountrySearch {
  static onload() {
    document.querySelectorAll('.country-search').forEach((form) => new CountrySearch(form))
  }

  constructor(form) {
    this.form = form
    this.input = form.querySelector('.country-search-input')
    this.list = form.querySelector('.country-search-results')
    this.countries = JSON.parse(form.querySelector('.country-search-data').textContent)
    this.matches = []
    this.active = -1

    this.input.addEventListener('input', () => this.update())
    this.input.addEventListener('focus', () => this.update())
    this.input.addEventListener('keydown', (e) => this.onKeydown(e))
    this.list.addEventListener('mousedown', (e) => e.preventDefault()) // keep focus while clicking a result
    this.input.addEventListener('blur', () => this.close())
  }

  update() {
    const query = this.normalize(this.input.value.trim())
    if (!query) return this.close()

    const starts = []
    const contains = []
    for (const country of this.countries) {
      const name = this.normalize(country.name)
      if (name.startsWith(query)) starts.push(country)
      else if (name.includes(query)) contains.push(country)
    }
    this.matches = starts.concat(contains).slice(0, MAX_RESULTS)
    this.active = this.matches.length ? 0 : -1
    this.render()
  }

  render() {
    this.list.replaceChildren()

    if (!this.matches.length) {
      const empty = document.createElement('li')
      empty.className = 'px-3.5 py-3.5 text-sm text-stone-500'
      empty.textContent = 'No country matches that yet. Try another spelling.'
      this.list.append(empty)
    }

    this.matches.forEach((country, i) => {
      const li = document.createElement('li')
      li.id = `country-search-option-${i}`
      li.setAttribute('role', 'option')
      li.setAttribute('aria-selected', i === this.active ? 'true' : 'false')

      const link = document.createElement('a')
      link.href = country.path
      link.tabIndex = -1
      link.className = 'flex items-center justify-between gap-3 px-3.5 py-3 text-stone-900 hover:bg-stone-100 hover:text-stone-900'

      const left = document.createElement('span')
      left.className = 'flex flex-col'
      const name = document.createElement('span')
      name.className = 'text-[15px] font-semibold leading-snug'
      name.textContent = country.name
      const region = document.createElement('span')
      region.className = 'text-[13px] leading-snug text-stone-500'
      region.textContent = country.region
      left.append(name, region)

      const level = document.createElement('span')
      level.className = 'inline-flex shrink-0 items-center gap-2 text-[13px] font-medium text-stone-700'
      const dot = document.createElement('span')
      dot.className = `h-2 w-2 ${LEVEL_DOTS[country.level] || 'bg-stone-300'}`
      level.append(dot, document.createTextNode(country.label))

      link.append(left, level)
      li.append(link)
      li.addEventListener('mouseenter', () => this.setActive(i))
      this.list.append(li)
    })

    this.list.classList.remove('hidden')
    this.input.setAttribute('aria-expanded', 'true')
    this.syncActive()
  }

  onKeydown(e) {
    if (e.key === 'ArrowDown' && this.matches.length) {
      e.preventDefault()
      this.setActive((this.active + 1) % this.matches.length)
    } else if (e.key === 'ArrowUp' && this.matches.length) {
      e.preventDefault()
      this.setActive((this.active - 1 + this.matches.length) % this.matches.length)
    } else if (e.key === 'Enter' && this.active >= 0 && this.isOpen()) {
      e.preventDefault()
      window.location.href = this.matches[this.active].path
    } else if (e.key === 'Escape') {
      this.close()
    }
  }

  setActive(i) {
    this.active = i
    this.list.querySelectorAll('[role="option"]').forEach((el, idx) => {
      el.setAttribute('aria-selected', idx === i ? 'true' : 'false')
    })
    this.syncActive()
  }

  syncActive() {
    if (this.active >= 0) this.input.setAttribute('aria-activedescendant', `country-search-option-${this.active}`)
    else this.input.removeAttribute('aria-activedescendant')
  }

  isOpen() {
    return !this.list.classList.contains('hidden')
  }

  close() {
    this.list.classList.add('hidden')
    this.input.setAttribute('aria-expanded', 'false')
    this.input.removeAttribute('aria-activedescendant')
    this.active = -1
  }

  normalize(s) {
    return s.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase()
  }
}
