/**
 * Prioritized list of audio MIME types for voice recording.
 * WebM/Opus is preferred for compact ASR dataset curation;
 * MP4/AAC/Opus provides compatibility for Safari and iOS devices.
 */
const AUDIO_MIME_CANDIDATES = [
  'audio/webm;codecs=opus',
  'audio/webm',
  'audio/mp4;codecs=opus',
  'audio/mp4',
  'audio/ogg;codecs=opus',
  'audio/ogg',
  'audio/aac',
] as const;

/**
 * Probes the browser's MediaRecorder API and returns the first supported MIME type.
 * Returns an empty string if MediaRecorder is unavailable or if no explicit candidate matches,
 * allowing the browser to select its native default.
 */
export function getSupportedAudioMimeType(): string {
  if (typeof window === 'undefined' || typeof MediaRecorder === 'undefined') {
    return '';
  }

  for (const candidate of AUDIO_MIME_CANDIDATES) {
    try {
      if (MediaRecorder.isTypeSupported(candidate)) {
        return candidate;
      }
    } catch {
      // Guard against older or buggy isTypeSupported implementations
    }
  }

  return '';
}

/**
 * Returns the appropriate file extension for a given MIME type string.
 */
export function getExtensionFromMimeType(mimeType?: string | null): string {
  if (!mimeType) return 'webm';
  const lower = mimeType.toLowerCase();
  if (lower.includes('mp4') || lower.includes('aac') || lower.includes('m4a'))
    return 'mp4';
  if (lower.includes('ogg')) return 'ogg';
  if (lower.includes('wav')) return 'wav';
  return 'webm';
}
