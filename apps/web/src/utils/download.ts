/**
 * 浏览器端下载小工具：把 Blob 落成文件。
 * 简历导出与课时笔记导出共用，避免各写一份 createObjectURL / revoke。
 */

export function downloadBlob(filename: string, blob: Blob) {
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = filename
  a.rel = 'noopener'
  document.body.appendChild(a)
  a.click()
  a.remove()
  // 不能紧跟着 click 就回收：Firefox / Safari 此时还在读取 blob，提前 revoke 会得到 0 字节文件
  window.setTimeout(() => URL.revokeObjectURL(url), 30_000)
}

/**
 * 文件名清洗：去掉 Windows / macOS 都不接受的字符，压掉多余空白，限长 60。
 * 中文标题原样保留（NTFS / APFS 都没问题），只处理非法字符与长度。
 */
export function safeFilename(name: string, fallback = '导出') {
  return (
    name
      .replace(/[\\/:*?"<>|\r\n\t]+/g, '_')
      .replace(/\s+/g, ' ')
      .trim()
      .slice(0, 60)
      .replace(/[.\s]+$/, '') || fallback
  )
}
