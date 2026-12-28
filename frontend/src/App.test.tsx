import { describe, expect, it } from 'vitest'
import { renderToStaticMarkup } from 'react-dom/server'
import App from './App'

describe('DisputeIntake App', () => {
  it('renders customer and operations portals', () => {
    const html = renderToStaticMarkup(<App />)
    expect(html).toContain('Customer Portal')
    expect(html).toContain('Operations Portal')
  })
})
