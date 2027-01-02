const MAX_PIXELS = 4096
const JPEG_QUALITY = 0.9
const SHRINK_STEP = 0.75
const SQUARE_SIDE = 1024
const SAMPLE_SIDE = 256
const COLOR_TOLERANCE = 40
const FLAT_BORDER_SHARE = 0.5
const COLOR_BUCKET = 16
const OPAQUE_ALPHA = 128
const TRANSPARENT_SHARE = 0.01
const LIGHT_INK = 128
const GROUPING_DISTANCE = 5
const MAIN_INK_SHARE = 0.5
const CROP_PADDING = 0.02
const MAX_SIDE_FILL = 0.84
const MAX_DIAGONAL_FILL = 1.04
const DARK_BACKGROUND = "#0e1a24"
const LIGHT_BACKGROUND = "#ffffff"

export const MIN_SCALE = 1
export const MAX_SCALE = 8
export const WHOLE_IMAGE = { scale: 1, x: 0, y: 0 }

export async function reduceImage(file, maxBytes) {
  const bitmap = await createImageBitmap(file)
  const longestSide = Math.max(bitmap.width, bitmap.height)
  if (longestSide <= MAX_PIXELS && file.size <= maxBytes) return { bitmap, blob: file }

  const type = hasTransparency(sample(bitmap)) ? "image/png" : "image/jpeg"
  let scale = Math.min(1, MAX_PIXELS / longestSide)
  let canvas = scaledCanvas(bitmap, scale)
  let blob = await toBlob(canvas, type)
  while (blob.size > maxBytes) {
    scale *= SHRINK_STEP
    canvas = scaledCanvas(bitmap, scale)
    blob = await toBlob(canvas, type)
  }

  return { bitmap: await createImageBitmap(canvas), blob }
}

export function autoFrame(bitmap) {
  const grid = sample(bitmap)
  const transparent = hasTransparency(grid)
  const border = transparent ? null : predominantBorder(grid)
  const ink = transparent ? opaqueInk(grid) : contrastingInk(grid, border.color)
  const { box, trimmed } = drawingBox(ink, grid)

  return {
    frame: fittedFrame(box, grid),
    background: transparent ? backgroundForInk(grid) : toHex(border.color),
    flat: transparent || border.share >= FLAT_BORDER_SHARE,
    crop: trimmed ? paddedCrop(box, grid, bitmap) : null
  }
}

export async function renderSquare(bitmap, frame, background, crop = null) {
  const canvas = newCanvas(SQUARE_SIDE, SQUARE_SIDE)
  const context = canvas.getContext("2d")
  context.imageSmoothingQuality = "high"
  context.fillStyle = background
  context.fillRect(0, 0, SQUARE_SIDE, SQUARE_SIDE)

  const placement = placeImage(bitmap, frame)
  const ratio = placement.width * SQUARE_SIDE / bitmap.width
  const left = (placement.centerX - (placement.width / 2)) * SQUARE_SIDE
  const top = (placement.centerY - (placement.height / 2)) * SQUARE_SIDE
  const { x, y, width, height } = crop || { x: 0, y: 0, width: bitmap.width, height: bitmap.height }
  context.drawImage(bitmap, x, y, width, height, left + (x * ratio), top + (y * ratio), width * ratio, height * ratio)

  return toBlob(canvas, "image/png")
}

export function placeImage(bitmap, frame) {
  const longestSide = Math.max(bitmap.width, bitmap.height)

  return {
    centerX: 0.5 + (frame.x * frame.scale / 2),
    centerY: 0.5 + (frame.y * frame.scale / 2),
    width: frame.scale * bitmap.width / longestSide,
    height: frame.scale * bitmap.height / longestSide
  }
}

function newCanvas(width, height) {
  const canvas = document.createElement("canvas")
  canvas.width = Math.max(1, Math.round(width))
  canvas.height = Math.max(1, Math.round(height))

  return canvas
}

function scaledCanvas(bitmap, scale) {
  const canvas = newCanvas(bitmap.width * scale, bitmap.height * scale)
  const context = canvas.getContext("2d", { willReadFrequently: true })
  context.imageSmoothingQuality = "high"
  context.drawImage(bitmap, 0, 0, canvas.width, canvas.height)

  return canvas
}

function toBlob(canvas, type) {
  return new Promise((resolve, reject) => {
    canvas.toBlob((blob) => blob ? resolve(blob) : reject(new Error("canvas produced no image")), type, JPEG_QUALITY)
  })
}

function sample(bitmap) {
  const canvas = scaledCanvas(bitmap, SAMPLE_SIDE / Math.max(bitmap.width, bitmap.height))
  const { width, height } = canvas
  const { data } = canvas.getContext("2d").getImageData(0, 0, width, height)

  return { data, width, height }
}

function colorAt(grid, index) {
  return [ grid.data[index * 4], grid.data[(index * 4) + 1], grid.data[(index * 4) + 2] ]
}

function isOpaque(grid, index) {
  return grid.data[(index * 4) + 3] >= OPAQUE_ALPHA
}

function hasTransparency(grid) {
  const total = grid.width * grid.height
  let transparent = 0
  for (let index = 0; index < total; index++) if (!isOpaque(grid, index)) transparent++

  return transparent / total > TRANSPARENT_SHARE
}

function distance(color, other) {
  return Math.abs(color[0] - other[0]) + Math.abs(color[1] - other[1]) + Math.abs(color[2] - other[2])
}

function averageColor(colors) {
  return [ 0, 1, 2 ].map((channel) => Math.round(colors.reduce((sum, color) => sum + color[channel], 0) / colors.length))
}

function borderColors(grid) {
  const { width, height } = grid
  const colors = []
  for (let x = 0; x < width; x++) colors.push(colorAt(grid, x), colorAt(grid, ((height - 1) * width) + x))
  for (let y = 0; y < height; y++) colors.push(colorAt(grid, y * width), colorAt(grid, (y * width) + width - 1))

  return colors
}

function predominantBorder(grid) {
  const colors = borderColors(grid)
  const buckets = new Map()
  colors.forEach((color) => {
    const key = color.map((channel) => Math.floor(channel / COLOR_BUCKET)).join()
    buckets.set(key, [ ...(buckets.get(key) || []), color ])
  })
  const largest = [ ...buckets.values() ].reduce((best, bucket) => bucket.length > best.length ? bucket : best)
  const color = averageColor(largest)
  const near = colors.filter((candidate) => distance(candidate, color) <= COLOR_TOLERANCE)

  return { color, share: near.length / colors.length }
}

function opaqueInk(grid) {
  return Uint8Array.from({ length: grid.width * grid.height }, (_, index) => isOpaque(grid, index) ? 1 : 0)
}

function contrastingInk(grid, background) {
  return Uint8Array.from({ length: grid.width * grid.height }, (_, index) => distance(colorAt(grid, index), background) > COLOR_TOLERANCE ? 1 : 0)
}

function backgroundForInk(grid) {
  let luminance = 0
  let count = 0
  for (let index = 0; index < grid.width * grid.height; index++) {
    if (!isOpaque(grid, index)) continue

    const [ red, green, blue ] = colorAt(grid, index)
    luminance += (red * 0.299) + (green * 0.587) + (blue * 0.114)
    count++
  }

  return count > 0 && luminance / count >= LIGHT_INK ? DARK_BACKGROUND : LIGHT_BACKGROUND
}

function toHex(color) {
  return "#" + color.map((channel) => channel.toString(16).padStart(2, "0")).join("")
}

function drawingBox(ink, { width, height }) {
  const groups = inkGroups(ink, width, height)
  if (groups.length === 0) return { box: { left: 0, top: 0, right: width, bottom: height }, trimmed: false }

  const totalInk = groups.reduce((sum, group) => sum + group.pixels, 0)
  const kept = groups.filter((group) => !group.touchesBorder || group.pixels >= totalInk * MAIN_INK_SHARE)
  const drawing = kept.length > 0 ? kept : groups

  return {
    box: {
      left: Math.min(...drawing.map((group) => group.left)),
      top: Math.min(...drawing.map((group) => group.top)),
      right: Math.max(...drawing.map((group) => group.right)),
      bottom: Math.max(...drawing.map((group) => group.bottom))
    },
    trimmed: drawing.length < groups.length
  }
}

function inkGroups(ink, width, height) {
  const reached = new Uint8Array(ink.length)
  const groups = []

  for (let start = 0; start < ink.length; start++) {
    if (!ink[start] || reached[start]) continue

    const group = { pixels: 0, left: width, top: height, right: 0, bottom: 0, touchesBorder: false }
    const queue = [ start ]
    reached[start] = 1
    while (queue.length > 0) {
      const index = queue.pop()
      const x = index % width
      const y = Math.floor(index / width)
      group.pixels++
      group.left = Math.min(group.left, x)
      group.top = Math.min(group.top, y)
      group.right = Math.max(group.right, x + 1)
      group.bottom = Math.max(group.bottom, y + 1)
      group.touchesBorder ||= x === 0 || y === 0 || x === width - 1 || y === height - 1

      for (let nearY = Math.max(0, y - GROUPING_DISTANCE); nearY <= Math.min(height - 1, y + GROUPING_DISTANCE); nearY++) {
        for (let nearX = Math.max(0, x - GROUPING_DISTANCE); nearX <= Math.min(width - 1, x + GROUPING_DISTANCE); nearX++) {
          const near = (nearY * width) + nearX
          if (!ink[near] || reached[near]) continue

          reached[near] = 1
          queue.push(near)
        }
      }
    }
    groups.push(group)
  }

  return groups
}

function fittedFrame(box, { width, height }) {
  const longestSide = Math.max(width, height)
  const boxWidth = (box.right - box.left) / longestSide
  const boxHeight = (box.bottom - box.top) / longestSide
  const scale = Math.min(MAX_SIDE_FILL / Math.max(boxWidth, boxHeight), MAX_DIAGONAL_FILL / Math.hypot(boxWidth, boxHeight), MAX_SCALE)

  return {
    scale,
    x: (width - box.left - box.right) / longestSide,
    y: (height - box.top - box.bottom) / longestSide
  }
}

function paddedCrop(box, grid, bitmap) {
  const ratio = bitmap.width / grid.width
  const padding = CROP_PADDING * Math.max(grid.width, grid.height)
  const left = Math.max(0, box.left - padding)
  const top = Math.max(0, box.top - padding)
  const right = Math.min(grid.width, box.right + padding)
  const bottom = Math.min(grid.height, box.bottom + padding)

  return { x: left * ratio, y: top * ratio, width: (right - left) * ratio, height: (bottom - top) * ratio }
}
