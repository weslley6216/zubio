const MAX_PIXELS = 4096
const GRID_SIZE = 48
const FLAT_VARIANCE_THRESHOLD = 12
const INK_DISTANCE_THRESHOLD = 40
const DARK_BACKGROUND = "#0e1a24"
const LIGHT_BACKGROUND = "#ffffff"
const DARKNESS_THRESHOLD = 128

export async function reduceImage(file) {
  const bitmap = await createImageBitmap(file)
  const longestSide = Math.max(bitmap.width, bitmap.height)
  if (longestSide <= MAX_PIXELS) return { bitmap, width: bitmap.width, height: bitmap.height, blob: file }

  const scale = MAX_PIXELS / longestSide
  const width = Math.round(bitmap.width * scale)
  const height = Math.round(bitmap.height * scale)
  const canvas = new OffscreenCanvas(width, height)
  canvas.getContext("2d").drawImage(bitmap, 0, 0, width, height)
  const reduced = await createImageBitmap(canvas)
  const blob = await canvas.convertToBlob({ type: file.type || "image/png" })

  return { bitmap: reduced, width, height, blob }
}

export function autoFrame(bitmap) {
  const { width, height } = bitmap
  const grid = sampleGrid(bitmap)
  const borderVariance = edgeVariance(grid)
  const flat = borderVariance <= FLAT_VARIANCE_THRESHOLD
  const borderColor = averageEdgeColor(grid)
  const hasTransparency = grid.hasAlpha
  const background = hasTransparency ? transparentBackground(grid) : toHex(borderColor)

  const box = inkBoundingBox(grid)
  const frame = centeredFrame(box, width, height)

  return { frame, background, flat }
}

export async function renderSquare(bitmap, frame, background, size = 1024) {
  const canvas = new OffscreenCanvas(size, size)
  const context = canvas.getContext("2d")
  context.fillStyle = background
  context.fillRect(0, 0, size, size)

  const scale = frame.scale || 1
  const drawnSide = size * scale
  const offsetX = ((size - drawnSide) / 2) + (frame.x * size / 2)
  const offsetY = ((size - drawnSide) / 2) + (frame.y * size / 2)

  const sourceSide = Math.max(bitmap.width, bitmap.height)
  const sourceX = (bitmap.width - sourceSide) / 2
  const sourceY = (bitmap.height - sourceSide) / 2
  context.drawImage(bitmap, sourceX, sourceY, sourceSide, sourceSide, offsetX, offsetY, drawnSide, drawnSide)

  return canvas.convertToBlob({ type: "image/png" })
}

function sampleGrid(bitmap) {
  const canvas = new OffscreenCanvas(GRID_SIZE, GRID_SIZE)
  const context = canvas.getContext("2d", { willReadFrequently: true })
  context.clearRect(0, 0, GRID_SIZE, GRID_SIZE)
  context.drawImage(bitmap, 0, 0, GRID_SIZE, GRID_SIZE)
  const { data } = context.getImageData(0, 0, GRID_SIZE, GRID_SIZE)

  let hasAlpha = false
  for (let index = 3; index < data.length; index += 4) {
    if (data[index] < 250) { hasAlpha = true; break }
  }

  return { data, size: GRID_SIZE, hasAlpha }
}

function pixelAt(grid, x, y) {
  const index = ((y * grid.size) + x) * 4
  return [ grid.data[index], grid.data[index + 1], grid.data[index + 2], grid.data[index + 3] ]
}

function averageEdgeColor(grid) {
  let r = 0; let g = 0; let b = 0; let count = 0
  eachEdgePixel(grid.size, (x, y) => {
    const [ pr, pg, pb, pa ] = pixelAt(grid, x, y)
    if (pa === 0) return
    r += pr; g += pg; b += pb; count++
  })
  if (count === 0) return [ 255, 255, 255 ]
  return [ Math.round(r / count), Math.round(g / count), Math.round(b / count) ]
}

function edgeVariance(grid) {
  const [ ar, ag, ab ] = averageEdgeColor(grid)
  let total = 0; let count = 0
  eachEdgePixel(grid.size, (x, y) => {
    const [ pr, pg, pb, pa ] = pixelAt(grid, x, y)
    if (pa === 0) return
    total += Math.abs(pr - ar) + Math.abs(pg - ag) + Math.abs(pb - ab)
    count++
  })
  return count === 0 ? 0 : total / count
}

function eachEdgePixel(size, callback) {
  for (let x = 0; x < size; x++) { callback(x, 0); callback(x, size - 1) }
  for (let y = 0; y < size; y++) { callback(0, y); callback(size - 1, y) }
}

function transparentBackground(grid) {
  let total = 0; let count = 0
  for (let index = 0; index < grid.data.length; index += 4) {
    if (grid.data[index + 3] === 0) continue
    total += (grid.data[index] * 0.299) + (grid.data[index + 1] * 0.587) + (grid.data[index + 2] * 0.114)
    count++
  }
  const luminance = count === 0 ? 255 : total / count
  return luminance < DARKNESS_THRESHOLD ? LIGHT_BACKGROUND : DARK_BACKGROUND
}

function toHex(rgb) {
  return "#" + rgb.map((channel) => channel.toString(16).padStart(2, "0")).join("")
}

function inkBoundingBox(grid) {
  const [ br, bg, bb ] = averageEdgeColor(grid)
  const size = grid.size
  const ink = new Uint8Array(size * size)

  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      const [ pr, pg, pb, pa ] = pixelAt(grid, x, y)
      if (pa === 0) continue
      const distance = Math.abs(pr - br) + Math.abs(pg - bg) + Math.abs(pb - bb)
      if (distance > INK_DISTANCE_THRESHOLD) ink[(y * size) + x] = 1
    }
  }

  const components = connectedComponents(ink, size)
  const totalInk = components.reduce((sum, component) => sum + component.pixels, 0)
  const kept = components.filter((component) => {
    if (!component.touchesBorder) return true
    return component.pixels >= totalInk * 0.5
  })

  const source = kept.length > 0 ? kept : components
  if (source.length === 0) return { minX: 0, minY: 0, maxX: size - 1, maxY: size - 1 }

  return source.reduce((box, component) => ({
    minX: Math.min(box.minX, component.minX),
    minY: Math.min(box.minY, component.minY),
    maxX: Math.max(box.maxX, component.maxX),
    maxY: Math.max(box.maxY, component.maxY)
  }), { minX: size, minY: size, maxX: 0, maxY: 0 })
}

function connectedComponents(ink, size) {
  const visited = new Uint8Array(size * size)
  const components = []

  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      const index = (y * size) + x
      if (!ink[index] || visited[index]) continue

      const component = { pixels: 0, minX: size, minY: size, maxX: 0, maxY: 0, touchesBorder: false }
      const queue = [ [ x, y ] ]
      visited[index] = 1

      while (queue.length > 0) {
        const [ cx, cy ] = queue.pop()
        component.pixels++
        component.minX = Math.min(component.minX, cx)
        component.minY = Math.min(component.minY, cy)
        component.maxX = Math.max(component.maxX, cx)
        component.maxY = Math.max(component.maxY, cy)
        if (cx === 0 || cy === 0 || cx === size - 1 || cy === size - 1) component.touchesBorder = true

        for (const [ dx, dy ] of [ [ 1, 0 ], [ -1, 0 ], [ 0, 1 ], [ 0, -1 ] ]) {
          const nx = cx + dx; const ny = cy + dy
          if (nx < 0 || ny < 0 || nx >= size || ny >= size) continue
          const neighborIndex = (ny * size) + nx
          if (!ink[neighborIndex] || visited[neighborIndex]) continue
          visited[neighborIndex] = 1
          queue.push([ nx, ny ])
        }
      }

      components.push(component)
    }
  }

  return components
}

function centeredFrame(box, width, height) {
  const size = GRID_SIZE
  const boxWidth = box.maxX - box.minX + 1
  const boxHeight = box.maxY - box.minY + 1
  const boxSide = Math.max(boxWidth, boxHeight)
  const scale = Math.min(size / boxSide, 8)

  const boxCenterX = (box.minX + box.maxX + 1) / 2
  const boxCenterY = (box.minY + box.maxY + 1) / 2
  const gridCenter = size / 2

  const x = ((gridCenter - boxCenterX) / size) * 2
  const y = ((gridCenter - boxCenterY) / size) * 2

  return { scale: Math.max(scale, 1), x, y }
}
