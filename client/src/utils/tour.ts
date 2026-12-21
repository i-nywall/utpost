export type ElevationSample = { elevationM: number | null }

export function elevationGain<T extends ElevationSample>(logs: readonly T[]): number {
  let gain = 0
  let previous: number | null = null
  for (const log of logs) {
    if (log.elevationM === null) continue
    if (previous !== null && log.elevationM > previous) gain += log.elevationM - previous
    previous = log.elevationM
  }
  return gain
}
