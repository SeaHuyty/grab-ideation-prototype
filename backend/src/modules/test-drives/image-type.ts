/** The type of a JPEG, PNG or WebP image from its first bytes, or null. */
export function detectImageType(bytes: Buffer) {
  const ascii = (start: number, end: number) =>
    bytes.toString('latin1', start, end);

  if (ascii(0, 3) === '\xff\xd8\xff') {
    return { extension: 'jpg', contentType: 'image/jpeg' };
  }
  if (ascii(0, 8) === '\x89PNG\r\n\x1a\n') {
    return { extension: 'png', contentType: 'image/png' };
  }
  if (ascii(0, 4) === 'RIFF' && ascii(8, 12) === 'WEBP') {
    return { extension: 'webp', contentType: 'image/webp' };
  }
  return null;
}
