/**
 * Encryption utility using Web Crypto API for storing sensitive data
 * Uses a key derived from the user's ID for deterministic encryption
 */

/**
 * Derive encryption key from user ID (deterministic and stable)
 */
async function getEncryptionKey(): Promise<CryptoKey> {
  // Get the user info to derive a key from user ID
  const userInfoStr = localStorage.getItem("user_info");
  
  if (!userInfoStr) {
    throw new Error("No user info found");
  }

  const userInfo = JSON.parse(userInfoStr);
  const userId = userInfo?.id;

  if (!userId) {
    throw new Error("User ID not found");
  }

  // Use PBKDF2 to derive a key from the user ID
  const encoder = new TextEncoder();
  const keyMaterial = await crypto.subtle.importKey(
    "raw",
    encoder.encode(`user-${userId}-permission-key`),
    "PBKDF2",
    false,
    ["deriveBits", "deriveKey"]
  );

  // Derive a 256-bit key using PBKDF2
  const key = await crypto.subtle.deriveKey(
    {
      name: "PBKDF2",
      salt: encoder.encode("permission-encryption-salt-v1"), // Fixed salt for consistency
      iterations: 100000,
      hash: "SHA-256",
    },
    keyMaterial,
    { name: "AES-GCM", length: 256 },
    false,
    ["encrypt", "decrypt"]
  );

  return key;
}

/**
 * Encrypt data using AES-GCM
 */
export async function encrypt(data: string): Promise<string> {
  try {
    const key = await getEncryptionKey();
    const encoder = new TextEncoder();
    const dataBuffer = encoder.encode(data);

    // Generate a random IV (Initialization Vector)
    const iv = crypto.getRandomValues(new Uint8Array(12));

    // Encrypt the data
    const encrypted = await crypto.subtle.encrypt(
      { name: "AES-GCM", iv },
      key,
      dataBuffer
    );

    // Combine IV and encrypted data, then encode to base64
    const combined = new Uint8Array(iv.length + encrypted.byteLength);
    combined.set(iv);
    combined.set(new Uint8Array(encrypted), iv.length);

    return btoa(String.fromCharCode(...combined));
  } catch (error) {
    console.error("Encryption error:", error);
    throw new Error("Failed to encrypt data");
  }
}

/**
 * Decrypt data using AES-GCM
 */
export async function decrypt(encryptedData: string): Promise<string> {
  try {
    const key = await getEncryptionKey();
    
    // Decode from base64
    const combined = Uint8Array.from(
      atob(encryptedData),
      (c) => c.charCodeAt(0)
    );

    // Extract IV and encrypted data
    const iv = combined.slice(0, 12);
    const encrypted = combined.slice(12);

    // Decrypt the data
    const decrypted = await crypto.subtle.decrypt(
      { name: "AES-GCM", iv },
      key,
      encrypted
    );

    const decoder = new TextDecoder();
    return decoder.decode(decrypted);
  } catch (error) {
    console.error("Decryption error:", error);
    throw new Error("Failed to decrypt data");
  }
}

