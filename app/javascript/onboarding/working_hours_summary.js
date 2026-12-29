const WEEKDAY_NAMES = ["Domingo", "Segunda-feira", "Terça-feira", "Quarta-feira", "Quinta-feira", "Sexta-feira", "Sábado"]
const short = (weekday) => WEEKDAY_NAMES[weekday].slice(0, 3)

function dayRuns(days) {
  const set = new Set(days)
  const start = days.find((day) => !set.has((day + 6) % 7)) ?? days[0]
  const rotated = [ ...days.slice(days.indexOf(start)), ...days.slice(0, days.indexOf(start)) ]
  return rotated.reduce((runs, day) => {
    const last = runs.at(-1)
    if (last && (last.at(-1) + 1) % 7 === day) last.push(day)
    else runs.push([ day ])
    return runs
  }, [])
}

function bandLabel(run) {
  if (run.length === 1) return short(run[0])
  if (run.length === 2) return `${short(run[0])}, ${short(run[1])}`

  return `${short(run[0])} a ${short(run.at(-1))}`
}

export function showcaseLine(weekdays, opensAt, closesAt) {
  const days = [ ...new Set(weekdays) ].sort((a, b) => a - b)
  if (days.length === 0) return null

  const label = dayRuns(days).map(bandLabel).join(", ")
  return opensAt && closesAt ? `${label} · ${opensAt}–${closesAt}` : label
}
