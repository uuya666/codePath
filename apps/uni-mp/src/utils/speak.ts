/** H5：speechSynthesis；微信小程序无系统 TTS 时 toast 提示 */
export function speakText(text: string) {
  const t = (text || '').trim()
  if (!t) return
  // #ifdef H5
  if (typeof window !== 'undefined' && 'speechSynthesis' in window) {
    try {
      window.speechSynthesis.cancel()
      const u = new SpeechSynthesisUtterance(t)
      u.lang = 'zh-CN'
      window.speechSynthesis.speak(u)
      return
    } catch {
      /* fallthrough */
    }
  }
  // #endif
  uni.showToast({ title: '当前端不支持朗读', icon: 'none' })
}
