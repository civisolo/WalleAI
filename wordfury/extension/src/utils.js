
export function generateMongooseObjectId() {
  // 生成一个4字节的时间戳
  const timestamp = Math.floor(Date.now() / 1000);
  const timestampBytes = new DataView(new ArrayBuffer(4));
  timestampBytes.setInt32(0, timestamp);

  // 生成一个5字节的随机值
  const randomBytesValue = window.crypto.getRandomValues(new Uint8Array(5));

  // 生成一个3字节的递增计数器
  // 注意：这个例子中的计数器并不是真正递增的，实际应用中需要实现递增逻辑
  const counter = window.crypto.getRandomValues(new Uint8Array(3));

  // 合并所有字节并转换为十六进制字符串
  const bytes = new Uint8Array([...new Uint8Array(timestampBytes.buffer), ...randomBytesValue, ...counter]);
  return Array.from(bytes).map(b => b.toString(16).padStart(2, '0')).join('');
}