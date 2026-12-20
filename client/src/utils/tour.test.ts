import { describe, it, expect } from 'vitest'
import { elevationGain, type ElevationSample } from './tour'

const log = (elevationM: number | null): ElevationSample => ({
  elevationM,
})

describe('elevationGain', () => {
  it('summerar bara stigningar, inte nedförsbackar', () => {
    expect(elevationGain([log(100), log(150), log(120), log(180)])).toBe(110)
  })

  it('ger 0 för en tur utan mätpunkter', () => {
    expect(elevationGain([])).toBe(0)
  })

  it('hoppar över mätpunkter utan höjd i stället för att räkna dem som noll', () => {
    expect(elevationGain([log(100), log(null), log(150)])).toBe(50)
  })
})
